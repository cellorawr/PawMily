<?php

return [
    // Batas pembayaran sejak kode diterbitkan (blueprint 4.12: 24 jam).
    'payment_window_hours' => (int) env('PAWMILY_PAYMENT_WINDOW_HOURS', 24),

    // Jadwal follow-up pasca-adopsi (rancangan produk; bisa disesuaikan kebijakan shelter).
    'follow_up_days' => [7, 30, 90],

    // Ukuran maksimum bukti transfer / foto (KB).
    'max_upload_kb' => 5120,
];
