import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../api/profile_service.dart';

/// Data pengguna + preferensi pengaturan (sementara, di memori).
/// Awalnya kosong: foto dan nama diisi lewat Profile > Manage Profile.
/// TODO(API): ganti dengan data dari login/profil Laravel dan simpan pengaturan
/// ke server atau penyimpanan lokal.
class UserStore extends ChangeNotifier {
  String _name = '';
  String _username = '';
  String _email = '';
  String _phone = '';
  String _address = '';
  Uint8List? _photo;

  String get name => _name;
  String get username => _username;
  String get email => _email;
  String get phone => _phone;
  String get address => _address;
  Uint8List? get photo => _photo;

  bool get hasName => _name.trim().isNotEmpty;
  bool get hasPhoto => _photo != null;

  /// Nama depan untuk sapaan ("Welcome back, ...").
  String get firstName => hasName ? _name.trim().split(RegExp(r'\s+')).first : '';

  /// Isi data pengguna dari response API (login, register, GET /me).
  void applyServer(Map<String, dynamic> u) {
    _name = (u['name'] as String?) ?? _name;
    _username = (u['username'] as String?) ?? _username;
    _email = (u['email'] as String?) ?? _email;
    _phone = (u['phone'] as String?) ?? _phone;
    _address = (u['address'] as String?) ?? _address;
    final prefs = u['preferences'];
    if (prefs is Map && prefs['followup_reminders'] is bool) {
      _toggles['followupReminders'] = prefs['followup_reminders'] as bool;
    }
    notifyListeners();
  }

  /// Dipanggil setelah Register: simpan data yang diisi saat daftar.
  /// TODO(API): ganti dengan data user dari response register.
  void signUp({required String name, required String email, String phone = ''}) {
    reset();
    _name = name.trim();
    _email = email.trim();
    _phone = phone.trim();
    _username = _slug(_name, _email);
    notifyListeners();
  }

  /// Dipanggil setelah Login. Bila akun sama dengan yang baru daftar, datanya
  /// dipertahankan; kalau tidak, nama diturunkan dari email sampai API
  /// mengirim nama asli. TODO(API): pakai nama dari response login.
  void signIn(String email) {
    final e = email.trim();
    if (_email.toLowerCase() != e.toLowerCase()) {
      reset();
      _email = e;
    }
    if (_name.isEmpty) _name = _nameFromEmail(e);
    if (_username.isEmpty) _username = _slug(_name, e);
    notifyListeners();
  }

  static String _nameFromEmail(String email) {
    final local = email.split('@').first;
    final words = local.split(RegExp(r'[._\-]+')).where((w) => w.isNotEmpty);
    return words.map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  static String _slug(String name, String email) {
    var s = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (s.length < 3) s = email.split('@').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._]'), '');
    return s.length > 20 ? s.substring(0, 20) : s;
  }

  void updateProfile({String? name, String? username, String? email, String? phone, String? address}) {
    _name = name?.trim() ?? _name;
    _username = username?.trim() ?? _username;
    _email = email?.trim() ?? _email;
    _phone = phone?.trim() ?? _phone;
    _address = address?.trim() ?? _address;
    notifyListeners();
  }

  void setPhoto(Uint8List? bytes) {
    _photo = bytes;
    notifyListeners();
  }

  // ---- Preferensi (toggle) ----

  static const Map<String, bool> _defaults = {
    'push': true,
    'adoption': true,
    'matches': true,
    'articles': false,
    'followup': true,
    'email': false,
    'sound': true,
    'biometric': false,
    'twoStep': false,
    'loginAlerts': true,
    'followupReminders': true,
    'sharePhotos': false,
  };

  final Map<String, bool> _toggles = Map.of(_defaults);

  bool isOn(String key) => _toggles[key] ?? false;

  void setOn(String key, bool value) {
    _toggles[key] = value;
    notifyListeners();
    if (key == 'followupReminders') ProfileService.setFollowUpReminders(value);
  }

  // ---- Bahasa & frekuensi follow-up ----

  String _language = 'en';
  String get language => _language;

  void setLanguage(String code) {
    _language = code;
    notifyListeners();
  }

  /// 'weekly' | 'biweekly' | 'monthly'
  String _followUpEvery = 'biweekly';
  String get followUpEvery => _followUpEvery;

  void setFollowUpEvery(String v) {
    _followUpEvery = v;
    notifyListeners();
  }

  // ---- Penulis artikel yang diikuti ----

  final Set<String> _followedAuthors = {};

  bool isFollowing(String author) => _followedAuthors.contains(author);

  void toggleFollow(String author) {
    if (!_followedAuthors.remove(author)) _followedAuthors.add(author);
    notifyListeners();
  }

  /// Hapus semua data (dipakai saat akun dihapus / logout).
  void reset() {
    _name = '';
    _username = '';
    _email = '';
    _phone = '';
    _address = '';
    _photo = null;
    _toggles
      ..clear()
      ..addAll(_defaults);
    _language = 'en';
    _followUpEvery = 'biweekly';
    _followedAuthors.clear();
    notifyListeners();
  }
}

final UserStore userStore = UserStore();
