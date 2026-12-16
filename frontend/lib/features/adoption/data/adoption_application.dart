import 'dart:typed_data';

import '../../../core/data/pet_records.dart';
import 'adoption_service.dart';

/// Satu kelompok jawaban di ringkasan aplikasi (mis. "Living situation").
class ReviewGroup {
  const ReviewGroup(this.title, this.rows);

  final String title;

  /// Pasangan [label, nilai].
  final List<List<String>> rows;
}

/// Status pengajuan (blueprint 6.1). Datang dari backend; hanya shelter/rescuer
/// yang memutuskan Approved/Rejected, dan admin yang memperbarui status.
/// User tidak pernah mengubahnya sendiri.
enum ApplicationStatus { underReview, approved, rejected, cancelled, completed }

/// Status pembayaran (blueprint 6.2). Paid hanya setelah validasi admin.
enum PaymentStatus { none, pending, awaitingConfirmation, proofRejected, paid, expired }

/// Satu bukti transfer yang diunggah (riwayat tidak boleh ditimpa).
class PaymentProof {
  PaymentProof(this.bytes, this.name, {DateTime? uploadedAt, this.serverId})
      : uploadedAt = uploadedAt ?? DateTime.now();

  /// Isi gambar. Kosong untuk bukti lama yang hanya ada di server.
  Uint8List bytes;
  final String name;
  final DateTime uploadedAt;
  final int? serverId;

  bool get hasImage => bytes.isNotEmpty;
}

/// Pengajuan adopsi. Data berasal dari API Laravel ([fromJson]/[applyJson]);
/// objek yang sama dipakai bersama oleh banyak layar, jadi pembaruan dari
/// server dilakukan di tempat (in-place).
class AdoptionApplication {
  AdoptionApplication({
    required this.petId,
    required this.reference,
    required this.submittedAt,
    required this.applicantName,
    required this.contactMethod,
    required this.groups,
    this.serverId,
  });

  /// Id numerik di database Laravel.
  final int? serverId;

  /// Slug hewan yang dilamar (lihat PetData).
  final String petId;

  /// Contoh: "#PM-0014".
  final String reference;
  final DateTime submittedAt;
  final String applicantName;
  final String contactMethod;
  final List<ReviewGroup> groups;

  ApplicationStatus status = ApplicationStatus.underReview;
  PaymentStatus payment = PaymentStatus.none;
  DateTime? decidedAt;
  DateTime? paymentIssuedAt;
  DateTime? completedAt;
  String? paymentCode;
  String? proofRejectReason;
  final List<PaymentProof> proofs = [];

  // Dari server
  int? paymentId;
  int? paymentAmount;
  PaymentAccount? account;
  String? _certNumber;
  String? _pickupCode;
  DateTime? _deadline;

  /// Klinik mitra, dimuat setelah pembayaran Paid.
  PickupClinic? clinic;
  DateTime? pickupAt;
  String? pickupNotes;

  bool _syncing = false;

  /// Batas pembayaran 24 jam sejak kode diterbitkan (waktu server).
  static const Duration paymentWindow = Duration(hours: 24);

  // --- dari / ke server ------------------------------------------------------

  static DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

  static ApplicationStatus _status(String? s) {
    switch (s) {
      case 'approved':
        return ApplicationStatus.approved;
      case 'rejected':
        return ApplicationStatus.rejected;
      case 'cancelled':
        return ApplicationStatus.cancelled;
      case 'completed':
        return ApplicationStatus.completed;
      default:
        return ApplicationStatus.underReview; // submitted, under_review, interview
    }
  }

  static PaymentStatus _payStatus(String? s) {
    switch (s) {
      case 'pending_payment':
        return PaymentStatus.pending;
      case 'awaiting_confirmation':
        return PaymentStatus.awaitingConfirmation;
      case 'rejected':
        return PaymentStatus.proofRejected;
      case 'paid':
        return PaymentStatus.paid;
      case 'expired':
      case 'cancelled':
        return PaymentStatus.expired;
      default:
        return PaymentStatus.none;
    }
  }

  static String _contactLabel(String? v) {
    switch (v) {
      case 'phone':
        return 'Phone call';
      case 'email':
        return 'Email';
      default:
        return 'WhatsApp';
    }
  }

