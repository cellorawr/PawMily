import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/design_scale.dart';

/// Ikon pin lokasi (outline + titik tengah + garis dasar) seperti di desain.
class PinGlyph extends StatelessWidget {
  const PinGlyph({super.key, required this.width, required this.height, this.color = const Color(0xFF866A5A)});

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(context.dp(width), context.dp(height)),
      painter: _PinPainter(color),
    );
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sw = w * 0.17;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final r = (w - sw) / 2;
    final c = Offset(w / 2, sw / 2 + r);
    final tip = Offset(w / 2, h * 0.80);
    const theta = 0.62; // ~35 derajat
    final pl = Offset(c.dx - r * math.cos(theta), c.dy + r * math.sin(theta));
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(pl.dx, pl.dy)
      ..arcTo(Rect.fromCircle(center: c, radius: r), math.pi - theta,
          math.pi + 2 * theta, false)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(c, r * 0.38, Paint()..color = color);
    // garis dasar
    canvas.drawLine(Offset(w * 0.22, h - sw / 2), Offset(w * 0.78, h - sw / 2), paint);
  }

  @override
  bool shouldRepaint(covariant _PinPainter old) => old.color != color;
}
