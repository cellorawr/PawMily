<?php

use Illuminate\Support\Facades\Schedule;

// Server time menentukan kedaluwarsa kode pembayaran (24 jam).
Schedule::command('payments:expire')->everyMinute()->withoutOverlapping();
Schedule::command('followups:remind')->dailyAt('09:00');
