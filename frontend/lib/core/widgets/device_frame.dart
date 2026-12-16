import 'package:flutter/material.dart';

import '../utils/design_scale.dart';

/// Di HP (lebar < 600 dp) aplikasi tampil apa adanya.
/// Di layar lebar (Chrome/web/desktop) aplikasi dibatasi ke bingkai layar
/// Android 412 x 917 dp (= 824 x 1834 px @2x) di tengah, supaya tampilannya
/// sama dengan desain Figma dan tidak ikut membesar mengikuti lebar browser.
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 600) return child;

        const ratio = DesignScale.baseWidth / DesignScale.baseHeight;
        var h = c.maxHeight;
        var w = h * ratio;
        if (w > c.maxWidth) {
          w = c.maxWidth;
          h = w / ratio;
        }

        final mq = MediaQuery.of(context);
        return ColoredBox(
          color: const Color(0xFFF1ECE7),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 32,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  width: w,
                  height: h,
                  child: MediaQuery(
                    data: mq.copyWith(
                      size: Size(w, h),
                      padding: EdgeInsets.zero,
                      viewPadding: EdgeInsets.zero,
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
