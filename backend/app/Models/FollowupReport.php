<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FollowupReport extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['signs' => 'array', 'submitted_at' => 'datetime'];
    }

    public function application(): BelongsTo
    {
        return $this->belongsTo(AdoptionApplication::class, 'adoption_application_id');
    }
}
