import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/glyphs.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_icon.dart';
import '../../../core/widgets/paw_search_bar.dart';
import '../../../core/widgets/pet_cards.dart';
import '../../explore/screens/explore_screen.dart';
import '../../match/screens/match_intro_screen.dart';
import '../../shell/screens/main_shell.dart';
import '../../notification/data/notification_store.dart';
import '../../notification/screens/notification_center_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userName = 'Pawparent'});

  /// TODO: ambil dari data user setelah login.
  final String userName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PetCategory _category = PetCategory.all;

  @override
  void initState() {
    super.initState();
    PetData.revision.addListener(_onPets);
    PetData.refresh();
    NotificationStore.syncFromServer();
  }

  @override
  void dispose() {
    PetData.revision.removeListener(_onPets);
    super.dispose();
  }

  void _onPets() {
    if (mounted) setState(() {});
  }

  void _openExplore({bool focusSearch = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExploreScreen(
          initialCategory: _category,
          autofocusSearch: focusSearch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommended =
        PetData.recommended.where((p) => p.matches(_category)).toList();
    final nearby = PetData.nearby.where((p) => p.matches(_category)).toList();
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SingleChildScrollView(
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.dp(61)),
                _Header(userName: widget.userName),
                SizedBox(height: context.dp(28)),
                Padding(
                  padding: EdgeInsets.only(left: context.dp(28)),
                  child: Row(
                    children: [
                      PawSearchBar(
                        width: 301,
                        height: 50,
                        readOnly: true,
                        onTap: () => _openExplore(focusSearch: true),
                      ),
                      SizedBox(width: context.dp(8)),
                      _FilterButton(onTap: () => _openExplore()),
                    ],
                  ),
                ),
                SizedBox(height: context.dp(31)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.dp(17)),
                  child: _Banner(
                    onFindMatch: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const MatchIntroScreen()),
                    ),
                  ),
                ),
                SizedBox(height: context.dp(26.9)),
                SizedBox(
                  height: context.dp(82),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: context.dp(10)),
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => SizedBox(width: context.dp(8)),
                    itemBuilder: (context, i) {
                      final c = _categories[i];
                      return _CategoryChip(
                        item: c,
                        selected: c.category == _category,
                        onTap: () => setState(() => _category = c.category),
                      );
                    },
                  ),
                ),
                SizedBox(height: context.dp(34.1)),
                _SectionHeader(
                  title: 'Recomended For You',
                  left: 13,
                  right: 24,
                  onSeeAll: () => _openExplore(),
                ),
                SizedBox(height: context.dp(13.3)),
                if (recommended.isEmpty)
                  const _EmptyNote()
                else
                  _MasonryGrid(pets: recommended),
                SizedBox(height: context.dp(27)),
                _SectionHeader(
                  title: 'Near You',
                  left: 18,
                  right: 19,
                  onSeeAll: () => _openExplore(),
                ),
                SizedBox(height: context.dp(12.4)),
                if (nearby.isEmpty)
                  const _EmptyNote()
                else
                  Padding(
                    padding: EdgeInsets.only(left: context.dp(19), right: context.dp(23)),
                    child: Column(
                      children: [
                        for (var i = 0; i < nearby.length; i++) ...[
                          if (i > 0) SizedBox(height: context.dp(12)),
                          PetListCard(pet: nearby[i]),
                        ],
                      ],
                    ),
                  ),
                // Ruang agar item terakhir tidak tertutup bottom nav (tinggi 70).
                SizedBox(height: context.dp(70 + 24) + bottomInset),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.userName});

  /// Dipakai bila pengguna belum mengisi nama di Profile.
  final String userName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) => _buildHeader(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final name = userStore.hasName ? userStore.firstName : userName;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.dp(24)),
      child: SizedBox(
        height: context.dp(40),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => MainShell.tab.value = 3,
              child: Container(
                width: context.dp(40),
                height: context.dp(40),
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: userStore.hasPhoto
                    ? ClipOval(
                        child: Image.memory(
                          userStore.photo!,
                          width: context.dp(40),
                          height: context.dp(40),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const ProfileGlyph(width: 19, color: Colors.black, stroke: 1.6),
              ),
            ),
            SizedBox(width: context.dp(10)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.dp(2.8)),
                  Text('Good Morning,', style: AppText.inter(context, 10)),
                  SizedBox(height: context.dp(0.8)),
                  Row(
                    children: [
                      Text(
                        name,
                        style: AppText.inter(context, 15, weight: FontWeight.w700),
                      ),
                      SizedBox(width: context.dp(3)),
                      SizedBox(
                        width: context.dp(14),
                        height: context.dp(14),
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              top: context.dp(6),
                              child: Transform.rotate(
                                angle: 0.5,
                                child: PawIcon(size: context.dp(7), color: AppColors.primary),
                              ),
                            ),
                            Positioned(
                              left: context.dp(6),
                              top: 0,
                              child: Transform.rotate(
                                angle: 0.5,
                                child: PawIcon(size: context.dp(7), color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => NotificationCenterScreen.open(context),
              child: ValueListenableBuilder<int>(
                valueListenable: NotificationStore.revision,
                builder: (context, _, __) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: context.dp(40),
                      height: context.dp(40),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const AssetIcon('notif', width: 18, height: 19),
                    ),
                    if (NotificationStore.hasUnread)
                      Positioned(
                        right: context.dp(9),
                        top: context.dp(9),
                        child: Container(
                          width: context.dp(9),
                          height: context.dp(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9534F),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: context.dp(1.5)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: context.dp(44),
        height: context.dp(44),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.circleBorder, width: 1),
        ),
        child: const FilterGlyph(width: 19),
      ),
    );
  }
}

/// Banner "Give a Pet a Home": gambar dari Figma + area tap "Find My Match".
class _Banner extends StatelessWidget {
  const _Banner({required this.onFindMatch});

  final VoidCallback onFindMatch;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.dp(20)),
      child: SizedBox(
        height: context.dp(139),
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/home/give_a_pet_a_home.webp',
                fit: BoxFit.fill,
              ),
            ),
            Positioned(
              left: context.dp(16),
              top: context.dp(98),
              width: context.dp(103),
              height: context.dp(28),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFindMatch,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatItem {
  const _CatItem(this.category, this.label, this.icon, this.w, this.h);

  final PetCategory category;
  final String label;
  final String icon;
  final double w;
  final double h;
}

const List<_CatItem> _categories = [
  _CatItem(PetCategory.all, 'All', 'paw_outline', 30, 30),
  _CatItem(PetCategory.dog, 'Dog', 'dog', 39, 31),
  _CatItem(PetCategory.cat, 'Cat', 'cat', 35, 31),
  _CatItem(PetCategory.kitten, 'Kitten', 'kitten', 30, 27),
  _CatItem(PetCategory.puppies, 'Puppies', 'puppie', 28, 25),
];

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.item, required this.selected, required this.onTap});

  final _CatItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : Colors.black;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: context.dp(72),
        height: context.dp(82),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(context.dp(22)),
          border: selected
              ? null
              : Border.all(color: AppColors.chipBorder, width: context.dp(2)),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: context.dp(30) - context.dp(item.h) / 2,
              child: Center(
                child: AssetIcon(
                  item.icon,
                  width: item.w,
                  height: item.h,
                  color: fg,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: context.dp(50.3),
              child: Center(
                child: Text(item.label, style: AppText.inter(context, 15, color: fg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.left,
    required this.right,
    required this.onSeeAll,
  });

  final String title;
  final double left;
  final double right;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: context.dp(left), right: context.dp(right)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppText.inter(context, 17, weight: FontWeight.w700)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSeeAll,
            child: Text(
              'See all',
              style: AppText.inter(
                context,
                14,
                weight: FontWeight.w500,
                color: AppColors.softGray,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid 2 kolom bergaya masonry: tinggi foto kiri/kanan bergantian 209 / 223.
class _MasonryGrid extends StatelessWidget {
  const _MasonryGrid({required this.pets});

  final List<Pet> pets;

  @override
  Widget build(BuildContext context) {
    Widget column(int col) {
      final items = <Widget>[];
      for (var i = col; i < pets.length; i += 2) {
        final row = i ~/ 2;
        final tall = (col == 0) == (row.isOdd);
        if (items.isNotEmpty) items.add(SizedBox(height: context.dp(13)));
        items.add(PetGridCard(pet: pets[i], photoHeight: tall ? 223 : 209));
      }
      return Column(children: items);
    }

    return Padding(
      padding: EdgeInsets.only(left: context.dp(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          column(0),
          SizedBox(width: context.dp(11)),
          column(1),
        ],
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.dp(24)),
      child: Center(
        child: Text(
          'Belum ada hewan untuk kategori ini',
          style: AppText.inter(context, 13, color: AppColors.muted),
        ),
      ),
    );
  }
}
