import 'package:flutter/material.dart';

import '../api/api_config.dart';

/// Gambar dari asset lokal ATAU dari server.
/// Alamat berawalan "http" dimuat dari jaringan (foto hewan di database),
/// selain itu dimuat dari asset. Ikon dan ilustrasi tetap asset di Flutter.
class PawImage extends StatelessWidget {
  const PawImage(
    this.src, {
    super.key,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
    this.filterQuality = FilterQuality.medium,
  });

  final String src;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final FilterQuality filterQuality;

  static bool isNetwork(String s) => s.startsWith('http');

  @override
  Widget build(BuildContext context) {
    if (!isNetwork(src)) {
      return Image.asset(src, width: width, height: height, fit: fit, alignment: alignment, filterQuality: filterQuality);
    }
    return Image.network(
      ApiConfig.fixUrl(src),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      filterQuality: filterQuality,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : SizedBox(width: width, height: height, child: const ColoredBox(color: Color(0xFFF1E9E1))),
      errorBuilder: (context, _, __) => SizedBox(
        width: width,
        height: height,
        child: const ColoredBox(color: Color(0xFFF1E9E1), child: Icon(Icons.pets, color: Color(0xFFB9A89A))),
      ),
    );
  }
}
