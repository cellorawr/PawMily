import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../profile/widgets/settings_widgets.dart';

const Color kPayBrown = Color(0xFF6D4C41);
const Color kPayGray = Color(0xFF7D7D7B);
const Color kPayBorder = Color(0xFFE9E4E1);
const Color kPayLine = Color(0xFFECECEC);

/// Kartu putih bergaya PawMily (radius 22, border tipis, bayangan lembut).
class PayCard extends StatelessWidget {
  const PayCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = kPayBorder,
    this.padding,
    this.radius = 22,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry? padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Padding(
      padding: EdgeInsets.only(left: d(19.5)),
      child: Container(
        width: d(372),
        padding: padding ?? EdgeInsets.all(d(16)),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(d(radius)),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
        ),
        child: child,
      ),
    );
  }
}

/// Satu baris label (kiri, abu) dan nilai (kanan, tebal). [copy] menampilkan
/// ikon salin yang menyalin [copyValue] (atau [value]) ke clipboard.
class PayRow extends StatelessWidget {
  const PayRow({
    super.key,
    required this.label,
    required this.value,
    this.copy = false,
    this.copyValue,
    this.big = false,
    this.last = false,
  });

  final String label;
  final String value;
  final bool copy;
  final String? copyValue;
  final bool big;
  final bool last;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: d(11)),
      child: Row(
        children: [
          SizedBox(
            width: d(110),
            child: Text(label, style: AppText.inter(context, 11.5, color: kPayGray, height: 1.25)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppText.inter(
                context,
                big ? 16 : 12,
                weight: FontWeight.w700,
                color: big ? kPayBrown : AppColors.ink,
                height: 1.25,
              ),
            ),
          ),
          if (copy) ...[
            SizedBox(width: d(8)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: copyValue ?? value));
                if (context.mounted) pawSnack(context, '$label copied');
              },
              child: Icon(Icons.copy_rounded, size: d(16), color: kPayBrown),
            ),
          ],
        ],
      ),
    );
    if (last) return row;
    return Container(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kPayLine, width: 1))),
      child: row,
    );
  }
}

/// Kerangka halaman: gradient, tombol back, judul, isi menggulir, dan tombol
/// bawah tetap (opsional).
class PayScaffold extends StatelessWidget {
  const PayScaffold({super.key, required this.title, required this.children, this.bottom, this.onBack});

  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: d(120),
                          child: Stack(
                            children: [
                              Positioned(left: d(24), top: d(57), child: PawBackButton(onTap: onBack)),
                              Positioned(
                                left: 0,
                                right: 0,
                                top: d(68),
                                child: Center(
                                  child: Text(
                                    title,
                                    style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...children,
                        SizedBox(height: d(bottom == null ? 40 : 120) + bottomInset),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (bottom != null)
              Positioned(
                left: d(21),
                right: d(21),
                bottom: d(33) + bottomInset,
                child: bottom!,
              ),
          ],
        ),
      ),
    );
  }
}

/// Tombol utama (cokelat) dan sekunder (outline) setinggi 49.
class PayButton extends StatelessWidget {
  const PayButton({super.key, required this.label, required this.onTap, this.outlined = false});

  final String label;
  final VoidCallback? onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    if (outlined) {
      return SizedBox(
        height: d(49),
        width: double.infinity,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary, width: 1.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(d(16))),
          ),
          onPressed: onTap,
          child: Text(label, style: AppText.inter(context, 15, weight: FontWeight.w600, color: AppColors.primary)),
        ),
      );
    }
    return SizedBox(
      height: d(49),
      width: double.infinity,
      child: Material(
        color: onTap == null ? const Color(0xFFCDBDB3) : AppColors.primary,
        borderRadius: BorderRadius.circular(d(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(d(16)),
          onTap: onTap,
          child: Center(
            child: Text(label, style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}
