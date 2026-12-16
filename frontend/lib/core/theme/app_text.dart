import 'package:flutter/material.dart';

import '../utils/design_scale.dart';
import 'app_colors.dart';

/// Gaya teks PawMily. Ukuran memakai satuan desain (lihat [DesignScale]).
class AppText {
  AppText._();

  static const String fontFamily = 'Inter';

  static TextStyle inter(
    BuildContext context,
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
    String? family,
  }) {
    return TextStyle(
      fontFamily: family ?? fontFamily,
      fontSize: context.dp(size),
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing == null ? null : context.dp(letterSpacing),
      decoration: decoration,
      decorationColor: color,
    );
  }

  /// Judul halaman Login (28).
  static TextStyle h1(BuildContext c) =>
      inter(c, 28, weight: FontWeight.w700, letterSpacing: 0.25);

  /// Judul halaman Register (24).
  static TextStyle h2(BuildContext c) =>
      inter(c, 24, weight: FontWeight.w700, letterSpacing: 0.26);

  static TextStyle subtitle(BuildContext c, {double size = 14}) =>
      inter(c, size, color: AppColors.subtitle);

  static TextStyle label(BuildContext c) =>
      inter(c, 14, weight: FontWeight.w600);

  static TextStyle input(BuildContext c) =>
      inter(c, 14, color: AppColors.ink);

  static TextStyle hint(BuildContext c) =>
      inter(c, 14, color: AppColors.muted);

  static TextStyle button(BuildContext c) =>
      inter(c, 16, weight: FontWeight.w700, color: AppColors.white);

  static TextStyle error(BuildContext c) =>
      inter(c, 12, color: AppColors.error);
}
