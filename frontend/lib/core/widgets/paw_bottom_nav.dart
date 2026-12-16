import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';
import 'asset_icon.dart';
import 'glyphs.dart';

/// Bottom navigation: Home, Article, Like, Profile (tinggi 70, sudut atas 20).
class PawBottomNav extends StatelessWidget {
  const PawBottomNav({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double height = 70;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    const labels = ['Home', 'Article', 'Like', 'Profile'];

    Widget icon(int i, Color c) {
      switch (i) {
        case 0:
          return AssetIcon('paw_full', width: 25, height: 25, color: c);
        case 1:
          return AssetIcon('article', width: 31, height: 27, color: c);
        case 2:
          return AssetIcon('heart', width: 31, height: 28, color: c);
        default:
          return ProfileGlyph(width: 27, color: c);
      }
    }

    return Container(
      height: context.dp(height) + bottomInset,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(context.dp(20))),
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, -1)),
        ],
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Column(
                  children: [
                    SizedBox(height: context.dp(12)),
                    SizedBox(
                      height: context.dp(28),
                      child: Center(
                        child: icon(i, i == currentIndex ? AppColors.primary : AppColors.iconGray),
                      ),
                    ),
                    SizedBox(height: context.dp(6.9)),
                    Text(
                      labels[i],
                      style: AppText.inter(
                        context,
                        12,
                        weight: FontWeight.w500,
                        color: i == currentIndex ? AppColors.primary : AppColors.softGray,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
