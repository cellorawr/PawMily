<?php

namespace App\Console\Commands;

use App\Services\PaymentService;
use Illuminate\Console\Command;

class ExpirePayments extends Command
{
    protected $signature = 'payments:expire';
    protected $description = 'Expire payment codes past 24h (skipped when a proof awaits admin review)';

    public function handle(PaymentService $payments): int
    {
        $n = $payments->expireDue();
        $this->info("Expired {$n} payment(s).");

        return self::SUCCESS;
    }
}
