<?php

namespace App\Models;

use App\Enums\ApplicationStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class AdoptionApplication extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'status' => ApplicationStatus::class,
            'answers' => 'array',
            'commitment_accepted' => 'boolean',
            'decided_at' => 'datetime',
            'completed_at' => 'datetime',
            'cancelled_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function pet(): BelongsTo
    {
        return $this->belongsTo(Pet::class);
    }

    public function payments(): HasMany
    {
        return $this->hasMany(Payment::class);
    }

    /** Pembayaran terbaru (yang berlaku). */
    public function payment(): HasOne
    {
        return $this->hasOne(Payment::class)->latestOfMany();
    }

    public function histories(): HasMany
    {
        return $this->hasMany(ApplicationStatusHistory::class);
    }

    public function pickup(): HasOne
    {
        return $this->hasOne(PickupAppointment::class);
    }

    public function followUps(): HasMany
    {
        return $this->hasMany(FollowupReport::class);
    }

    /** Nomor referensi untuk UI, mis. "#PM-0014". */
    public function getReferenceAttribute(): string
    {
        return '#PM-'.str_pad((string) $this->id, 4, '0', STR_PAD_LEFT);
    }
}
