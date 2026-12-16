<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class NotificationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category' => $this->category,
            'title' => $this->title,
            'body' => $this->body,
            'target' => $this->target,
            'application_id' => $this->adoption_application_id,
            'pet_id' => $this->pet_id,
            'reference' => $this->application?->reference,
            'pet_slug' => $this->pet?->slug,
            'day' => $this->day,
            'read' => $this->read_at !== null,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
