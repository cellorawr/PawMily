<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\FindsOwnApplication;
use App\Http\Controllers\Controller;
use App\Http\Requests\UploadProofRequest;
use App\Http\Resources\PaymentResource;
use App\Models\Payment;
use App\Models\PaymentProof;
use App\Services\PaymentService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class PaymentController extends Controller
{
    use FindsOwnApplication;

    public function __construct(private PaymentService $payments)
    {
    }

    /** Pembayaran hanya ada setelah pengajuan Approved (blueprint 6.5 #7). */
    public function show(Request $request, int $id): PaymentResource
    {
        $app = $this->ownApplication($request, $id);
        $payment = $app->payments()->latest('id')->first();
        abort_if($payment === null, 404, 'No payment yet. Payment opens after your application is approved.');

        // Kedaluwarsa ikut diperiksa saat dibuka (selain scheduler).
        $this->payments->expire($payment);

        return new PaymentResource($payment->refresh()->load('proofs'));
    }

    public function uploadProof(UploadProofRequest $request, int $id)
    {
        $app = $this->ownApplication($request, $id);
        $payment = $app->payments()->latest('id')->first();
        abort_if($payment === null, 404, 'No payment yet.');

        $this->payments->uploadProof($payment, $request->file('proof'));

        return (new PaymentResource($payment->refresh()->load('proofs')))
            ->response()->setStatusCode(201);
    }

    public function proofFile(Request $request, Payment $payment, PaymentProof $proof)
    {
        abort_unless($proof->payment_id === $payment->id, 404);
        abort_unless($payment->application->user_id === $request->user()->id, 404);
        abort_unless(Storage::disk('local')->exists($proof->path), 404, 'File not found.');

        return Storage::disk('local')->response($proof->path);
    }
}
