import 'package:flutter/material.dart';

import '../utils/design_scale.dart';

/// Ikon profil (kepala bulat + badan membulat), dipakai di avatar Home dan
/// tab Profile. Digambar pada kanvas 27 x 26 lalu diskalakan.
class ProfileGlyph extends StatelessWidget {
  const ProfileGlyph({super.key, required this.width, required this.color, this.stroke = 2.2});

  final double width;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final w = context.dp(width);
    return CustomPaint(
      size: Size(w, w * 26 / 27),
      painter: _ProfilePainter(color, stroke),
    );
  }
}

class _ProfilePainter extends CustomPainter {
  _ProfilePainter(this.color, this.stroke);

  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 27, size.height / 26);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(13.5, 6.4), 5.2, p);
    canvas.drawRRect(
      RRect.fromLTRBR(1.2, 15.4, 25.8, 24.8, const Radius.circular(5.5)),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _ProfilePainter old) =>
      old.color != color || old.stroke != stroke;
}

/// Ikon filter (dua slider) pada tombol di samping search bar.
class FilterGlyph extends StatelessWidget {
  const FilterGlyph({super.key, this.width = 20, this.color = Colors.black});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final w = context.dp(width);
    return CustomPaint(size: Size(w, w * 16 / 20), painter: _FilterPainter(color));
  }
}

class _FilterPainter extends CustomPainter {
  _FilterPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 20, size.height / 16);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = Colors.white;
    canvas.drawLine(const Offset(1, 3.5), const Offset(19, 3.5), line);
    canvas.drawLine(const Offset(1, 12.5), const Offset(19, 12.5), line);
    canvas.drawCircle(const Offset(13.5, 3.5), 2.6, fill);
    canvas.drawCircle(const Offset(13.5, 3.5), 2.6, line);
    canvas.drawCircle(const Offset(6.5, 12.5), 2.6, fill);
    canvas.drawCircle(const Offset(6.5, 12.5), 2.6, line);
  }

  @override
  bool shouldRepaint(covariant _FilterPainter old) => old.color != color;
}