  /// Ringkasan jawaban dari data `answers` di server.
  static List<ReviewGroup> _groupsFrom(Map<String, dynamic> answers, String? contact) {
    Map<String, dynamic> m(String k) => (answers[k] as Map?)?.cast<String, dynamic>() ?? const {};
    String v(Map<String, dynamic> x, String k) => (x[k] ?? '-').toString();
    final p = m('personal');
    final l = m('living');
    final e = m('experience');
    final allowed = l['landlord_allows'];
    return [
      ReviewGroup('Personal information', [
        ['Full name', v(p, 'full_name')],
        ['Age', v(p, 'age')],
        ['Phone / WhatsApp', v(p, 'phone')],
        ['Email', v(p, 'email')],
        ['Address', '${v(p, 'address')}, ${v(p, 'city')}'],
        ['Preferred contact', _contactLabel(contact)],
      ]),
      ReviewGroup('Living situation', [
        ['Home', v(l, 'home_type')],
        ['Ownership', v(l, 'tenure')],
        if (allowed != null) ['Pets allowed', '$allowed'],
        ['Household', v(l, 'household_agrees')],
        ['Other pets', v(l, 'other_pets')],
      ]),
      ReviewGroup('Experience & care plan', [
        ['Experience', v(e, 'experience')],
        ['Time alone', v(e, 'time_alone')],
        ['When traveling', v(e, 'travel_plan')],
        ['Care costs', v(e, 'care_costs')],
        ['Reason', v(e, 'reason')],
      ]),
    ];
  }

