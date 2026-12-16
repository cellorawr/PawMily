<?php

namespace App\Services;

use App\Enums\ApplicationStatus;
use App\Enums\PaymentStatus;
use App\Enums\PetStatus;
use App\Models\AdoptionApplication;
use App\Models\Pet;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Semua perubahan status pengajuan lewat sini: divalidasi, memakai database
 * transaction, dan dicatat di application_status_histories (aturan keamanan #9-11).
 */
class ApplicationService
{
    public function __construct(private NotificationService $notifications)
    {
    }

    /** Adopter mengirim pengajuan. Tidak pernah otomatis disetujui. */
    public function submit(User $user, Pet $pet, array $data): AdoptionApplication
    {
        return DB::transaction(function () use ($user, $pet, $data) {
            $pet = Pet::whereKey($pet->id)->lockForUpdate()->firstOrFail();

            if ($pet->status !== PetStatus::Available || $pet->listing_status !== 'published') {
                throw ValidationException::withMessages(['pet_id' => 'This pet is not available for adoption right now.']);
            }

            $exists = AdoptionApplication::where('user_id', $user->id)
                ->where('pet_id', $pet->id)
                ->whereIn('status', ApplicationStatus::activeValues())
                ->exists();
            if ($exists) {
                throw ValidationException::withMessages(['pet_id' => 'You already have an active application for this pet.']);
            }

            $app = AdoptionApplication::create([
                'user_id' => $user->id,
                'pet_id' => $pet->id,
                'status' => ApplicationStatus::Submitted,
                'answers' => $data['answers'],
                'contact_method' => $data['contact_method'] ?? null,
                'commitment_accepted' => true,
            ]);

            $this->history($app, null, ApplicationStatus::Submitted, $user, 'Application submitted');

            $this->notifications->notify(
                $user, 'application', 'Application sent',
                "Your application {$app->reference} for {$pet->name} was sent. {$pet->shelter->name} will review it.",
                'tracking', $app->id, $pet->id,
            );

            return $app;
        });
    }

    /**
     * Ubah status. $actor null = sistem (mis. kedaluwarsa).
     * Completed hanya lewat complete() (butuh pembayaran Paid).
     */
    public function changeStatus(
        AdoptionApplication $app,
        ApplicationStatus $to,
        ?User $actor = null,
        ?string $note = null,
    ): AdoptionApplication {
        if ($to === ApplicationStatus::Completed) {
            throw ValidationException::withMessages(['status' => 'Use the handover endpoint to complete an application.']);
        }

        return DB::transaction(function () use ($app, $to, $actor, $note) {
            $app = AdoptionApplication::whereKey($app->id)->lockForUpdate()->firstOrFail();
            $from = $app->status;

            if (! $from->canMoveTo($to)) {
                throw ValidationException::withMessages([
                    'status' => "Cannot move an application from {$from->value} to {$to->value}.",
                ]);
            }

            $pet = Pet::whereKey($app->pet_id)->lockForUpdate()->firstOrFail();
            $app->status = $to;

            switch ($to) {
                case ApplicationStatus::Approved:
                    if ($pet->status !== PetStatus::Available) {
                        throw ValidationException::withMessages(['status' => 'This pet is already reserved or adopted.']);
                    }
                    $pet->update(['status' => PetStatus::Reserved]);
                    $app->decided_at = now();
                    $app->save();
                    $payment = app(PaymentService::class)->issueFor($app);
                    $this->notifications->notify(
                        $app->user_id, 'application', 'Application approved',
                        "{$pet->shelter->name} approved your application for {$pet->name}.",
                        'tracking', $app->id, $pet->id,
                    );
                    $this->notifications->notify(
                        $app->user_id, 'application', 'Payment code issued',
                        "Pay the contribution for {$pet->name} within ".config('pawmily.payment_window_hours')
                        ." hours using code {$payment->code}.",
                        'payment', $app->id, $pet->id,
                    );
                    break;

                case ApplicationStatus::Rejected:
                    $app->decided_at = now();
                    $app->decision_note = $note;
                    $app->save();
                    $this->notifications->notify(
                        $app->user_id, 'application', 'Application update',
                        "Your application for {$pet->name} was not approved this time. No payment is needed.",
                        'tracking', $app->id, $pet->id,
                    );
                    break;

                case ApplicationStatus::Cancelled:
                    $app->cancelled_at = now();
                    $app->decision_note = $note ?? $app->decision_note;
                    $app->save();
                    $this->releasePetIfReserved($pet);
                    $this->cancelOpenPayments($app);
                    break;

                default:
                    $app->save();
                    if ($to === ApplicationStatus::Interview) {
                        $this->notifications->notify(
                            $app->user_id, 'application', 'Interview requested',
                            "{$pet->shelter->name} may contact you by WhatsApp or phone about {$pet->name}.",
                            'tracking', $app->id, $pet->id,
                        );
                    }
            }

            $this->history($app, $from, $to, $actor, $note);

            return $app->refresh();
        });
    }

    /** Adopter membatalkan sendiri (hanya sebelum Approved). */
    public function cancelByUser(AdoptionApplication $app, User $user): AdoptionApplication
    {
        if (! $app->status->userCanCancel()) {
            throw ValidationException::withMessages(['status' => 'This application can no longer be cancelled by you.']);
        }

        return $this->changeStatus($app, ApplicationStatus::Cancelled, $user, 'Cancelled by adopter');
    }

    /**
     * Serah terima dikonfirmasi admin: Completed, hewan Adopted, nomor sertifikat,
     * dan adopter masuk ke tahap follow-up pasca-adopsi.
     */
    public function complete(AdoptionApplication $app, User $admin): AdoptionApplication
    {
        return DB::transaction(function () use ($app, $admin) {
            $app = AdoptionApplication::whereKey($app->id)->lockForUpdate()->firstOrFail();
            $payment = $app->payments()->latest('id')->first();

            if ($app->status !== ApplicationStatus::Approved || $payment?->status !== PaymentStatus::Paid) {
                throw ValidationException::withMessages([
                    'status' => 'Handover can only be confirmed for an approved application with a paid contribution.',
                ]);
            }

            $pet = Pet::whereKey($app->pet_id)->lockForUpdate()->firstOrFail();
            $from = $app->status;

            $app->status = ApplicationStatus::Completed;
            $app->completed_at = now();
            $app->certificate_number = 'PM-CERT-'.now()->year.'-'.str_pad((string) $app->id, 4, '0', STR_PAD_LEFT);
            $app->save();

            $pet->update(['status' => PetStatus::Adopted]);

            // Pengajuan lain untuk hewan ini ditutup.
            AdoptionApplication::where('pet_id', $pet->id)
                ->where('id', '!=', $app->id)
                ->whereIn('status', ApplicationStatus::activeValues())
                ->get()
                ->each(function (AdoptionApplication $other) use ($pet) {
                    $prev = $other->status;
                    $other->update([
                        'status' => ApplicationStatus::Cancelled,
                        'cancelled_at' => now(),
                        'decision_note' => "{$pet->name} has been adopted by another family.",
                    ]);
                    $this->history($other, $prev, ApplicationStatus::Cancelled, null, 'Pet adopted by another applicant');
                    $this->notifications->notify(
                        $other->user_id, 'application', 'Application update',
                        "{$pet->name} has been adopted by another family, so your application was closed.",
                        'tracking', $other->id, $pet->id,
                    );
                });

            $this->history($app, $from, ApplicationStatus::Completed, $admin, 'Handover confirmed');

            $this->notifications->notify(
                $app->user_id, 'application', 'Adoption completed',
                "{$pet->name} is now officially adopted. Your adoption certificate is ready.",
                'certificate', $app->id, $pet->id,
            );
            $this->notifications->notify(
                $app->user_id, 'follow_up', 'Follow-up reminder',
                "Your first check-in for {$pet->name} is around ".now()->addDays(7)->format('j M Y').'. You can also add a report anytime.',
                'follow_up', $app->id, $pet->id, 7,
            );

            return $app->refresh();
        });
    }

    /** Hewan Reserved kembali Available bila pengajuan yang menahannya batal. */
    public function releasePetIfReserved(Pet $pet): void
    {
        if ($pet->status === PetStatus::Reserved) {
            $pet->update(['status' => PetStatus::Available]);
        }
    }

    private function cancelOpenPayments(AdoptionApplication $app): void
    {
        $app->payments()
            ->whereIn('status', [
                PaymentStatus::PendingPayment->value,
                PaymentStatus::AwaitingConfirmation->value,
                PaymentStatus::Rejected->value,
            ])
            ->update(['status' => PaymentStatus::Cancelled->value]);
    }

    private function history(
        AdoptionApplication $app,
        ?ApplicationStatus $from,
        ApplicationStatus $to,
        ?User $actor,
        ?string $note,
    ): void {
        $app->histories()->create([
            'from_status' => $from?->value,
            'to_status' => $to->value,
            'actor_id' => $actor?->id,
            'note' => $note,
        ]);
    }
}
