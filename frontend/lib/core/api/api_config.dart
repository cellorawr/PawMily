import 'package:flutter/foundation.dart';

/// Alamat backend Laravel.
///
/// - Chrome / desktop : php artisan serve  -> http://127.0.0.1:8000
/// - Emulator Android : 10.0.2.2 (alias ke localhost komputer)
/// - HP asli          : ganti [override] dengan IP komputer, mis. http://192.168.1.5:8000
///   (jalankan server dengan: php artisan serve --host=0.0.0.0)
class ApiConfig {
  ApiConfig._();

  /// Isi bila ingin memaksa alamat tertentu (tanpa "/api" di belakang).
  static const String override = '';

  static String get host {
    if (override.isNotEmpty) return override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static String get baseUrl => '$host/api';

  /// Laravel membuat URL foto dari APP_URL di .env. Bila APP_URL berbeda dari
  /// alamat yang dipakai aplikasi, host-nya diganti supaya foto tetap terbuka.
  static String fixUrl(String url) {
    final u = Uri.tryParse(url);
    if (u == null) return url;
    return '$host${u.path}';
  }
}
