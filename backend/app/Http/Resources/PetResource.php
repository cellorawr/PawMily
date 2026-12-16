<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

class PetResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $favorites = $request->user()?->favoritePets()->pluck('pets.id')->all() ?? [];

        return [
            'id' => $this->id,
            'slug' => $this->slug,
            'name' => $this->name,
            'species' => $this->species,
            'breed' => $this->breed,
            'gender' => $this->gender,
            'age_months' => $this->age_months,
            'age_group' => $this->ageGroup(),
            'size' => $this->size,
            'location' => $this->location,
            'summary' => $this->summary,
            'photo_url' => $this->photo_path ? url('/api/media/'.$this->photo_path) : null,
            'featured_photo_url' => $this->featured_photo_path ? url('/api/media/'.$this->featured_photo_path) : null,
            'card_photo_url' => $this->card_photo_path ? url('/api/media/'.$this->card_photo_path) : null,
            'hero_color' => $this->hero_color,
            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'is_favorite' => in_array($this->id, $favorites, true),
            'care_cost_total' => $this->costTotal(),
            'temperament' => $this->temperament,
            'profile' => [
                'energy' => $this->energy,
                'company_need' => $this->company_need,
                'grooming' => $this->grooming,
                'special_care' => $this->special_care,
                'monthly_cost' => $this->monthly_cost,
                'experience_needed' => $this->experience_needed,
                'shedding' => $this->shedding,
                'noise' => $this->noise,
            ],
            // Verifikasi dibedakan (blueprint 4.7).
            'verification' => [
                'shelter_verified' => (bool) $this->shelter?->verified,
                'authority_checked' => (bool) $this->shelter?->authority_checked,
                'health_documents_reviewed' => (bool) $this->health_verified,
                'vet_assessment' => $this->vet_assessment,
            ],
            'shelter' => $this->whenLoaded('shelter', fn () => [
                'id' => $this->shelter->id,
                'name' => $this->shelter->name,
                'type' => $this->shelter->type,
                'city' => $this->shelter->city,
                'location' => $this->shelter->location,
                'phone' => $this->shelter->phone,
                'whatsapp' => $this->shelter->whatsapp,
            ]),
        ];
    }
}
