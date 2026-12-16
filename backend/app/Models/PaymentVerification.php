<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PaymentVerification extends Model
{
    public $timestamps = false;

    protected $guarded = [];

    protected function casts(): array
    {
        return [
            'amount_matched' => 'boolean',
            'account_matched' => 'boolean',
            'date_valid' => 'boolean',
            'funds_received' => 'boolean',
        ];
    }
}
