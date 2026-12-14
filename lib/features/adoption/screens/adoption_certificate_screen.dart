import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../records/screens/adoption_cost_screen.dart';
import '../../records/widgets/pet_certificate.dart';
import '../data/adoption_application.dart';

/// Adoption Certificate: tampil setelah aplikasi Approved.
/// Catatan blueprint: status "Adopted" baru dipakai setelah serah terima
/// selesai, jadi halaman ini menjelaskan langkah berikutnya.
class AdoptionCertificateScreen extends StatelessWidget {
  const AdoptionCertificateScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  static void open(BuildContext context, Pet pet, AdoptionApplication application) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdoptionCertificateScreen(pet: pet, application: application),
      ),
    );
  }

  static const Color _gray = Color(0xFF8C8C8A);
  static const Color _border = Color(0xFFE6E6E6);

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final approvedAt = application.decidedAt ?? DateTime.now();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                child: SizedBox(
                  height: d(830) + bottomInset,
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
                            'Adoption Certificate',
                            style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                          ),
                        ),
                      ),
                      Positioned(left: d(19.5), top: d(120), child: PetMiniCard(pet: pet)),
                      Positioned(
                        left: d(20),
                        top: d(206),
                        width: d(372),
                        height: d(328),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(d(20)),
                            border: Border.all(color: _border, width: 1),
                            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: d(22 - 14.3 * 0.62),
                                child: Center(
                                  child: Text(
                                    'Certificate of Adoption',
                                    style: AppText.inter(context, 14.3, weight: FontWeight.w700, height: 1.2),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: d(10),
                                top: d(46),
                                width: d(350),
                                child: CertificatePreview(
                                  certificate: PetCertificate.adoption(
                                    pet: pet,
                                    adopter: application.applicantName,
                                    reference: application.certificateNumber,
                                    approvedAt: approvedAt,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: d(20),
                        top: d(552),
                        width: d(372),
                        child: Container(
                          padding: EdgeInsets.fromLTRB(d(16), d(14), d(16), d(14)),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F1EC),
                            borderRadius: BorderRadius.circular(d(18)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Congratulations, ${application.applicantName.split(' ').first}!',
                                style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.3),
                              ),
                              SizedBox(height: d(6)),
                              Text(
                                'Your application ${application.reference} was approved on ${application.decidedDate}. '
                                'Next, pay the care contribution offline directly to ${pet.shelter}. '
                                '${pet.name} is marked as adopted only after the handover is complete.',
                                style: AppText.inter(context, 11, color: const Color(0xFF6B635E), height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: d(24),
                        right: d(24),
                        top: d(706),
                        child: Text(
                          'Tap the certificate to enlarge it. Certificate no. ${application.certificateNumber}. '
                          'This certificate is a keepsake of your approval, not a proof of ownership.',
                          style: AppText.inter(context, 10.5, color: _gray, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: d(21),
              right: d(21),
              bottom: d(33) + bottomInset,
              height: d(49),
              child: Material(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(d(16)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(d(16)),
                  onTap: () => AdoptionCostScreen.open(context, pet, application: application),
                  child: Center(
                    child: Text(
                      'View cost contribution',
                      style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