  factory AdoptionApplication.fromJson(Map<String, dynamic> j) {
    final answers = (j['answers'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    final personal = (answers['personal'] as Map?)?.cast<String, dynamic>() ?? const {};
    final pet = (j['pet'] as Map?)?.cast<String, dynamic>() ?? const {};
    final contact = j['contact_method'] as String?;
    final a = AdoptionApplication(
      serverId: j['id'] as int?,
      petId: (pet['slug'] as String?) ?? '',
      reference: (j['reference'] as String?) ?? '#PM-0000',
      submittedAt: _date(j['submitted_at']) ?? DateTime.now(),
      applicantName: (personal['full_name'] as String?) ?? '',
      contactMethod: _contactLabel(contact),
      groups: _groupsFrom(answers, contact),
    );
    a.applyJson(j);
    return a;
  }

  /// Perbarui status dari response ApplicationResource.
  void applyJson(Map<String, dynamic> j) {
    status = _status(j['status'] as String?);
    decidedAt = _date(j['decided_at']);
    completedAt = _date(j['completed_at']);
    _certNumber = j['certificate_number'] as String?;
    _pickupCode = j['pickup_code'] as String?;
    final p = j['payment'];
    if (p is Map<String, dynamic>) {
      applyPayment(p);
    } else if (status != ApplicationStatus.approved && status != ApplicationStatus.completed && payment != PaymentStatus.expired) {
      payment = PaymentStatus.none;
    }
  }

  /// Perbarui data pembayaran dari response PaymentResource.
  /// [pendingBytes]: gambar bukti yang baru diunggah, untuk thumbnail.
  void applyPayment(Map<String, dynamic> p, {Uint8List? pendingBytes}) {
    paymentId = p['id'] as int?;
    payment = _payStatus(p['status'] as String?);
    paymentCode = p['code'] as String?;
    paymentAmount = p['amount'] as int?;
    final bank = p['bank_name'] as String?;
    if (bank != null) {
      account = PaymentAccount(
        bank: bank,
        number: (p['account_number'] as String?) ?? '-',
        holder: (p['account_holder'] as String?) ?? '-',
      );
    }
    paymentIssuedAt = _date(p['issued_at']);
    proofRejectReason = p['reject_reason'] as String?;

    // Hitung mundur memakai jam server (bukan jam perangkat): sisa waktu =
    // expires_at - server_time, lalu ditambahkan ke jam perangkat sekarang.
    final expires = DateTime.tryParse('${p['expires_at']}');
    final serverNow = DateTime.tryParse('${p['server_time']}');
    if (expires != null && serverNow != null) {
      _deadline = DateTime.now().add(expires.difference(serverNow));
    }

    final raw = p['proofs'];
    if (raw is List) {
      final known = {for (final x in proofs) if (x.serverId != null) x.serverId!: x};
      final next = <PaymentProof>[];
      for (var i = 0; i < raw.length; i++) {
        final m = (raw[i] as Map).cast<String, dynamic>();
        final id = m['id'] as int?;
        var proof = known[id];
        proof ??= PaymentProof(
          // bukti terbaru yang baru saja diunggah memakai gambar lokalnya
          (i == raw.length - 1 && pendingBytes != null) ? pendingBytes : Uint8List(0),
          (m['original_name'] as String?) ?? 'proof',
          uploadedAt: _date(m['uploaded_at']),
          serverId: id,
        );
        next.add(proof);
      }
      proofs
        ..clear()
        ..addAll(next);
    }
  }

  void applyPickupCode(String code) => _pickupCode = code;

  // --- tenggat pembayaran -----------------------------------------------------

  DateTime? get paymentDeadline => _deadline ?? paymentIssuedAt?.add(paymentWindow);

  Duration get timeLeft {
    final end = paymentDeadline;
    if (end == null) return Duration.zero;
    final left = end.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Dipanggil layar tiap detik. Pembatalan karena kedaluwarsa dilakukan
  /// SERVER (waktu server; bukti yang menunggu admin mencegah pembatalan).
  /// Di sini hanya meminta server memeriksa ulang saat hitung mundur habis.
  /// Selalu mengembalikan false: status berubah setelah server menjawab.
  bool refreshExpiry() {
    if (status != ApplicationStatus.approved || serverId == null || _syncing) return false;
    final unpaid = payment == PaymentStatus.pending || payment == PaymentStatus.proofRejected;
    if (unpaid && timeLeft == Duration.zero) {
      _syncing = true;
      AdoptionService.refresh(this).whenComplete(() => _syncing = false);
    }
    return false;
  }

  // --- turunan -------------------------------------------------------------

  bool get isApproved => status == ApplicationStatus.approved;
  bool get isRejected => status == ApplicationStatus.rejected;
  bool get isCancelled => status == ApplicationStatus.cancelled;
  bool get isCompleted => status == ApplicationStatus.completed;

  /// Label singkat untuk pil status.
  String get statusLabel {
    switch (status) {
      case ApplicationStatus.underReview:
        return 'Under review';
      case ApplicationStatus.rejected:
        return 'Not approved';
      case ApplicationStatus.cancelled:
        return 'Cancelled';
      case ApplicationStatus.completed:
        return 'Completed';
      case ApplicationStatus.approved:
        switch (payment) {
          case PaymentStatus.awaitingConfirmation:
            return 'Awaiting confirmation';
          case PaymentStatus.proofRejected:
            return 'Proof rejected';
          case PaymentStatus.paid:
            return 'Ready for pickup';
          default:
            return 'Awaiting payment';
        }
    }
  }

  /// Nomor sertifikat adopsi, mis. "PM-CERT-2026-0014" (dari server bila ada).
  String get certificateNumber {
    if (_certNumber != null) return _certNumber!;
    final digits = reference.replaceAll(RegExp(r'[^0-9]'), '');
    return 'PM-CERT-${(completedAt ?? decidedAt ?? submittedAt).year}-$digits';
  }

  /// Kode adopsi untuk serah terima di klinik, mis. "PM-ADOPT-0014".
  String get pickupCode => _pickupCode ?? 'PM-ADOPT-${reference.replaceAll(RegExp(r'[^0-9]'), '')}';

  String _fmt(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// "14 Dec 2026" (tanggal keputusan; tanggal kirim bila belum diputuskan).
  String get decidedDate => _fmt(decidedAt ?? submittedAt);

  /// Tanggal serah terima selesai.
  String get completedDate => _fmt(completedAt ?? decidedAt ?? submittedAt);

  /// Riwayat pengajuan, terbaru di depan. Diisi dari GET /api/applications.
  static final List<AdoptionApplication> history = [];

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "25 Nov"
  String get shortDate => '${submittedAt.day} ${_months[submittedAt.month - 1]}';

  /// "25 Nov 2026"
  String get fullDate => '$shortDate ${submittedAt.year}';
}
