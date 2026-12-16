import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/design_scale.dart';

/// Tombol back 40x40, radius 14, border tipis, chevron taupe.
class PawBackButton extends StatelessWidget {
  const PawBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.dp(14));
    return Material(
      color: AppColors.white,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: Container(
          width: context.dp(40),
          height: context.dp(40),
          decoration: BoxDecoration(
            borderRadius: r,
            border: Border.all(color: AppColors.backBorder, width: 1),
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: Size(context.dp(8), context.dp(14)),
            painter: _ChevronPainter(context.dp(2)),
          ),
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.strokeWidth);

  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width - strokeWidth / 2, strokeWidth / 2)
      ..lineTo(strokeWidth / 2, size.height / 2)
      ..lineTo(size.width - strokeWidth / 2, size.height - strokeWidth / 2);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter old) =>
      old.strokeWidth != strokeWidth;
}
