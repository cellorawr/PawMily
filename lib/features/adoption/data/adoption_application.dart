/// Satu kelompok jawaban di ringkasan aplikasi (mis. "Living situation").
class ReviewGroup {
  const ReviewGroup(this.title, this.rows);

  final String title;

  /// Pasangan [label, nilai].
  final List<List<String>> rows;
}

/// Aplikasi adopsi yang sudah dikirim. Nanti diganti response API Laravel.
class AdoptionApplication {
  const AdoptionApplication({
    required this.reference,
    required this.submittedAt,
    required this.applicantName,
    required this.contactMethod,
    required this.groups,
  });

  /// Contoh: "#PM-0014".
  final String reference;
  final DateTime submittedAt;
  final String applicantName;
  final String contactMethod;
  final List<ReviewGroup> groups;

  static int _counter = 13;

  /// Buat aplikasi baru dengan nomor referensi berurutan (sementara, di memori).
  factory AdoptionApplication.create({
    required String applicantName,
    required String contactMethod,
    required List<ReviewGroup> groups,
  }) {
    _counter++;
    return AdoptionApplication(
      reference: '#PM-${_counter.toString().padLeft(4, '0')}',
      submittedAt: DateTime.now(),
      applicantName: applicantName,
      contactMethod: contactMethod,
      groups: groups,
    );
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "25 Nov"
  String get shortDate => '${submittedAt.day} ${_months[submittedAt.month - 1]}';

  /// "25 Nov 2026"
  String get fullDate => '$shortDate ${submittedAt.year}';
}
