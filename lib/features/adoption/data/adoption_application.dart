/// Satu kelompok jawaban di ringkasan aplikasi (mis. "Living situation").
class ReviewGroup {
  const ReviewGroup(this.title, this.rows);

  final String title;

  /// Pasangan [label, nilai].
  final List<List<String>> rows;
}

/// Status keputusan shelter. TODO(API): dari backend; Approved / Rejected
/// hanya boleh diubah oleh shelter atau admin.
enum ApplicationStatus { underReview, approved, rejected }

/// Aplikasi adopsi yang sudah dikirim. Nanti diganti response API Laravel.
class AdoptionApplication {
  AdoptionApplication({
    required this.petId,
    required this.reference,
    required this.submittedAt,
    required this.applicantName,
    required this.contactMethod,
    required this.groups,
  });

  /// Id hewan yang dilamar (lihat PetData).
  final String petId;

  /// Contoh: "#PM-0014".
  final String reference;
  final DateTime submittedAt;
  final String applicantName;
  final String contactMethod;
  final List<ReviewGroup> groups;

  ApplicationStatus status = ApplicationStatus.underReview;
  DateTime? decidedAt;

  void setStatus(ApplicationStatus value) {
    status = value;
    decidedAt = value == ApplicationStatus.underReview ? null : DateTime.now();
  }

  bool get isApproved => status == ApplicationStatus.approved;
  bool get isRejected => status == ApplicationStatus.rejected;

  String get statusLabel {
    switch (status) {
      case ApplicationStatus.underReview:
        return 'Under review';
      case ApplicationStatus.approved:
        return 'Approved';
      case ApplicationStatus.rejected:
        return 'Not approved';
    }
  }

  /// Nomor sertifikat adopsi, mis. "PM-CERT-2026-0014".
  String get certificateNumber {
    final digits = reference.replaceAll(RegExp(r'[^0-9]'), '');
    return 'PM-CERT-${(decidedAt ?? submittedAt).year}-$digits';
  }

  /// "14 Dec 2026" (tanggal keputusan; tanggal kirim bila belum diputuskan).
  String get decidedDate {
    final d = decidedAt ?? submittedAt;
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  static int _counter = 13;

  /// Riwayat aplikasi di sesi ini, terbaru di depan (sementara, di memori).
  /// TODO(API): ambil dari endpoint riwayat aplikasi.
  static final List<AdoptionApplication> history = [];

  /// Buat aplikasi baru dengan nomor referensi berurutan (sementara, di memori).
  factory AdoptionApplication.create({
    required String petId,
    required String applicantName,
    required String contactMethod,
    required List<ReviewGroup> groups,
  }) {
    _counter++;
    final application = AdoptionApplication(
      petId: petId,
      reference: '#PM-${_counter.toString().padLeft(4, '0')}',
      submittedAt: DateTime.now(),
      applicantName: applicantName,
      contactMethod: contactMethod,
      groups: groups,
    );
    history.insert(0, application);
    return application;
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "25 Nov"
  String get shortDate => '${submittedAt.day} ${_months[submittedAt.month - 1]}';

  /// "25 Nov 2026"
  String get fullDate => '$shortDate ${submittedAt.year}';
}
