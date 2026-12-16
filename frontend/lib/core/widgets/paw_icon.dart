import 'package:flutter/material.dart';

/// Ikon telapak kaki (paw) putih pada tombol "Start Your Journey".
class PawIcon extends StatelessWidget {
  const PawIcon({super.key, required this.size, this.color = Colors.white});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _PawPainter(color));
  }
}

class _PawPainter extends CustomPainter {
  _PawPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Digambar pada kanvas 100 x 100 lalu diskalakan.
    canvas.scale(size.width / 100, size.height / 100);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Bantalan utama.
    final pad = Path()
      ..moveTo(50, 46)
      ..cubicTo(62, 46, 82, 62, 80, 76)
      ..cubicTo(78, 88, 64, 84, 50, 84)
      ..cubicTo(36, 84, 22, 88, 20, 76)
      ..cubicTo(18, 62, 38, 46, 50, 46)
      ..close();
    canvas.drawPath(pad, paint);

    // Empat jari.
    void toe(double cx, double cy, double rx, double ry, double deg) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(deg * 3.1415926535 / 180);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        paint,
      );
      canvas.restore();
    }

    toe(15, 46, 8, 11, -22);
    toe(37, 24, 9, 12.5, -8);
    toe(63, 24, 9, 12.5, 8);
    toe(85, 46, 8, 11, 22);
  }

  @override
  bool shouldRepaint(covariant _PawPainter oldDelegate) =>
      oldDelegate.color != color;
}
