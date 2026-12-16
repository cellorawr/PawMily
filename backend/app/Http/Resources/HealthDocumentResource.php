<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class HealthDocumentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'kind' => $this->kind,
            'name' => $this->name,
            'type' => $this->type,
            'issued_on' => $this->issued_on?->toDateString(),
            'issuer' => $this->issuer,
            'vet_name' => $this->vet_name,
            'vaccine' => $this->vaccine,
            'dose_dates' => $this->dose_dates,
            'next_due' => $this->next_due,
            'findings' => $this->findings,
            // "Document reviewed" tidak menjamin vaksin lengkap atau hewan bebas penyakit.
            'status' => $this->status,
            'has_file' => $this->file_path !== null,
            'file_url' => $this->file_path ? url("/api/health-documents/{$this->id}/file") : null,
        ];
    }
}
