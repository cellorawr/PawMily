import 'pet.dart';

/// Jenis dokumen kesehatan.
enum HealthDocKind { vaccination, checkup }

/// Satu dokumen kesehatan hewan (sertifikat vaksin, laporan pemeriksaan, ...).
class HealthDocument {
  const HealthDocument({
    required this.id,
    required this.kind,
    required this.name,
    required this.type,
    required this.issuedAt,
    required this.issuer,
    required this.vet,
    this.vaccine,
    this.doseDates,
    this.nextDue,
    this.findings,
    this.status = 'Document reviewed',
  });

  final String id;
  final HealthDocKind kind;

  /// Nama dokumen, mis. "Vaccination certificate".
  final String name;

  /// Jenis, mis. "DHPPi vaccination".
  final String type;
  final DateTime issuedAt;

  /// Klinik / lembaga penerbit.
  final String issuer;
  final String vet;
  final String? vaccine;

  /// Tanggal dosis, mis. "12 Sep & 10 Oct 2026".
  final String? doseDates;
  final String? nextDue;
  final String? findings;
  final String status;

  static const List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  /// "10 October 2026"
  String get issuedLabel => '${issuedAt.day} ${_months[issuedAt.month - 1]} ${issuedAt.year}';

  /// "10 / 10 / 26"
  String get issuedSlash {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(issuedAt.day)} / ${two(issuedAt.month)} / ${two(issuedAt.year % 100)}';
  }
}

/// Satu baris rincian biaya perawatan.
class CostItem {
  const CostItem({required this.name, required this.dateLabel, required this.amount, this.proofDocId});

  final String name;
  final String dateLabel;
  final int amount;

  /// Id dokumen bukti (lihat [HealthDocument.id]); null bila tidak ada bukti.
  final String? proofDocId;
}

/// Rincian kontribusi biaya perawatan satu hewan.
class PetCostBreakdown {
  const PetCostBreakdown({required this.items, required this.updatedOn, this.donation = 0});

  final List<CostItem> items;

  /// Donasi khusus untuk hewan ini yang sudah diterima (mengurangi total).
  final int donation;
  final String updatedOn;

  int get subtotal => items.fold(0, (sum, i) => sum + i.amount);
  int get total => (subtotal - donation).clamp(0, subtotal);
}

/// Rekening tujuan transfer manual (milik pihak penerima yang ditentukan
/// shelter/rescuer). TODO(API): dari endpoint pembayaran.
class PaymentAccount {
  const PaymentAccount({required this.bank, required this.number, required this.holder});

  final String bank;
  final String number;
  final String holder;
}

/// Klinik/vet mitra tempat pengambilan hewan (ditentukan shelter/rescuer).
class PickupClinic {
  const PickupClinic({required this.name, required this.address, required this.phone, required this.hours});

  final String name;
  final String address;
  final String phone;
  final String hours;
}

/// Data contoh dokumen dan biaya. TODO(API): GET /api/pets/{id}/costs dan
/// dokumen kesehatan dari backend (Laravel Storage).
class PetRecords {
  PetRecords._();

  static String rupiah(int value) {
    final digits = value.toString();
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) b.write('.');
      b.write(digits[i]);
    }
    return 'Rp $b';
  }

  static PaymentAccount accountFor(Pet pet) =>
      PaymentAccount(bank: 'Bank BCA', number: '8830 1245 67', holder: pet.shelter);

  static PickupClinic clinicFor(Pet pet) => const PickupClinic(
        name: 'Klinik Hewan Surabaya',
        address: 'Jl. Raya Darmo No. 45, Surabaya',
        phone: '+62 31 5550 142',
        hours: 'Mon–Sat, 09:00–17:00',
      );

  static String vaccineName(Pet pet) => pet.isDog ? 'DHPPi' : 'F3 (FVRCP)';

  static List<HealthDocument> documentsFor(Pet pet) {
    return [
      HealthDocument(
        id: 'vaccination',
        kind: HealthDocKind.vaccination,
        name: 'Vaccination certificate',
        type: '${vaccineName(pet)} vaccination',
        issuedAt: DateTime(2026, 10, 10),
        issuer: 'Klinik Hewan Surabaya',
        vet: 'Dr. Anita',
        vaccine: '${vaccineName(pet)} • 2 doses',
        doseDates: '12 Sep & 10 Oct 2026',
        nextDue: 'Dec 2026',
      ),
      HealthDocument(
        id: 'checkup',
        kind: HealthDocKind.checkup,
        name: 'Vet check-up report',
        type: 'Health examination',
        issuedAt: DateTime(2026, 10, 10),
        issuer: 'Klinik Hewan Surabaya',
        vet: 'Dr. Anita',
        findings: 'Healthy and active. No fever or parasites found.',
      ),
    ];
  }

  static HealthDocument? docById(Pet pet, String id) {
    for (final d in documentsFor(pet)) {
      if (d.id == id) return d;
    }
    return null;
  }

  static PetCostBreakdown costFor(Pet pet) {
    final total = pet.careCostValue;
    int part(double ratio) => ((total * ratio) / 5000).round() * 5000;
    final vaccine = part(0.52);
    final checkup = part(0.17);
    final deworm = part(0.05);
    final food = total - vaccine - checkup - deworm;
    return PetCostBreakdown(
      updatedOn: '10 Oct 2026',
      items: [
        CostItem(
          name: '${vaccineName(pet)} vaccination (2 doses)',
          dateLabel: '12 Sep & 10 Oct 2026',
          amount: vaccine,
          proofDocId: 'vaccination',
        ),
        CostItem(name: 'Vet check-up', dateLabel: '10 Oct 2026', amount: checkup, proofDocId: 'checkup'),
        CostItem(name: 'Deworming', dateLabel: '12 Sept 2026', amount: deworm),
        CostItem(name: 'Shelter food', dateLabel: 'Sept–Nov 2026', amount: food),
      ],
    );
  }
}
