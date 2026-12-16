<?php

namespace App\Models;

use App\Enums\PetStatus;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Pet extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'status' => PetStatus::class,
            'health_verified' => 'boolean',
        ];
    }

    public function shelter(): BelongsTo
    {
        return $this->belongsTo(Shelter::class);
    }

    public function clinic(): BelongsTo
    {
        return $this->belongsTo(Clinic::class);
    }

    public function healthDocuments(): HasMany
    {
        return $this->hasMany(HealthDocument::class);
    }

    public function vaccinationRecords(): HasMany
    {
        return $this->hasMany(VaccinationRecord::class);
    }

    public function costs(): HasMany
    {
        return $this->hasMany(AdoptionCost::class);
    }

    public function applications(): HasMany
    {
        return $this->hasMany(AdoptionApplication::class);
    }

    /** Hanya hewan yang lolos verifikasi dan sudah dipublikasikan tampil di katalog. */
    public function scopePublished(Builder $query): Builder
    {
        return $query->where('listing_status', 'published');
    }

    /** Total kontribusi = pengeluaran aktual - donasi khusus (tidak pernah negatif). */
    public function costTotal(): int
    {
        $expense = (int) $this->costs()->where('type', 'expense')->sum('amount');
        $donation = (int) $this->costs()->where('type', 'donation')->sum('amount');

        return max(0, $expense - $donation);
    }

    public function ageGroup(): string
    {
        return match (true) {
            $this->age_months < 12 => 'baby',
            $this->age_months < 36 => 'young',
            default => 'adult',
        };
    }
}
