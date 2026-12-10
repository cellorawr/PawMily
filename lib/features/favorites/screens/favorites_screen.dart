import 'package:flutter/material.dart';

import '../../../core/data/favorites_store.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/pet_cards.dart';

/// Tab Like: daftar hewan favorit. Ketuk kartu untuk membuka detail.
/// Catatan: layout halaman ini belum ada di Figma, mengikuti gaya Explore.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return ListenableBuilder(
      listenable: favoritesStore,
      builder: (context, _) {
        final pets = [
          for (final id in favoritesStore.ids.reversed)
            if (PetData.byId(id) != null) PetData.byId(id)!,
        ];
        return SingleChildScrollView(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: d(70)),
                  Padding(
                    padding: EdgeInsets.only(left: d(24)),
                    child: Text('Favorites', style: AppText.inter(context, 24, weight: FontWeight.w700)),
                  ),
                  SizedBox(height: d(110)),
                  if (pets.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: d(24), vertical: d(40)),
                      child: Center(
                        child: Text(
                          'No favorites yet.\nTap the heart on a pet to save it here.',
                          textAlign: TextAlign.center,
                          style: AppText.inter(context, 14, color: AppColors.muted, height: 1.4),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: d(21)),
                      child: Column(
                        children: [
                          for (var i = 0; i < pets.length; i++) ...[
                            if (i > 0) SizedBox(height: d(12)),
                            PetListCard(pet: pets[i]),
                          ],
                        ],
                      ),
                    ),
                  SizedBox(height: d(120)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
