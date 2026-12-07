import 'package:flutter/material.dart';

import '../utils/design_scale.dart';

/// Ikon PNG dari assets/icons (hasil render SVG desain), bisa diberi warna.
class AssetIcon extends StatelessWidget {
  const AssetIcon(this.name, {super.key, required this.width, required this.height, this.color});

  final String name;
  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/$name.png',
      width: context.dp(width),
      height: context.dp(height),
      color: color,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}
