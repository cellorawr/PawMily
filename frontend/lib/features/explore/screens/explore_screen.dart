import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/paw_search_bar.dart';
import '../../../core/widgets/pet_cards.dart';

/// Explore / Search: pencarian, chip kategori, dan daftar hewan.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    this.initialCategory = PetCategory.all,
    this.autofocusSearch = false,
  });

  final PetCategory initialCategory;
  final bool autofocusSearch;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late PetCategory _category = widget.initialCategory;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    PetData.revision.addListener(_onPets);
  }

  void _onPets() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PetData.revision.removeListener(_onPets);
    _search.dispose();
    super.dispose();
  }

  static const _chips = <(PetCategory, String)>[
    (PetCategory.all, 'All'),
    (PetCategory.dog, 'Dog'),
    (PetCategory.cat, 'Cat'),
    (PetCategory.kitten, 'Kitten'),
    (PetCategory.puppies, 'Puppies'),
  ];

  @override
  Widget build(BuildContext context) {
    final pets = PetData.nearby
        .where((p) => p.matches(_category) && p.matchesQuery(_search.text))
        .toList();
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.dp(61)),
                  SizedBox(
                    height: context.dp(40),
                    child: Stack(
                      children: [
                        Positioned(
                          left: context.dp(24),
                          top: 0,
                          child: const PawBackButton(),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: context.dp(7.1),
                          child: Center(
                            child: Text(
                              'Search',
                              style: AppText.inter(context, 20, weight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.dp(27)),
                  Padding(
                    padding: EdgeInsets.only(left: context.dp(27)),
                    child: PawSearchBar(
                      width: 358,
                      height: 49,
                      controller: _search,
                      autofocus: widget.autofocusSearch,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(height: context.dp(26)),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: context.dp(22)),
                    child: Row(
                      children: [
                        for (var i = 0; i < _chips.length; i++) ...[
                          if (i > 0) SizedBox(width: context.dp(11)),
                          _Chip(
                            label: _chips[i].$2,
                            selected: _chips[i].$1 == _category,
                            onTap: () => setState(() => _category = _chips[i].$1),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: context.dp(30)),
                  if (pets.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: context.dp(48)),
                      child: Center(
                        child: Text(
                          'Hewan tidak ditemukan',
                          style: AppText.inter(context, 14, color: AppColors.muted),
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.only(left: context.dp(21), right: context.dp(21)),
                      child: Column(
                        children: [
                          for (var i = 0; i < pets.length; i++) ...[
                            if (i > 0) SizedBox(height: context.dp(12)),
                            PetListCard(pet: pets[i]),
                          ],
                        ],
                      ),
                    ),
                  SizedBox(height: context.dp(24) + bottomInset),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: context.dp(31),
        padding: EdgeInsets.symmetric(horizontal: context.dp(17.5)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(context.dp(16)),
          border: selected
              ? null
              : Border.all(color: AppColors.chipBorder, width: context.dp(1.6)),
        ),
        child: Text(
          label,
          style: AppText.inter(
            context,
            14.5,
            weight: FontWeight.w500,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}
