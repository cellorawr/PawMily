import 'dart:typed_data';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'adoption_application.dart';
import 'follow_up_report.dart';

/// Laporan follow-up ke/dari server (teks + foto privat).
class FollowUpService {
  FollowUpService._();

  static final ApiClient _api = ApiClient.instance;

  static const _toApi = {
    'Healthy': 'healthy',
    'Needs attention': 'needs_attention',
    'See a vet': 'see_vet',
  };
  static const _fromApi = {
    'healthy': 'Healthy',
    'needs_attention': 'Needs attention',
    'see_vet': 'See a vet',
  };

  /// Pengajuan Completed milik hewan ini (yang terbaru).
  static AdoptionApplication? applicationFor(String petId) {
    for (final a in AdoptionApplication.history) {
      if (a.petId == petId && a.isCompleted && a.serverId != null) return a;
    }
    return null;
  }

  /// GET /applications/{id}/follow-ups lalu isi [FollowUpReport.all].
  static Future<void> load(AdoptionApplication a) async {
    if (a.serverId == null) return;
    try {
      final res = await _api.get('/applications/${a.serverId}/follow-ups');
      final data = (res['data'] as Map?)?.cast<String, dynamic>() ?? const {};
      final reports = data['reports'];
      FollowUpReport.all.removeWhere((r) => r.petId == a.petId);
      if (reports is Map && reports['data'] is List) {
        _fill(a, reports['data'] as List);
      } else if (reports is List) {
        _fill(a, reports);
      }
    } on ApiException catch (_) {}
  }

  static void _fill(AdoptionApplication a, List list) {
    for (final raw in list) {
      final j = (raw as Map).cast<String, dynamic>();
      FollowUpReport.all.add(FollowUpReport(
        petId: a.petId,
        day: j['day'] as int,
        condition: _fromApi[j['condition']] ?? 'Healthy',
        signs: [for (final s in (j['signs'] as List? ?? const [])) '$s'],
        notes: (j['notes'] as String?) ?? '',
        submittedAt: DateTime.tryParse('${j['submitted_at']}')?.toLocal(),
      ));
    }
    FollowUpReport.all.sort((x, y) => y.submittedAt.compareTo(x.submittedAt));
  }

  /// Muat laporan semua adopsi yang sudah selesai.
  static Future<void> loadAll() async {
    for (final a in List.of(AdoptionApplication.history)) {
      if (a.isCompleted) await load(a);
    }
  }

  /// POST /applications/{id}/follow-ups (multipart, foto opsional).
  static Future<void> submit({
    required AdoptionApplication app,
    required int day,
    required String condition,
    required List<String> signs,
    required String notes,
    Uint8List? photo,
  }) async {
    await _api.postMultipart(
      '/applications/${app.serverId}/follow-ups',
      fields: {
        'day': '$day',
        'condition': _toApi[condition] ?? 'healthy',
        for (var i = 0; i < signs.length; i++) 'signs[$i]': signs[i],
        if (notes.isNotEmpty) 'notes': notes,
      },
      fileField: photo == null ? null : 'photo',
      fileBytes: photo,
      fileName: 'followup.jpg',
    );
    await load(app);
  }
}
