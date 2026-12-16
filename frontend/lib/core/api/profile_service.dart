import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../data/user_store.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'api_exception.dart';

/// Simpan profil, foto, dan pengaturan ke server.
class ProfileService {
  ProfileService._();

  static final ApiClient _api = ApiClient.instance;

  static Future<void> save({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String address,
  }) async {
    final res = await _api.post('/me', body: {
      'name': name.trim(),
      'username': username.trim().isEmpty ? null : username.trim(),
      'email': email.trim(),
      'phone': phone.trim().isEmpty ? null : phone.trim(),
      'address': address.trim().isEmpty ? null : address.trim(),
    });
    final user = res['data'];
    if (user is Map<String, dynamic>) userStore.applyServer(user);
  }

  static Future<void> uploadPhoto(Uint8List bytes, String fileName) async {
    await _api.postMultipart('/me', fileField: 'photo', fileBytes: bytes, fileName: fileName);
  }

  static Future<void> removePhoto() async {
    await _api.post('/me', body: {'remove_photo': true});
  }

  /// Unduh foto profil dari server (dipanggil setelah login/pemulihan sesi).
  static Future<void> syncPhoto(Map<String, dynamic> user) async {
    final url = user['photo_url'] as String?;
    if (url == null || url.isEmpty) return;
    try {
      final res = await http.get(Uri.parse(ApiConfig.fixUrl(url)));
      if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
        userStore.setPhoto(res.bodyBytes);
      }
    } catch (_) {
      // Foto gagal diunduh: aplikasi tetap jalan tanpa foto.
    }
  }

  /// Pengingat follow-up disimpan di server agar pengingat terkirim walau
  /// aplikasi tertutup. Gagal diam-diam; nilai lokal tetap berlaku.
  static Future<void> setFollowUpReminders(bool on) async {
    if (!_api.hasToken) return;
    try {
      await _api.post('/me', body: {
        'preferences': {'followup_reminders': on},
      });
    } on ApiException catch (_) {}
  }
}
