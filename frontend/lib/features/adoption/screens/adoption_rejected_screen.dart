import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../shell/screens/main_shell.dart';
import '../data/adoption_application.dart';
import 'adoption_details_screen.dart';

/// Application Decision: tampil bila aplikasi tidak disetujui.
/// Alur berhenti di sini: tanpa pembayaran dan tanpa serah terima.
class AdoptionRejectedScreen extends StatelessWidget {
  const AdoptionRejectedScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  static void open(BuildContext context, Pet pet, AdoptionApplication application) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdoptionRejectedScreen(pet: pet, application: application),
      ),
    );
  }

  static const Color _red = Color(0xFFB5524A);
  static const Color _border = Color(0xFFE6E6E6);

  void _findOthers(BuildContext context) {
    MainShell.tab.value = 0;
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MainShell.routeName || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                child: SizedBox(
                  height: d(780) + bottomInset,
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
                            'Application Decision',
                            style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                          ),
                        ),
                      ),
                      Positioned(left: d(19.5), top: d(120), child: PetMiniCard(pet: pet)),
                      Positioned(
                        left: d(20),
                        top: d(206),
                        width: d(372),
                        child: Container(
                          padding: EdgeInsets.fromLTRB(d(20), d(24), d(20), d(22)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(d(20)),
                            border: Border.all(color: _border, width: 1),
                            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: d(56),
                                height: d(56),
                                decoration: const BoxDecoration(color: Color(0xFFF6E4E1), shape: BoxShape.circle),
                                child: Icon(Icons.close_rounded, color: _red, size: d(30)),
                              ),
                              SizedBox(height: d(14)),
                              Text(
                                'Application not approved',
                                style: AppText.inter(context, 16, weight: FontWeight.w700, height: 1.25),
                              ),
                              SizedBox(height: d(4)),
                              Text(
                                '${application.reference} • Decided ${application.decidedDate}',
                                style: AppText.inter(context, 11.5, color: AppColors.muted),
                              ),
                              SizedBox(height: d(14)),
                              Text(
                                '${pet.shelter} has decided not to continue your application for ${pet.name} this time. '
                                'This process ends here. No payment or handover is needed.',
                                textAlign: TextAlign.center,
                                style: AppText.inter(context, 12, color: const Color(0xFF6B635E), height: 1.45),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: d(20),
                        top: d(446),
                        width: d(372),
                        child: Container(
                          padding: EdgeInsets.fromLTRB(d(18), d(14), d(18), d(14)),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F1EC),
                            borderRadius: BorderRadius.circular(d(18)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Note from the shelter',
                                style: AppText.inter(context, 12.5, weight: FontWeight.w700, height: 1.3),
                              ),
                              SizedBox(height: d(6)),
                              // TODO(API): catatan keputusan dari shelter.
                              Text(
                                'Thank you for your interest. We found another applicant whose home setup is a closer '
                                'match for ${pet.name} right now. We hope you find your perfect companion soon!',
                                style: AppText.inter(context, 11, color: const Color(0xFF6B635E), height: 1.4),
                              ),
                            ],
                          ),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: d(49),
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary, width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(d(16))),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AdoptionDetailsScreen(pet: pet, application: application),
                        ),
                      ),
                      child: Text(
                        'View application details',
                        style: AppText.inter(context, 15, weight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                  ),
                  SizedBox(height: d(10)),
                  SizedBox(
                    height: d(49),
                    width: double.infinity,
                    child: Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(d(16)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(d(16)),
                        onTap: () => _findOthers(context),
                        child: Center(
                          child: Text(
                            'Find other pets',
                            style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
