import 'dart:typed_data';

/// Laporan follow-up pasca adopsi (hari ke-7 / 30 / 90).
/// Jadwal ini rancangan monitoring PawMily, bukan standar medis.
/// Dikirim ke POST /api/applications/{id}/follow-ups (lihat FollowUpService).
class FollowUpReport {
  FollowUpReport({
    required this.petId,
    required this.day,
    required this.condition,
    required this.signs,
    required this.notes,
    this.photo,
    DateTime? submittedAt,
  }) : submittedAt = submittedAt ?? DateTime.now();

  final String petId;
  final int day;
  final String condition;
  final List<String> signs;
  final String notes;
  final Uint8List? photo;
  final DateTime submittedAt;

  static const List<int> days = [7, 30, 90];

  /// Laporan yang sudah dikirim di sesi ini (memori).
  static final List<FollowUpReport> all = [];

  static FollowUpReport? find(String petId, int day) {
    for (final r in all) {
      if (r.petId == petId && r.day == day) return r;
    }
    return null;
  }

  /// Hari laporan berikutnya yang belum dikirim (null bila semua sudah).
  static int? nextDay(String petId) {
    for (final d in days) {
      if (find(petId, d) == null) return d;
    }
    return null;
  }

  static void save(FollowUpReport report) {
    all.removeWhere((r) => r.petId == report.petId && r.day == report.day);
    all.insert(0, report);
  }
}
