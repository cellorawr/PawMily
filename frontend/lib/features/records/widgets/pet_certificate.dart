import 'package:flutter/material.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';

enum CertificateKind { vaccination, checkup, adoption }

/// Sertifikat PawMily: gambar template (assets/images/certificates) + teks
/// yang diisi sesuai hewan. Semua posisi memakai koordinat lokal 350 x 263
/// (ukuran template di desain), jadi ikut membesar/mengecil mengikuti lebar.
///
/// Mengganti template: timpa `vaccination_template.webp` dan `base_template.webp`
/// dengan sertifikat kosong dari desain (rasio 4:3). Posisi isian di bawah
/// mengikuti tata letak desain sekarang.
class PetCertificate extends StatelessWidget {
  const PetCertificate.document({super.key, required this.pet, required HealthDocument this.doc})
      : kind = CertificateKind.vaccination,
        adopter = null,
        reference = null,
        approvedAt = null;

  const PetCertificate.adoption({
    super.key,
    required this.pet,
    required String this.adopter,
    required String this.reference,
    required DateTime this.approvedAt,
  })  : kind = CertificateKind.adoption,
        doc = null;

  final CertificateKind kind;
  final Pet pet;
  final HealthDocument? doc;
  final String? adopter;
  final String? reference;
  final DateTime? approvedAt;

  static const double _w = 350;
  static const double _h = 263;
  static const Color _ink = Color(0xFF2B2420);
  static const Color _label = Color(0xFF8A7B72);
  static const Color _brown = Color(0xFF6D4C41);

  static const String _dir = 'assets/images/certificates/';

  CertificateKind get _kind {
    if (kind == CertificateKind.adoption) return kind;
    return doc!.kind == HealthDocKind.vaccination ? CertificateKind.vaccination : CertificateKind.checkup;
  }

  static String _slash(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)} / ${two(d.month)} / ${two(d.year % 100)}';
  }

  @override
  Widget build(BuildContext context) {
    final k = _kind;
    return AspectRatio(
      aspectRatio: _w / _h,
      child: LayoutBuilder(
        builder: (context, c) {
          final s = c.maxWidth / _w;

          Widget t(
            String text,
            double x,
            double cy,
            double size, {
            FontWeight weight = FontWeight.w500,
            Color color = _ink,
            double? maxW,
            bool italic = false,
          }) {
            return Positioned(
              left: x * s,
              top: (cy - size * 0.59) * s,
              child: SizedBox(
                width: (maxW ?? (_w - x - 14)) * s,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    text,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: size * s,
                      height: 1.0,
                      fontWeight: weight,
                      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
                      color: color,
                    ),
                  ),
                ),
              ),
            );
          }

          Widget hair(double x0, double x1, double y) => Positioned(
                left: x0 * s,
                top: y * s,
                width: (x1 - x0) * s,
                height: 0.55 * s,
                child: const ColoredBox(color: Color(0xFFCFC6C0)),
              );

          final children = <Widget>[
            Positioned.fill(
              child: Image.asset(
                k == CertificateKind.vaccination ? '${_dir}vaccination_template.webp' : '${_dir}base_template.webp',
                fit: BoxFit.fill,
                filterQuality: FilterQuality.high,
              ),
            ),
          ];

          if (k == CertificateKind.vaccination) {
            final d = doc!;
            children.addAll([
              t(pet.name, 62, 131.2, 7.4, weight: FontWeight.w600, maxW: 100),
              Positioned(
                left: (pet.isDog ? 62.9 - 3.5 : 86.9 - 3.5) * s,
                top: (144 - 3.5) * s,
                width: 7 * s,
                height: 7 * s,
                child: CustomPaint(painter: _CheckPainter()),
              ),
              t(pet.breed, 130, 143.8, 6.4, maxW: 32.5),
              t(pet.shelter, 73, 154.4, 6.8, maxW: 88),
              t(d.doseDates ?? '', 82, 166.4, 6.6, maxW: 80),
              t(d.vaccine ?? '', 88, 178.4, 6.6, maxW: 74),
              t(d.nextDue ?? '', 87.5, 189.8, 6.6, maxW: 54),
              t(d.vet, 87, 209.6, 8.6, italic: true, color: _brown, maxW: 62),
              t(d.issuer, 84, 221.4, 5.8, maxW: 66),
              t(d.issuedSlash, 262, 222.6, 6.6, weight: FontWeight.w700, maxW: 40),
            ]);
          } else {
            final adoption = k == CertificateKind.adoption;
            final title = adoption ? const ['Certificate', 'of Adoption'] : const ['Veterinary', 'Check-up'];
            final subtitle = adoption ? 'Welcome to the PawMily family' : 'Health examination report';
            final dateText = adoption ? _slash(approvedAt!) : doc!.issuedSlash;
            final speciesBreed = '${pet.species} • ${pet.breed}';
            final ageGender = '${pet.ageLabel} • ${pet.genderLabel}';
            final rows = adoption
                ? <List<String>>[
                    ['Adopter', adopter!],
                    ['Pet name', pet.name],
                    ['Species & breed', speciesBreed],
                    ['Age & gender', ageGender],
                    ['Shelter / rescuer', pet.shelter],
                    ['Certificate no.', reference!],
                  ]
                : <List<String>>[
                    ['Pet name', pet.name],
                    ['Species & breed', speciesBreed],
                    ['Age & gender', ageGender],
                    ['Examination date', doc!.issuedLabel],
                    ['Findings', doc!.findings ?? '-'],
                    ['Veterinarian', '${doc!.vet} • ${doc!.issuer}'],
                  ];

            children.addAll([
              t(title[0], 36, 51, 17, weight: FontWeight.w800, maxW: 128),
              t(title[1], 36, 70, 17, weight: FontWeight.w800, maxW: 128),
              Positioned(
                left: 36 * s,
                top: 77 * s,
                width: 128 * s,
                height: 8 * s,
                child: CustomPaint(painter: _SwooshPainter()),
              ),
              t(subtitle, 36, 92, 6.2, weight: FontWeight.w500, color: _label, maxW: 128),
            ]);
            for (var i = 0; i < rows.length; i++) {
              final top = 106.0 + 15.2 * i;
              children.addAll([
                t(rows[i][0], 36, top + 2.6, 5.2, color: _label, maxW: 127),
                t(rows[i][1], 36, top + 9.4, 7, weight: FontWeight.w600, maxW: 127),
                hair(36, 163, top + 13.2),
              ]);
            }
            children.add(t(dateText, 262, 222.6, 6.6, weight: FontWeight.w700, maxW: 40));
          }

          return Stack(children: children);
        },
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF6D4C41)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.17
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.54)
      ..lineTo(size.width * 0.42, size.height * 0.78)
      ..lineTo(size.width * 0.86, size.height * 0.2);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFF6D4C41)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.2
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(size.width * 0.45, size.height * 0.05, size.width, size.height * 0.4);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pratinjau sertifikat yang bisa diketuk untuk dibesarkan (pinch / geser).
class CertificatePreview extends StatelessWidget {
  const CertificatePreview({super.key, required this.certificate});

  final PetCertificate certificate;

  void _open(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black87,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: certificate,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 48,
              right: 16,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(context),
      child: ClipRRect(borderRadius: BorderRadius.circular(2), child: certificate),
    );
  }
}
