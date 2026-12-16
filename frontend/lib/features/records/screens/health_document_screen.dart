import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../widgets/pet_certificate.dart';

/// Health Document: detail satu dokumen kesehatan + pratinjau sertifikat
/// yang terisi sesuai hewan. TODO(API): dokumen asli dari Laravel Storage
/// dengan akses terkontrol (signed URL).
class HealthDocumentScreen extends StatelessWidget {
  const HealthDocumentScreen({super.key, required this.pet, required this.doc});

  final Pet pet;
  final HealthDocument doc;

  static void open(BuildContext context, Pet pet, HealthDocument doc) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => HealthDocumentScreen(pet: pet, doc: doc)),
    );
  }

  static const Color _gray = Color(0xFF8C8C8A);
  static const Color _border = Color(0xFFE6E6E6);
  static const Color _line = Color(0xFFE3E3E3);

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final rows = <List<String>>[
      ['Document name', doc.name],
      ['Type', doc.type],
      ['Issue date', doc.issuedLabel],
      ['Issuer', doc.issuer],
    ];

    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      final cy = 20 + 35.0 * i;
      children.add(Positioned(
        left: d(i == 0 ? 14 : 11),
        top: d(cy - 10.8 * 0.62),
        child: Text(rows[i][0], style: AppText.inter(context, 10.8, height: 1.2)),
      ));
      children.add(Positioned(
        right: d(17),
        top: d(cy - 10.8 * 0.62),
        child: Text(rows[i][1], style: AppText.inter(context, 10.8, weight: FontWeight.w700, height: 1.2)),
      ));
    }
    for (var i = 0; i < 4; i++) {
      children.add(Positioned(
        left: d(12),
        right: d(17),
        top: d(35.0 + 35.0 * i),
        height: 1,
        child: const ColoredBox(color: _line),
      ));
    }
    children.add(Positioned(
      left: d(11),
      top: d(160 - 10.8 * 0.62),
      child: Text('Status', style: AppText.inter(context, 10.8, height: 1.2)),
    ));
    children.add(Positioned(
      right: d(21),
      top: d(148),
      child: Container(
        height: d(20),
        padding: EdgeInsets.symmetric(horizontal: d(10)),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: const Color(0xFFE8EADD), borderRadius: BorderRadius.circular(d(10))),
        child: Text(
          doc.status,
          style: AppText.inter(context, 10.4, weight: FontWeight.w600, color: const Color(0xFF595C47), height: 1.1),
        ),
      ),
    ));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: SizedBox(
            height: d(790) + bottomInset,
            child: Stack(
              children: [
                const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                Positioned(left: d(24), top: d(57), child: const PawBackButton()),
                Positioned(
                  left: 0,
                  right: 0,
                  top: d(68),
                  child: Center(
                    child: Text(
                      'Health Document',
                      style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                    ),
                  ),
                ),
                Positioned(
                  left: d(20),
                  top: d(125),
                  width: d(372),
                  height: d(175),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(d(20)),
                      border: Border.all(color: _border, width: 1),
                      boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
                    ),
                    child: Stack(children: children),
                  ),
                ),
                Positioned(
                  left: d(20),
                  top: d(333),
                  width: d(372),
                  height: d(328),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(d(20)),
                      border: Border.all(color: _border, width: 1),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: d(22 - 14.3 * 0.62),
                          child: Center(
                            child: Text(
                              'Certificate preview',
                              style: AppText.inter(context, 14.3, weight: FontWeight.w700, height: 1.2),
                            ),
                          ),
                        ),
                        Positioned(
                          left: d(10),
                          top: d(46),
                          width: d(350),
                          child: CertificatePreview(
                            certificate: PetCertificate.document(pet: pet, doc: doc),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: d(24),
                  right: d(24),
                  top: d(677),
                  child: Text(
                    'Tap the certificate to enlarge it. "Document reviewed" only means the document was '
                    'checked by PawMily. It does not guarantee a complete vaccine series or a disease-free '
                    'pet, and a vaccination certificate is not proof of ownership.',
                    style: AppText.inter(context, 10.5, color: _gray, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
