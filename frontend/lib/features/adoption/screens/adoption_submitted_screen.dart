import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../shell/screens/main_shell.dart';

/// Layar konfirmasi setelah aplikasi adopsi dikirim.
/// Catatan: layout ini belum ada di Figma, dibuat mengikuti gaya halaman lain.
class AdoptionSubmittedScreen extends StatelessWidget {
  const AdoptionSubmittedScreen({
    super.key,
    required this.pet,
    required this.applicantName,
    required this.contactMethod,
  });

  final Pet pet;
  final String applicantName;
  final String contactMethod;

  void _home(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MainShell.routeName || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final first = applicantName.trim().split(RegExp(r'\s+')).first;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: d(150)),
                      Container(
                        width: d(96),
                        height: d(96),
                        decoration: const BoxDecoration(color: Color(0xFFE3EBD3), shape: BoxShape.circle),
                        child: Center(
                          child: Container(
                            width: d(64),
                            height: d(64),
                            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                            child: Icon(Icons.check_rounded, size: d(40), color: Colors.white),
                          ),
                        ),
                      ),
                      SizedBox(height: d(24)),
                      Text(
                        'Application sent!',
                        style: AppText.inter(context, 24, weight: FontWeight.w700),
                      ),
                      SizedBox(height: d(10)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: d(36)),
                        child: Text(
                          'Thank you, $first. ${pet.shelter} will review your application and '
                          'contact you via $contactMethod. The final adoption decision is made by the shelter.',
                          textAlign: TextAlign.center,
                          style: AppText.inter(context, 13, color: AppColors.muted, height: 1.45),
                        ),
                      ),
                      SizedBox(height: d(28)),
                      PetMiniCard(pet: pet),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: d(27),
                right: d(15),
                bottom: d(38) + bottomInset,
                height: d(49),
                child: Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(d(16)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(d(16)),
                    onTap: () => _home(context),
                    child: Center(
                      child: Text(
                        'Back to home',
                        style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
