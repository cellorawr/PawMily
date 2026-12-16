import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/paw_icon.dart';
import '../../../core/widgets/primary_button.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Welcome / Splash. Seluruh ilustrasi (judul, anjing, paw, doodle) adalah
/// artwork dari Figma (`welcome_art.webp`, rasio sama dengan frame 824x1834),
/// sedangkan tombol dibuat sebagai widget agar bisa ditekan.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context) {
    // Tombol di desain berjarak 34 dp dari bawah; naikkan sedikit bila ada
    // 3-button navigation bar agar tidak tertutup.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottom = math.max(context.dp(34), bottomInset + context.dp(8));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/welcome_art.webp',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
              ),
            ),
            Positioned(
              left: context.dp(40),
              right: context.dp(40),
              bottom: bottom + context.dp(89),
              child: PrimaryButton(
                label: 'Start Your Journey',
                height: 69,
                radius: 24,
                shadow: true,
                onPressed: () =>
                    Navigator.of(context).pushNamed(RegisterScreen.routeName),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PawIcon(size: context.dp(31)),
                    SizedBox(width: context.dp(15)),
                    Text(
                      'Start Your Journey',
                      style: AppText.inter(
                        context,
                        15,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: context.dp(40),
              right: context.dp(40),
              bottom: bottom,
              child: _SignInPill(
                onTap: () =>
                    Navigator.of(context).pushNamed(LoginScreen.routeName),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignInPill extends StatelessWidget {
  const _SignInPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.dp(24));
    return Container(
      height: context.dp(69),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: context.dp(10),
            offset: Offset(0, context.dp(3)),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Already have an account? ',
                    style: AppText.inter(context, 15, weight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: 'Sign In',
                    style: AppText.inter(
                      context,
                      15,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
