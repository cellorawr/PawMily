import 'dart:typed_data';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/data/pet_records.dart';
import 'adoption_application.dart';

/// Semua panggilan API untuk pengajuan adopsi, pembayaran, dan pickup.
class AdoptionService {
  AdoptionService._();

  static final ApiClient _api = ApiClient.instance;

  static Map<String, dynamic> _data(Map<String, dynamic> res) =>
      (res['data'] as Map?)?.cast<String, dynamic>() ?? const {};

  /// GET /applications: ganti isi [AdoptionApplication.history].
  /// Objek yang sudah ada diperbarui di tempat supaya layar yang
  /// memegangnya tetap sinkron.
  static Future<void> loadAll() async {
    if (!_api.hasToken) return;
    try {
      final res = await _api.get('/applications');
      final byId = {
        for (final a in AdoptionApplication.history)
          if (a.serverId != null) a.serverId!: a,
      };
      final next = <AdoptionApplication>[];
      for (final raw in (res['data'] as List? ?? const [])) {
        final j = (raw as Map).cast<String, dynamic>();
        final existing = byId[j['id']];
        if (existing != null) {
          existing.applyJson(j);
          next.add(existing);
        } else {
          next.add(AdoptionApplication.fromJson(j));
        }
      }
      AdoptionApplication.history
        ..clear()
        ..addAll(next);
    } on ApiException catch (_) {}
  }

  /// POST /applications. Melempar [ApiException] bila ditolak server.
  static Future<AdoptionApplication> submit({
    required int petServerId,
    required String contactMethod, // whatsapp | phone | email
    required Map<String, dynamic> answers,
    required Map<String, bool> commitments,
  }) async {
    final res = await _api.post('/applications', body: {
      'pet_id': petServerId,
      'contact_method': contactMethod,
      'answers': answers,
      'commitments': commitments,
    });
    final app = AdoptionApplication.fromJson(_data(res));
    AdoptionApplication.history.insert(0, app);
    return app;
  }

  /// Muat ulang satu pengajuan (status, pembayaran, bukti, pickup).
  /// Memanggil endpoint payment bila sudah Approved: server memeriksa
  /// kedaluwarsa kode saat endpoint itu dibuka.
  static Future<void> refresh(AdoptionApplication a) async {
    final id = a.serverId;
    if (id == null || !_api.hasToken) return;
    try {
      if (a.status == ApplicationStatus.approved &&
          (a.payment == PaymentStatus.pending || a.payment == PaymentStatus.proofRejected)) {
        try {
          await _api.get('/applications/$id/payment');
        } on ApiException catch (e) {
          if (e.isUnauthorized) rethrow;
        }
      }
      final res = await _api.get('/applications/$id');
      a.applyJson(_data(res));
      if (a.payment == PaymentStatus.paid || a.isCompleted) {
        await loadPickup(a);
      }
    } on ApiException catch (_) {}
  }

  /// POST /applications/{id}/payment/proofs (multipart).
  static Future<void> uploadProof(AdoptionApplication a, Uint8List bytes, String fileName) async {
    final res = await _api.postMultipart(
      '/applications/${a.serverId}/payment/proofs',
      fileField: 'proof',
      fileBytes: bytes,
      fileName: fileName,
    );
    a.applyPayment(_data(res), pendingBytes: bytes);
    await refresh(a);
  }

  /// POST /applications/{id}/cancel (hanya sebelum Approved).
  static Future<void> cancel(AdoptionApplication a) async {
    final res = await _api.post('/applications/${a.serverId}/cancel');
    a.applyJson(_data(res));
  }

  /// GET /applications/{id}/pickup (hanya setelah Paid).
  static Future<void> loadPickup(AdoptionApplication a) async {
    try {
      final res = await _api.get('/applications/${a.serverId}/pickup');
      final d = _data(res);
      final c = d['clinic'];
      if (c is Map) {
        a.clinic = PickupClinic(
          name: '${c['name'] ?? '-'}',
          address: '${c['address'] ?? '-'}',
          phone: '${c['phone'] ?? '-'}',
          hours: '${c['hours'] ?? '-'}',
        );
      }
      a.pickupAt = DateTime.tryParse('${d['scheduled_at']}')?.toLocal();
      a.pickupNotes = d['notes'] as String?;
      final code = d['pickup_code'] as String?;
      if (code != null) a.applyPickupCode(code);
    } on ApiException catch (_) {}
  }
}
