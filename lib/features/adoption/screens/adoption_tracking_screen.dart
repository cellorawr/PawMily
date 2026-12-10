import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../shell/screens/main_shell.dart';
import '../data/adoption_application.dart';
import 'adoption_details_screen.dart';

/// Adoption tracking: timeline status aplikasi + status kontribusi biaya.
/// Ditampilkan setelah aplikasi dikirim (status awal: Under review).
class AdoptionTrackingScreen extends StatelessWidget {
  const AdoptionTrackingScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  /// Indeks langkah yang sedang berjalan: 0 Submitted, 1 Under review,
  /// 2 Interview, 3 Decision. TODO(API): ambil dari status aplikasi.
  static const int _current = 1;

  static const Color _done = Color(0xFF6D4C41);
  static const Color _active = Color(0xFF866A5A);
  static const Color _todo = Color(0xFFD9D9D9);

  void _home(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MainShell.routeName || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final steps = <List<String>>[
      ['Submitted', 'Application sent • ${application.shortDate}'],
      ['Under review', 'Shelter or rescuer is reviewing your form'],
      ['Interview', 'If needed, via WhatsApp or phone call'],
      ['Decision', 'Approved or rejected'],
    ];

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
              Positioned.fill(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: d(790) + bottomInset,
                    child: Stack(
                      children: [
                        const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                        Positioned(left: d(24), top: d(57), child: PawBackButton(onTap: () => _home(context))),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: d(68),
                          child: Center(
                            child: Text(
                              'Adoption tracking',
                              style: AppText.inter(context, 18, weight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ),
                        Positioned(left: d(19.5), top: d(128), child: _summaryCard(context)),
                        // Garis timeline (mengikuti desain: di tepi kiri node).
                        Positioned(
                          left: d(27),
                          top: d(272),
                          width: 1,
                          height: d(177),
                          child: const ColoredBox(color: Color(0xFFBFBFBF)),
                        ),
                        for (var i = 0; i < steps.length; i++) ..._stepItem(context, i, steps[i]),
                        Positioned(left: d(19.5), top: d(511.5), child: _contributionCard(context)),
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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AdoptionDetailsScreen(pet: pet, application: application),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'View application details',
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

  Widget _summaryCard(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(372),
      height: d(80),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(18)),
        border: Border.all(color: const Color(0xFFE9E4E1), width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(11),
            top: d(8),
            width: d(50),
            height: d(50),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(d(14)),
              child: Container(
                color: pet.heroColor,
                child: Image.asset(pet.cardPhoto ?? pet.photo, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            left: d(72),
            top: d(8),
            child: Text(
              pet.name,
              style: AppText.inter(context, 13, weight: FontWeight.w700, height: 1.3),
            ),
          ),
          Positioned(
            left: d(72),
            top: d(31),
            child: Text(
              '${application.reference} • ${application.fullDate}',
              style: AppText.inter(context, 11.5, color: AppColors.muted, height: 1.3),
            ),
          ),
          Positioned(
            left: d(70.5),
            top: d(53.5),
            child: Container(
              width: d(82),
              height: d(15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EADD),
                borderRadius: BorderRadius.circular(d(7.5)),
              ),
              child: Text(
                'Under Review',
                style: AppText.inter(context, 9, color: const Color(0xFF595C47), height: 1.1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _stepItem(BuildContext context, int i, List<String> step) {
    double d(double v) => context.dp(v);
    final done = i < _current;
    final active = i == _current;
    final color = done ? _done : (active ? _active : _todo);
    return [
      Positioned(
        left: d(24),
        top: d(242 + 69.0 * i),
        width: d(30),
        height: d(30),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: done
              ? const AssetIcon('check', width: 13, height: 10, color: Colors.white)
              : (active
                  ? Container(
                      width: d(8),
                      height: d(8),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    )
                  : null),
        ),
      ),
      Positioned(
        left: d(71),
        top: d(237 + 69.0 * i),
        child: Text(
          step[0],
          style: AppText.inter(context, 13.7, weight: FontWeight.w600, height: 1.25),
        ),
      ),
      Positioned(
        left: d(71),
        top: d(261.5 + 69.0 * i),
        child: Text(
          step[1],
          style: AppText.inter(context, 12, color: AppColors.muted, height: 1.3),
        ),
      ),
    ];
  }

  Widget _contributionCard(BuildContext context) {
    double d(double v) => context.dp(v);
    const olive = Color(0xFF52524A);
    final bold = AppText.inter(context, 11, weight: FontWeight.w700, color: olive, height: 1.3);
    final body = AppText.inter(context, 11, color: olive, height: 1.3);
    return Container(
      width: d(372),
      height: d(191.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: const Color(0xFFECECEC), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(19.5),
            top: d(22),
            child: Text(
              'Contribution status (separate)',
              style: AppText.inter(context, 15.8, weight: FontWeight.w700, height: 1.25),
            ),
          ),
          Positioned(
            left: d(19.5),
            top: d(47.5),
            child: Container(
              width: d(98),
              height: d(30),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(d(15)),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
              child: Text(
                'Not due yet',
                style: AppText.inter(context, 13, weight: FontWeight.w500, color: Colors.white, height: 1.2),
              ),
            ),
          ),
          Positioned(
            left: d(19.5),
            right: d(20),
            top: d(87.5),
            height: 1,
            child: const ColoredBox(color: Color(0xFFE0E0E0)),
          ),
          Positioned(left: d(19.5), top: d(101), child: Text('If approved:', style: bold)),
          Positioned(
            left: d(19.5),
            top: d(118),
            child: Text('Proceed with offline care contribution, handover, and completion.', style: body),
          ),
          Positioned(left: d(19.5), top: d(140), child: Text('If rejected:', style: bold)),
          Positioned(
            left: d(19.5),
            top: d(157),
            child: Text('The process ends here and no payment is required.', style: body),
          ),
        ],
      ),
    );
  }
}
