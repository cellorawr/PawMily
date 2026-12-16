<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class FollowupReportResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'day' => $this->day,
            'condition' => $this->condition,
            'signs' => $this->signs ?? [],
            'notes' => $this->notes,
            'photo_url' => $this->photo_path
                ? url("/api/applications/{$this->adoption_application_id}/follow-ups/{$this->id}/photo")
                : null,
            'submitted_at' => $this->submitted_at?->toIso8601String(),
        ];
    }
}
