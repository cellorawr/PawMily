import '../data/favorites_store.dart';
import '../data/pet_data.dart';
import '../data/user_store.dart';
import '../../features/adoption/data/adoption_application.dart';
import 'api_client.dart';
import '../../features/adoption/data/adoption_service.dart';
import '../../features/adoption/data/follow_up_service.dart';
import '../../features/notification/data/notification_store.dart';
import 'profile_service.dart';
import 'api_exception.dart';

/// Register, login, logout, dan pemulihan sesi.
class AuthService {
  AuthService._();

  static final ApiClient _api = ApiClient.instance;

  static Future<void> login({required String email, required String password}) async {
    final res = await _api.post('/login', body: {'email': email.trim(), 'password': password});
    await _afterAuth(res);
  }

  static Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmation,
  }) async {
    final res = await _api.post('/register', body: {
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
      'password_confirmation': confirmation,
      'commitment': true, // kotak komitmen sudah dicentang di layar
    });
    await _afterAuth(res);
  }

  static Future<void> _afterAuth(Map<String, dynamic> res) async {
    final token = res['token'] as String?;
    final user = res['user'];
    if (token == null || user is! Map<String, dynamic>) {
      throw ApiException('Unexpected response from the server.');
    }
    await _api.saveToken(token);
    userStore.reset();
    userStore.applyServer(user);
    await PetData.refresh();
    await favoritesStore.load();
    await AdoptionService.loadAll();
    FollowUpService.loadAll();
    await NotificationStore.syncFromServer();
    ProfileService.syncPhoto(user); // tanpa await: foto menyusul
  }

  /// Dipakai saat aplikasi dibuka. true bila sesi masih berlaku.
  static Future<bool> restore() async {
    if (!_api.hasToken) return false;
    try {
      final res = await _api.get('/me');
      final user = res['data'];
      if (user is Map<String, dynamic>) {
        userStore.applyServer(user);
        ProfileService.syncPhoto(user);
      }
      await PetData.refresh();
      await favoritesStore.load();
      await AdoptionService.loadAll();
      FollowUpService.loadAll();
      await NotificationStore.syncFromServer();
      return true;
    } on ApiException catch (_) {
      // 401: token tidak berlaku lagi (sudah dihapus oleh ApiClient).
      // Gangguan jaringan: token disimpan, pengguna login ulang manual.
      return false;
    }
  }

  static Future<void> logout() async {
    try {
      await _api.post('/logout');
    } on ApiException catch (_) {
      // Tetap keluar dari perangkat ini walau server tidak terjangkau.
    }
    await clearLocal();
  }

  static Future<void> clearLocal() async {
    await _api.clearToken();
    userStore.reset();
    favoritesStore.clear();
    AdoptionApplication.history.clear();
    NotificationStore.clearAll();
    PetData.clearLive();
  }
}
