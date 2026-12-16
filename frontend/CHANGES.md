# PawMily Flutter — sambungan pengajuan, tracking, dan pembayaran ke API

Cara pakai: salin folder `lib/` ini ke atas `lib/` di project Flutter-mu (timpa file yang sama).
Tidak ada dependency baru (http, shared_preferences, image_picker sudah ada).

## Yang berubah
- `adoption_application.dart` — model ditulis ulang. Semua status, kode pembayaran, rekening, nominal,
  tenggat, bukti, kode adopsi, dan nomor sertifikat sekarang datang dari server.
  Countdown memakai `seconds_left` dari server, bukan jam HP.
- `adoption_application_screen.dart` — Submit memanggil `POST /api/applications`; error validasi server
  tampil sebagai snackbar. Checkbox komitmen menjadi 5 (lihat catatan 1).
- `adoption_tracking_screen.dart` — menu debug "Demo: ..." dihapus. Status dibaca ulang dari server saat dibuka.
- `adoption_details_screen.dart` — Cancel memanggil `POST /api/applications/{id}/cancel`.
- `payment_screen.dart`, `upload_proof_screen.dart` — nominal/rekening dari server; upload bukti multipart
  (`proof`) ke `/applications/{id}/payment/proofs`; Paid hanya setelah admin memverifikasi.
- `pickup_information_screen.dart` — klinik dan jadwal dari `GET /applications/{id}/pickup`.
- `notification_store.dart`, `notification_center_screen.dart` — notifikasi dimuat dari `GET /api/notifications`;
  tandai-dibaca dikirim ke server.
- `auth_service.dart`, `home_screen.dart`, `api_client.dart` — muat pengajuan saat login/buka Home;
  bersihkan saat logout; tambah `getBytes` untuk mengunduh bukti transfer dengan token.

## Catatan
1. API mewajibkan 5 komitmen (biaya makanan, cek rutin, biaya darurat, jangka panjang, tidak menelantarkan/menjual).
   Form lama hanya punya 3 checkbox, jadi kutambah 2: "biaya (3 kunci sekaligus)" dan "komitmen jangka panjang
   + tidak menelantarkan/menjual (2 kunci)". Kalau mau teks lain, ubah di `adoption_application_screen.dart`.
2. Pengajuan yang dibatalkan tetap ada di riwayat dengan status Cancelled (dulu dihapus dari daftar lokal).
3. Scheduler harus jalan agar kode kedaluwarsa dibatalkan otomatis: `php artisan schedule:work`.
   Saat countdown habis, app juga memicu pemeriksaan lewat `GET /applications/{id}/payment`.
4. Belum disambung: follow-up (laporan masih lokal), endpoint sertifikat (nomor sudah dari server),
   dan form Match -> `/matching` (belum ada di API).

## Belum diuji
Aku tidak punya Flutter/Dart SDK di lingkungan ini, jadi kode belum dikompilasi atau dijalankan
(hanya dicek keseimbangan kurung dan sisa referensi lama). Jalankan `flutter analyze` dulu.

## Alur uji (Laragon + Postman collection di pawmily_api/postman)
1. Login adopter -> Pet detail -> Adopt -> isi 4 langkah -> Submit (tracking: Under review).
2. Admin: `POST /api/admin/applications/{id}/status` -> approved (kode PMY-... muncul di Payment).
3. App: Upload proof -> status Awaiting confirmation.
4. Admin: `POST /api/admin/payments/{id}/verify` -> paid (Pickup information terbuka).
5. Admin: `POST /api/admin/applications/{id}/handover` -> Completed (sertifikat tersedia).
