import 'package:flutter/foundation.dart';

/// Penyimpan sementara hewan favorit (di memori).
/// Nanti diganti state management + API favorites.
class FavoritesStore extends ChangeNotifier {
  // Di desain, Orien tampil sudah di-like.
  final Set<String> _ids = {'orien'};

  /// Id favorit sesuai urutan ditambahkan (terbaru terakhir).
  List<String> get ids => _ids.toList(growable: false);

  bool isLiked(String id) => _ids.contains(id);

  void clear() {
    if (_ids.isEmpty) return;
    _ids.clear();
    notifyListeners();
  }

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }
}

final FavoritesStore favoritesStore = FavoritesStore();
