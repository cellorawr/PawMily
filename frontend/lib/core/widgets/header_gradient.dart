import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/design_scale.dart';

/// Latar gradient di atas halaman Home/Explore: peach (#EED1C0) memudar ke
/// putih, dengan tepi bawah melengkung seperti di Figma.
class HeaderGradient extends StatelessWidget {
  const HeaderGradient({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _ArcClipper(context.k),
      child: Container(
        height: context.dp(255),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.gradientTop, Colors.white],
          ),
        ),
      ),
    );
  }
}

class _ArcClipper extends CustomClipper<Path> {
  _ArcClipper(this.k);

  final double k;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 215 * k)
      ..quadraticBezierTo(size.width / 2, 295 * k, 0, 215 * k)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ArcClipper oldClipper) => oldClipper.k != k;
}
