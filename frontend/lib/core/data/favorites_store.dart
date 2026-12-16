import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import 'pet_data.dart';

/// Hewan favorit. Perubahan langsung terlihat (optimistis) lalu disimpan ke
/// server; bila gagal, perubahan dibatalkan.
class FavoritesStore extends ChangeNotifier {
  // Sebelum data server dimuat (mis. offline) Orien tampil di-like seperti desain.
  final Set<String> _ids = {'orien'};

  /// Id (slug) favorit sesuai urutan ditambahkan (terbaru terakhir).
  List<String> get ids => _ids.toList(growable: false);

  bool isLiked(String id) => _ids.contains(id);

  void clear() {
    if (_ids.isEmpty) return;
    _ids.clear();
    notifyListeners();
  }

  /// Ganti isi dengan GET /api/favorites.
  Future<void> load() async {
    if (!ApiClient.instance.hasToken) return;
    try {
      final res = await ApiClient.instance.get('/favorites');
      final slugs = [
        for (final raw in (res['data'] as List? ?? const [])) (raw as Map<String, dynamic>)['slug'] as String,
      ];
      _ids
        ..clear()
        ..addAll(slugs.reversed); // server: terbaru dulu; di sini terbaru terakhir
      notifyListeners();
    } on ApiException catch (_) {}
  }

  void toggle(String id) {
    final liked = !_ids.contains(id);
    liked ? _ids.add(id) : _ids.remove(id);
    notifyListeners();
    _sync(id, liked);
  }

  Future<void> _sync(String slug, bool liked) async {
    final serverId = PetData.serverIdOf(slug);
    final api = ApiClient.instance;
    if (serverId == null || !api.hasToken) return;
    try {
      if (liked) {
        await api.post('/pets/$serverId/favorite');
      } else {
        await api.delete('/pets/$serverId/favorite');
      }
    } on ApiException catch (_) {
      // Gagal menyimpan: kembalikan tampilan seperti semula.
      liked ? _ids.remove(slug) : _ids.add(slug);
      notifyListeners();
    }
  }
}

final FavoritesStore favoritesStore = FavoritesStore();
