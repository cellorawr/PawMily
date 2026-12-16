import 'package:flutter/foundation.dart' show ValueNotifier;

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';

/// Kategori notifikasi (sesuai filter di Notification center).
enum NotifCategory { application, document, followUp }

/// Tujuan saat notifikasi diketuk.
enum NotifTarget { none, tracking, payment, pickup, certificate, followUp }

/// Satu notifikasi yang dicatat dari aktivitas nyata di app (kirim aplikasi,
/// pembayaran, penolakan, follow-up, ...).
/// Notifikasi aplikasi/pembayaran datang dari GET /api/notifications
/// (id berawalan "srv-"); catatan lokal (mis. laporan follow-up) tetap di sini.
class StoredNotif {
  StoredNotif({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.target,
    required this.reference,
    required this.petId,
    this.day,
    DateTime? at,
  }) : at = at ?? DateTime.now();

  final String id;
  final NotifCategory category;
  final String title;
  final String body;
  final NotifTarget target;

  /// Nomor aplikasi terkait, mis. "#PM-0014".
  final String reference;
  final String petId;

  /// Hari follow-up (7/30/90) bila target-nya form follow-up.
  final int? day;
  final DateTime at;
}

class NotificationStore {
  NotificationStore._();

  /// Terbaru di depan.
  static final List<StoredNotif> items = [];

  /// Id notifikasi yang sudah dibaca (bertahan selama app berjalan).
  static final Set<String> read = {};

  /// Notifikasi contoh yang awalnya belum dibaca (lihat Notification center).
  /// TODO(API): hapus saat notifikasi datang dari backend.
  static const List<String> sampleUnread = ['doc-vacc'];

  /// Naik tiap ada perubahan, supaya titik di ikon lonceng ikut diperbarui.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static bool get hasUnread =>
      items.any((n) => !read.contains(n.id)) || sampleUnread.any((id) => !read.contains(id));

  static void markRead(Iterable<String> ids) {
    final list = ids.toList();
    read.addAll(list);
    revision.value++;
    // Beritahu server untuk notifikasi yang berasal dari server.
    for (final id in list) {
      if (!id.startsWith('srv-')) continue;
      final n = id.substring(4);
      ApiClient.instance.post('/notifications/$n/read').then((_) {}, onError: (_) {});
    }
  }

  static NotifCategory _category(String? v) {
    switch (v) {
      case 'document':
        return NotifCategory.document;
      case 'follow_up':
        return NotifCategory.followUp;
      default:
        return NotifCategory.application;
    }
  }

  static NotifTarget _target(String? v) {
    switch (v) {
      case 'tracking':
        return NotifTarget.tracking;
      case 'payment':
        return NotifTarget.payment;
      case 'pickup':
        return NotifTarget.pickup;
      case 'certificate':
        return NotifTarget.certificate;
      case 'follow_up':
        return NotifTarget.followUp;
      default:
        return NotifTarget.none;
    }
  }

  /// Ambil notifikasi dari server dan ganti catatan "srv-" yang lama.
  static Future<void> syncFromServer() async {
    if (!ApiClient.instance.hasToken) return;
    try {
      final res = await ApiClient.instance.get('/notifications');
      final fresh = <StoredNotif>[];
      for (final raw in (res['data'] as List? ?? const [])) {
        final j = (raw as Map).cast<String, dynamic>();
        final id = 'srv-${j['id']}';
        if (j['read'] == true) read.add(id);
        fresh.add(StoredNotif(
          id: id,
          category: _category(j['category'] as String?),
          title: '${j['title']}',
          body: '${j['body']}',
          target: _target(j['target'] as String?),
          reference: (j['reference'] as String?) ?? '',
          petId: (j['pet_slug'] as String?) ?? '',
          day: j['day'] as int?,
          at: DateTime.tryParse('${j['created_at']}')?.toLocal(),
        ));
      }
      items.removeWhere((n) => n.id.startsWith('srv-'));
      items
        ..addAll(fresh)
        ..sort((a, b) => b.at.compareTo(a.at));
      revision.value++;
    } on ApiException catch (_) {}
  }

  /// Dipanggil saat logout.
  static void clearAll() {
    items.clear();
    read.clear();
    revision.value++;
  }

  static void log({
    required String id,
    required NotifCategory category,
    required String title,
    required String body,
    required NotifTarget target,
    required String reference,
    required String petId,
    int? day,
  }) {
    items.removeWhere((n) => n.id == id);
    revision.value++;
    items.insert(
      0,
      StoredNotif(
        id: id,
        category: category,
        title: title,
        body: body,
        target: target,
        reference: reference,
        petId: petId,
        day: day,
      ),
    );
  }

  /// Hapus notifikasi satu aplikasi, kecuali yang id-nya [keep].
  static void clearFor(String reference, {String? keep}) {
    items.removeWhere((n) => n.reference == reference && n.id != keep);
    revision.value++;
  }
}
