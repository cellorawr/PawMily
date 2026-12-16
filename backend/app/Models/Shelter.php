<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Shelter extends Model
{
    protected $guarded = [];

    protected function casts(): array
    {
        return ['verified' => 'boolean', 'authority_checked' => 'boolean'];
    }

    public function pets(): HasMany
    {
        return $this->hasMany(Pet::class);
    }
}
