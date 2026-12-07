import 'package:flutter/widgets.dart';

/// Frame desain Figma PawMily: 412 x 917 dp.
/// Itu setara layar Android 824 x 1834 px pada density 2.0 (@2x).
///
/// Semua ukuran di UI ditulis dalam satuan desain (angka dari Figma), lalu
/// dikalikan [k]. Di layar 824x1834 px (@2x) nilai k = 1.0 sehingga hasilnya
/// pixel-perfect; di layar lain ukuran ikut proporsional.
class DesignScale {
  DesignScale._();

  static const double baseWidth = 412;
  static const double baseHeight = 917;
}

extension DesignScaleX on BuildContext {
  /// Faktor skala terhadap lebar frame desain.
  double get k => MediaQuery.sizeOf(this).width / DesignScale.baseWidth;

  /// Konversi ukuran desain (dp Figma) ke dp layar.
  double dp(double value) => value * k;
}
