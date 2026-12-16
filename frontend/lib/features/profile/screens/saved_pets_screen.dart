import 'package:flutter/material.dart';

import '../../../core/data/favorites_store.dart';
import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/pet_cards.dart';
import '../widgets/settings_widgets.dart';

/// Daftar hewan yang di-like (sama dengan tab Like), dengan opsi hapus semua.
class SavedPetsScreen extends StatelessWidget {
  const SavedPetsScreen({super.key});

  Future<void> _clear(BuildContext context) async {
    final ok = await pawConfirm(
      context,
      title: 'Remove all saved pets?',
      message: 'This clears your saved list. You can always save pets again later.',
      confirmLabel: 'Remove all',
      danger: true,
    );
    if (ok) favoritesStore.clear();
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return ListenableBuilder(
      listenable: favoritesStore,
      builder: (context, _) {
        final pets = <Pet>[
          for (final id in favoritesStore.ids.reversed)
            if (PetData.byId(id) != null) PetData.byId(id)!,
        ];
        return SettingsPage(
          title: 'Saved Pets',
          action: pets.isEmpty
              ? null
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _clear(context),
                  child: Padding(
                    padding: EdgeInsets.all(d(6)),
                    child: Text(
                      'Clear all',
                      style: AppText.inter(context, 12.5, weight: FontWeight.w600, color: AppColors.primary),
                    ),
                  ),
                ),
          children: [
            if (pets.isEmpty)
              const EmptyState(
                icon: 'pf_heart',
                title: 'No saved pets yet',
                message: 'Tap the heart on a pet to save it here and come back to it anytime.',
              )
            else ...[
              Padding(
                padding: EdgeInsets.only(left: d(24), bottom: d(12)),
                child: Text(
                  '${pets.length} saved ${pets.length == 1 ? 'pet' : 'pets'}',
                  style: AppText.inter(context, 12.5, color: kSectionGray),
                ),
              ),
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
            ],
          ],
        );
      },
    );
  }
}
