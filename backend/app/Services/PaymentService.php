<?php

namespace App\Services;

use App\Enums\ApplicationStatus;
use App\Enums\PaymentStatus;
use App\Models\AdoptionApplication;
use App\Models\Payment;
use App\Models\PaymentProof;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

/**
 * Pembayaran manual (blueprint 4.12): kode unik internal, tenggat 24 jam
 * (waktu server), upload bukti BUKAN berarti lunas, admin yang memvalidasi.
 */
class PaymentService
{
    public function __construct(private NotificationService $notifications)
    {
    }

    /** Dipanggil otomatis saat pengajuan Approved. */
    public function issueFor(AdoptionApplication $app): Payment
    {
        $pet = $app->pet()->with('shelter')->first();
        $amount = $pet->costTotal();

        if ($amount <= 0) {
            throw ValidationException::withMessages(['status' => 'This pet has no cost breakdown yet, so a payment cannot be issued.']);
        }

        $shelter = $pet->shelter;
        $now = now();

        return Payment::create([
            'adoption_application_id' => $app->id,
            'code' => $this->uniqueCode(),
            'amount' => $amount,
            'bank_name' => $shelter->bank_name,
            'account_number' => $shelter->account_number,
            'account_holder' => $shelter->account_holder ?? $shelter->name,
            'status' => PaymentStatus::PendingPayment,
            'issued_at' => $now,
            'expires_at' => $now->copy()->addHours(config('pawmily.payment_window_hours')),
        ]);
    }

    /**
     * Adopter mengunggah bukti. Tenggat TIDAK diatur ulang. Status menjadi
     * Awaiting Confirmation; Paid hanya lewat verify().
     */
    public function uploadProof(Payment $payment, UploadedFile $file): PaymentProof
    {
        $expired = false;

        $proof = DB::transaction(function () use ($payment, $file, &$expired) {
            $payment = Payment::whereKey($payment->id)->lockForUpdate()->firstOrFail();

            if ($payment->status === PaymentStatus::AwaitingConfirmation) {
                throw ValidationException::withMessages(['proof' => 'Your previous proof is still being checked by an admin.']);
            }
            if (! $payment->status->isUnpaid()) {
                throw ValidationException::withMessages(['proof' => "A proof cannot be uploaded while the payment is {$payment->status->value}."]);
            }
            if ($payment->isPastDeadline()) {
                $expired = true;

                return null;
            }

            $path = $file->store("payment-proofs/{$payment->id}", 'local'); // privat
            $proof = $payment->proofs()->create([
                'path' => $path,
                'original_name' => $file->getClientOriginalName(),
                'mime' => $file->getClientMimeType(),
                'size' => $file->getSize(),
            ]);

            $payment->update(['status' => PaymentStatus::AwaitingConfirmation, 'reject_reason' => null]);

            $app = $payment->application()->with('pet')->first();
            $this->notifications->notify(
                $app->user_id, 'application', 'Payment proof sent',
                "Your transfer proof for {$app->pet->name} was received and is waiting for an admin to validate it.",
                'payment', $app->id, $app->pet_id,
            );

            return $proof;
        });

        if ($expired) {
            $this->expire($payment);
            throw ValidationException::withMessages(['proof' => 'The payment code has expired, so the application was cancelled.']);
        }

        return $proof;
    }

    /** Admin memvalidasi: paid | rejected. Semua pengecekan wajib lolos untuk paid. */
    public function verify(Payment $payment, User $admin, array $data): Payment
    {
        return DB::transaction(function () use ($payment, $admin, $data) {
            $payment = Payment::whereKey($payment->id)->lockForUpdate()->firstOrFail();

            if ($payment->status !== PaymentStatus::AwaitingConfirmation) {
                throw ValidationException::withMessages(['decision' => 'Only a payment that is awaiting confirmation can be validated.']);
            }

            $paid = $data['decision'] === 'paid';
            $checks = [
                'amount_matched' => (bool) ($data['amount_matched'] ?? false),
                'account_matched' => (bool) ($data['account_matched'] ?? false),
                'date_valid' => (bool) ($data['date_valid'] ?? false),
                'funds_received' => (bool) ($data['funds_received'] ?? false),
            ];
            if ($paid && in_array(false, $checks, true)) {
                throw ValidationException::withMessages([
                    'decision' => 'Amount, recipient account, transaction date and received funds must all be confirmed before marking as paid.',
                ]);
            }

            $payment->verifications()->create([
                'admin_id' => $admin->id,
                'decision' => $data['decision'],
                'reason' => $data['reason'] ?? null,
            ] + $checks);

            $app = $payment->application()->with('pet')->first();

            if ($paid) {
                $payment->update(['status' => PaymentStatus::Paid, 'paid_at' => now(), 'reject_reason' => null]);
                $app->update(['pickup_code' => 'PM-ADOPT-'.str_pad((string) $app->id, 4, '0', STR_PAD_LEFT)]);
                $this->notifications->notify(
                    $app->user_id, 'application', 'Payment confirmed',
                    "An admin confirmed your transfer. Pickup information for {$app->pet->name} is now available.",
                    'pickup', $app->id, $app->pet_id,
                );
            } else {
                // Upload ulang hanya selama tenggat awal berlaku (dicek di uploadProof).
                $payment->update(['status' => PaymentStatus::Rejected, 'reject_reason' => $data['reason']]);
                $this->notifications->notify(
                    $app->user_id, 'application', 'Payment proof rejected',
                    "{$data['reason']} Upload a new proof before the original deadline.",
                    'payment', $app->id, $app->pet_id,
                );
            }

            return $payment->refresh();
        });
    }

    /**
     * Kedaluwarsa: hanya bila belum dibayar DAN tidak ada bukti yang masih menunggu
     * pemeriksaan admin. Pengajuan Cancelled, hewan kembali Available.
     */
    public function expire(Payment $payment): bool
    {
        return DB::transaction(function () use ($payment) {
            $payment = Payment::whereKey($payment->id)->lockForUpdate()->firstOrFail();

            if (! $payment->status->isUnpaid() || ! $payment->isPastDeadline()) {
                return false;
            }

            $payment->update(['status' => PaymentStatus::Expired]);

            $app = AdoptionApplication::with('pet')->whereKey($payment->adoption_application_id)->first();
            if ($app && $app->status === ApplicationStatus::Approved) {
                app(ApplicationService::class)->changeStatus(
                    $app, ApplicationStatus::Cancelled, null, 'Payment code expired',
                );
                $this->notifications->notify(
                    $app->user_id, 'application', 'Application cancelled',
                    "The payment code expired, so your application for {$app->pet->name} was cancelled.",
                    'tracking', $app->id, $app->pet_id,
                );
            }

            return true;
        });
    }

    /** Dipanggil scheduler tiap menit. Mengembalikan jumlah yang dibatalkan. */
    public function expireDue(): int
    {
        $count = 0;
        Payment::whereIn('status', [PaymentStatus::PendingPayment->value, PaymentStatus::Rejected->value])
            ->where('expires_at', '<=', now())
            ->get()
            ->each(function (Payment $payment) use (&$count) {
                if ($this->expire($payment)) {
                    $count++;
                }
            });

        return $count;
    }

    private function uniqueCode(): string
    {
        do {
            $code = 'PMY-'.now()->format('ymd').'-'.strtoupper(Str::random(5));
        } while (Payment::where('code', $code)->exists());

        return $code;
    }
}
