<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\VerifyPaymentRequest;
use App\Http\Resources\PaymentResource;
use App\Models\Payment;
use App\Models\PaymentProof;
use App\Services\PaymentService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/**
 * Upload bukti bukan berarti Paid. Admin memeriksa nominal, rekening, tanggal,
 * dan dana benar-benar diterima (blueprint 6.5 #8).
 */
class PaymentAdminController extends Controller
{
    public function __construct(private PaymentService $payments)
    {
    }

    public function index(Request $request)
    {
        $q = Payment::with(['proofs', 'application.user:id,name,email', 'application.pet'])->latest('id');
        $q->where('status', $request->query('status', 'awaiting_confirmation'));

        return PaymentResource::collection($q->paginate(30));
    }

    public function verify(VerifyPaymentRequest $request, Payment $payment): PaymentResource
    {
        $payment = $this->payments->verify($payment, $request->user(), $request->validated());

        return new PaymentResource($payment->load('proofs'));
    }

    public function proofFile(Payment $payment, PaymentProof $proof)
    {
        abort_unless($proof->payment_id === $payment->id, 404);
        abort_unless(Storage::disk('local')->exists($proof->path), 404, 'File not found.');

        return Storage::disk('local')->response($proof->path);
    }
}
