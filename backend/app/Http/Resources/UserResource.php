<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'username' => $this->username,
            'email' => $this->email,
            'phone' => $this->phone,
            'address' => $this->address,
            'photo_url' => $this->photo_path ? url('/api/media/'.$this->photo_path) : null,
            'role' => $this->role,
            'preferences' => [
                'followup_reminders' => (bool) $this->preference('followup_reminders', true),
            ],
        ];
    }
}
