import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';

/// Tombol sekunder: putih, border abu tipis, teks taupe (mis. "Kembali").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.height = 50});

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.dp(14));
    return Container(
      height: context.dp(height),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 3)],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(color: const Color(0xFFD6D6D6), width: context.dp(1.5)),
            ),
            child: Text(
              label,
              style: AppText.inter(context, 16, weight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}
