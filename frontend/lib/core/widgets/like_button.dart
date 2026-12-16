import 'package:flutter/material.dart';

import '../data/favorites_store.dart';
import '../theme/app_colors.dart';
import '../utils/design_scale.dart';
import 'asset_icon.dart';

/// Tombol hati bulat putih. Merah penuh bila di-like, outline bila tidak.
class LikeButton extends StatelessWidget {
  const LikeButton({super.key, required this.petId, required this.size, this.bordered = false});

  final String petId;
  final double size;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favoritesStore,
      builder: (context, _) {
        final liked = favoritesStore.isLiked(petId);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => favoritesStore.toggle(petId),
          child: Container(
            width: context.dp(size),
            height: context.dp(size),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: bordered
                  ? Border.all(color: AppColors.circleBorder, width: 1)
                  : null,
            ),
            child: liked
                ? const AssetIcon('heart_full', width: 16, height: 14)
                : Icon(
                    Icons.favorite_border,
                    size: context.dp(20),
                    color: const Color(0xFF444444),
                  ),
          ),
        );
      },
    );
  }
}
