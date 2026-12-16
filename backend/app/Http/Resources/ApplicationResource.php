<?php

namespace App\Http\Resources;

use App\Enums\PaymentStatus;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ApplicationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $payment = $this->relationLoaded('payment') ? $this->payment : null;
        $paid = $payment?->status === PaymentStatus::Paid || $this->completed_at !== null;

        return [
            'id' => $this->id,
            'reference' => $this->reference,
            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'submitted_at' => $this->created_at?->toIso8601String(),
            'decided_at' => $this->decided_at?->toIso8601String(),
            'completed_at' => $this->completed_at?->toIso8601String(),
            'decision_note' => $this->decision_note,
            'contact_method' => $this->contact_method,
            'can_cancel' => $this->status->userCanCancel(),
            'pet' => new PetResource($this->whenLoaded('pet')),
            'answers' => $this->answers,
            'payment' => $payment ? new PaymentResource($payment) : null,
            // Kode adopsi hanya tampil setelah pembayaran Paid (blueprint 4.13).
            'pickup_code' => $paid ? $this->pickup_code : null,
            'certificate_number' => $this->certificate_number,
            'timeline' => $this->whenLoaded('histories', fn () => $this->histories->map(fn ($h) => [
                'from' => $h->from_status,
                'to' => $h->to_status,
                'note' => $h->note,
                'at' => $h->created_at?->toIso8601String(),
            ])->values()),
        ];
    }
}
