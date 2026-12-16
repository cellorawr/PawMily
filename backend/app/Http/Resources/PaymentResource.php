<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'code' => $this->code,
            'amount' => $this->amount,
            'bank_name' => $this->bank_name,
            'account_number' => $this->account_number,
            'account_holder' => $this->account_holder,
            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'issued_at' => $this->issued_at?->toIso8601String(),
            'expires_at' => $this->expires_at?->toIso8601String(),
            // Countdown memakai waktu server, bukan jam perangkat.
            'server_time' => now()->toIso8601String(),
            'seconds_left' => $this->status->isUnpaid() ? $this->secondsLeft() : 0,
            'paid_at' => $this->paid_at?->toIso8601String(),
            'reject_reason' => $this->reject_reason,
            'proofs' => $this->whenLoaded('proofs', fn () => $this->proofs->map(fn ($p) => [
                'id' => $p->id,
                'original_name' => $p->original_name,
                'uploaded_at' => $p->uploaded_at?->toIso8601String(),
                'file_url' => url("/api/payments/{$this->id}/proofs/{$p->id}/file"),
            ])->values()),
        ];
    }
}
