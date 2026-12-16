# PawMily API (Laravel + MySQL / Laragon)

Overlay file untuk project Laravel 11/12 baru. **Belum pernah dijalankan** (dibuat tanpa akses Packagist) — jalankan test dulu setelah dipasang.

## Pasang
1. Laragon: Start All (Apache + MySQL). PHP 8.2+.
2. Buat project di `C:\laragon\www`:
   ```
   composer create-project laravel/laravel pawmily_api
   cd pawmily_api
   php artisan install:api
   ```
   (`install:api` memasang Sanctum + `routes/api.php`.)
3. Salin isi folder overlay ini ke dalam `pawmily_api`, timpa file yang sama (`bootstrap/app.php`, `routes/api.php`, `routes/console.php`, `app/Models/User.php`).
4. `.env`:
   ```
   APP_URL=http://pawmily_api.test
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=pawmily
   DB_USERNAME=root
   DB_PASSWORD=
   ```
   Buat database `pawmily` (HeidiSQL / phpMyAdmin di Laragon).
5. ```
   php artisan migrate --seed
   php artisan storage:link
   php artisan test
   ```
6. Scheduler (kedaluwarsa kode bayar + pengingat follow-up): `php artisan schedule:work`

Akun contoh (password `password`): `admin@pawmily.test`, `adopter@pawmily.test`.

## Postman
Import `postman/*.json`. Pilih environment, jalankan **Login adopter** dan **Login admin** (token tersimpan otomatis), lalu ikuti urutan folder.
Urutan uji alur: Apply → Admin: Under review → Approve → Payment → Upload proof → Admin: Verify paid → Set pickup → Confirm handover → Certificate.

## Aturan blueprint yang diterapkan
- Kode pembayaran internal `PMY-…` (bukan Virtual Account), berlaku 24 jam menurut waktu server; upload ulang tidak mereset batas.
- Bukti yang menunggu admin mencegah pembatalan otomatis; tanpa bukti, kedaluwarsa → Cancelled dan hewan kembali Available.
- Upload ≠ Paid: admin wajib centang nominal, rekening, tanggal, dan dana diterima.
- Hewan Adopted dan sertifikat terbit hanya setelah serah terima (Completed).
- Informasi klinik hanya setelah Paid; klinik ditentukan shelter, bukan adopter.
- File bukti/dokumen/foto follow-up di disk privat, hanya lewat endpoint ber-auth. Perubahan status memakai transaksi DB + riwayat status.

## Pemetaan ke Flutter
- `submitted` dan `under_review` sama-sama ditampilkan "Under review".
- `payment.seconds_left` dan `server_time` dipakai untuk hitung mundur (jangan pakai jam HP).
- Flutter masih memakai data in-memory; integrasi ke API adalah langkah berikutnya.

## Belum ada
Alur verifikasi listing (tabel `verification_logs`), dashboard shelter, dan notifikasi push.
Data rekening, klinik, dan dokumen pada seeder hanya contoh.
