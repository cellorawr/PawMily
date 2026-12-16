import 'package:flutter/material.dart';

import '../../../core/data/favorites_store.dart';
import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/pet_cards.dart';
import '../../profile/widgets/settings_widgets.dart';

/// Tab Like (desain "Favourites"): judul di tengah, chip kategori, lalu grid
/// 2 kolom bergaya masonry berisi hewan yang di-like. Ketuk kartu untuk detail,
/// ketuk hati untuk melepas dari favorit.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  PetCategory _category = PetCategory.all;

  // Lebar chip mengikuti desain (Puppy memang lebih lebar).
  static const _chips = <(PetCategory, String, double)>[
    (PetCategory.all, 'All', 51),
    (PetCategory.dog, 'Dog', 56),
    (PetCategory.cat, 'Cat', 52),
    (PetCategory.kitten, 'Kitten', 72),
    (PetCategory.puppies, 'Puppy', 94),
  ];

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final inset = MediaQuery.viewPaddingOf(context).bottom;

    return ListenableBuilder(
      listenable: favoritesStore,
      builder: (context, _) {
        final saved = <Pet>[
          for (final id in favoritesStore.ids.reversed)
            if (PetData.byId(id) != null) PetData.byId(id)!,
        ];
        final pets = saved.where((p) => p.matches(_category)).toList();

        return SingleChildScrollView(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: d(69.4)),
                  Center(
                    child: Text(
                      'Like',
                      style: AppText.inter(context, 19.4, weight: FontWeight.w600, height: 1.0),
                    ),
                  ),
                  SizedBox(height: d(126 - 69.4 - 19.4)),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: d(16)),
                    child: Row(
                      children: [
                        for (var i = 0; i < _chips.length; i++) ...[
                          if (i > 0) SizedBox(width: d(14.5)),
                          _LikeChip(
                            label: _chips[i].$2,
                            width: _chips[i].$3,
                            selected: _chips[i].$1 == _category,
                            onTap: () => setState(() => _category = _chips[i].$1),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: d(191 - 157)),
                  if (pets.isEmpty)
                    EmptyState(
                      icon: 'pf_heart',
                      title: saved.isEmpty ? 'No favorites yet' : 'No pets in this category',
                      message: saved.isEmpty
                          ? 'Tap the heart on a pet to save it here.'
                          : 'Try another category to see your other saved pets.',
                    )
                  else
                    Padding(
                      padding: EdgeInsets.only(left: d(18)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _column(context, pets, 0),
                          SizedBox(width: d(11)),
                          _column(context, pets, 1),
                        ],
                      ),
                    ),
                  SizedBox(height: d(70 + 24) + inset),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Tinggi foto kiri/kanan bergantian 209 / 223 (sama dengan grid di Home).
  Widget _column(BuildContext context, List<Pet> pets, int col) {
    final items = <Widget>[];
    for (var i = col; i < pets.length; i += 2) {
      final row = i ~/ 2;
      final tall = (col == 0) == (row.isOdd);
      if (items.isNotEmpty) items.add(SizedBox(height: context.dp(13)));
      items.add(PetGridCard(pet: pets[i], photoHeight: tall ? 223 : 209));
    }
    return Column(children: items);
  }
}

class _LikeChip extends StatelessWidget {
  const _LikeChip({required this.label, required this.width, required this.selected, required this.onTap});

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: d(width),
        height: d(31),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(d(16)),
          boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 3, offset: Offset(0, 1))],
        ),
        child: Text(
          label,
          style: AppText.inter(
            context,
            14.5,
            weight: FontWeight.w500,
            color: selected ? Colors.white : kBrown,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
