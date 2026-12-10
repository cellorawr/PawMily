import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../data/adoption_application.dart';
import '../widgets/review_section.dart';

/// Rincian aplikasi yang sudah dikirim (hanya baca).
/// Catatan: layout ini belum ada di Figma, dibuat mengikuti gaya halaman lain.
class AdoptionDetailsScreen extends StatelessWidget {
  const AdoptionDetailsScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final groups = application.groups;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: d(120),
                    child: Stack(
                      children: [
                        Positioned(left: d(24), top: d(57), child: const PawBackButton()),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: d(68),
                          child: Center(
                            child: Text(
                              'Application details',
                              style: AppText.inter(context, 18, weight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(padding: EdgeInsets.only(left: d(19.5)), child: PetMiniCard(pet: pet)),
                  SizedBox(height: d(16)),
                  Padding(
                    padding: EdgeInsets.only(left: d(24)),
                    child: Text(
                      '${application.reference} • Submitted ${application.fullDate}',
                      style: AppText.inter(context, 12, color: AppColors.muted, height: 1.3),
                    ),
                  ),
                  SizedBox(height: d(12)),
                  Padding(
                    padding: EdgeInsets.only(left: d(20)),
                    child: Container(
                      width: d(372),
                      padding: EdgeInsets.fromLTRB(d(18), d(6), d(18), d(6)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(d(22)),
                        border: Border.all(color: const Color(0xFFECECEC), width: 1),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < groups.length; i++)
                            ReviewSection(
                              title: groups[i].title,
                              rows: groups[i].rows,
                              last: i == groups.length - 1,
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: d(16)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: d(24)),
                    child: Text(
                      'The final adoption decision is made by the shelter or rescuer.',
                      style: AppText.inter(context, 11, color: AppColors.muted, height: 1.4),
                    ),
                  ),
                  SizedBox(height: d(40) + bottomInset),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
