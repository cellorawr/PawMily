import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/primary_button.dart';
import 'match_quiz_screen.dart';

/// Splash quiz "Let's start Find My Match".
class MatchIntroScreen extends StatelessWidget {
  const MatchIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.softBeige,
        body: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Pola paw: gambar 462x962 (setengah dari 924x1924) disusun
            // bertumpuk ke bawah, rata tengah, persis seperti di Figma.
            for (final y in const [-1345.0, -383.0, 579.0, 1541.0])
              Positioned(
                left: context.dp(-25),
                top: context.dp(y),
                width: context.dp(462),
                height: context.dp(962),
                child: Image.asset(
                  'assets/images/quiz/paw_pattern.png',
                  fit: BoxFit.fill,
                ),
              ),
            // Kartu putih.
            Positioned(
              left: context.dp(66),
              top: context.dp(330),
              width: context.dp(282),
              height: context.dp(250),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(context.dp(16)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(height: context.dp(47)),
                    Text(
                      'Let’s start\nFind My Match',
                      textAlign: TextAlign.center,
                      style: AppText.inter(
                        context,
                        31,
                        weight: FontWeight.w800,
                        height: 38 / 31,
                      ),
                    ),
                    SizedBox(height: context.dp(18.5)),
                    Text(
                      'Answer a few quick questions about your\n'
                      'home and daily routine to\n'
                      'discover pets that fit your lifestyle.',
                      textAlign: TextAlign.center,
                      style: AppText.inter(context, 13, height: 16.5 / 13),
                    ),
                  ],
                ),
              ),
            ),
            // Anjing mengintip di atas kartu (sprite 100x100 diperbesar 1.76x).
            Positioned(
              left: context.dp(119),
              top: context.dp(208.4),
              width: context.dp(176),
              height: context.dp(176),
              child: Image.asset(
                'assets/images/quiz/dog_peek.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            // Kucing mengintip dari kiri.
            Positioned(
              left: context.dp(-3),
              top: context.dp(397.5),
              width: context.dp(100),
              height: context.dp(100),
              child: Image.asset(
                'assets/images/quiz/cat_peek.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            Positioned(
              left: context.dp(25),
              top: context.dp(62),
              child: const PawBackButton(),
            ),
            Positioned(
              left: context.dp(17),
              right: context.dp(17),
              bottom: context.dp(109) > bottomInset + context.dp(24)
                  ? context.dp(109)
                  : bottomInset + context.dp(24),
              child: PrimaryButton(
                label: 'Start now',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const MatchQuizScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
