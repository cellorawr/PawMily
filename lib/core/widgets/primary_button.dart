import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';

/// Tombol utama PawMily (taupe, tinggi 55, radius 14).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 55,
    this.radius = 14,
    this.child,
    this.shadow = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double radius;
  final bool shadow;

  /// Isi kustom (mis. ikon + teks). Jika null, [label] dipakai.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.dp(radius));
    return Container(
      height: context.dp(height),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: context.dp(10),
                  offset: Offset(0, context.dp(3)),
                ),
              ]
            : null,
      ),
      child: Material(
        color: AppColors.primary,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Center(
            child: child ?? Text(label, style: AppText.button(context)),
          ),
        ),
      ),
    );
  }
}
