import 'package:flutter/painting.dart';

/// Token warna PawMily (diambil dari sampling piksel desain Figma).
class AppColors {
  AppColors._();

  /// Primary Taupe: tombol utama, link, aksen identitas.
  static const Color primary = Color(0xFF866A5A);

  /// Soft Beige: panel info.
  static const Color softBeige = Color(0xFFEBDED0);

  /// Teks judul dan label.
  static const Color ink = Color(0xFF000000);

  /// Teks sekunder / placeholder / ikon field.
  static const Color muted = Color(0xFF7D7D7B);

  /// Subjudul halaman.
  static const Color subtitle = Color(0xFFB0AEAD);

  /// Border field.
  static const Color fieldBorder = Color(0xFFEEEEEE);

  /// Border tombol back.
  static const Color backBorder = Color(0xFFF3EAE7);

  /// Garis pemisah "atau".
  static const Color divider = Color(0xFFE0E0E0);
  static const Color dividerText = Color(0xFFD6D6D6);

  /// Pesan error validasi.
  static const Color error = Color(0xFFB3261E);

  static const Color white = Color(0xFFFFFFFF);

  /// Gradient header Home/Explore (atas) -> putih (bawah).
  static const Color gradientTop = Color(0xFFEED1C0);

  /// Ikon abu-abu (placeholder search, ikon nav tidak aktif).
  static const Color iconGray = Color(0xFFBFBFBF);

  /// Border search bar.
  static const Color searchBorder = Color(0xFFE1E1E1);

  /// Border chip kategori.
  static const Color chipBorder = Color(0xFFEFEFEF);

  /// Border tombol bulat (filter, like).
  static const Color circleBorder = Color(0xFFE6E6E6);

  /// Teks "See all" dan label nav tidak aktif.
  static const Color softGray = Color(0xFFB0AEAD);
}
