import '../../../core/widgets/paw_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/favorites_store.dart';
import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pin_glyph.dart';
import '../../adoption/screens/adoption_application_screen.dart';
import '../../records/screens/adoption_cost_screen.dart';
import 'health_record_screen.dart';

/// Detail hewan. Bisa dibuka dari Home, Explore, hasil Find My Match,
/// dan daftar Like lewat [PetDetailScreen.open].
class PetDetailScreen extends StatelessWidget {
  const PetDetailScreen({super.key, required this.pet});

  final Pet pet;

  static const Color _brown = Color(0xFF6D4C41);
  static const Color _line = Color(0xFFECECEC);

  /// Buka halaman detail untuk [pet] (dipakai semua daftar hewan).
  static Future<void> open(BuildContext context, Pet pet) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/pet/${pet.id}'),
        builder: (_) => PetDetailScreen(pet: pet),
      ),
    );
  }

  void _soon(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final barHeight = context.dp(12 + 56 + 24) + bottomInset;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: barHeight + context.dp(16)),
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    // Warna hero ikut tampak di balik sudut melengkung sheet.
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: context.dp(402),
                      child: ColoredBox(color: pet.heroColor),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Hero(pet: pet),
                        _Sheet(
                          pet: pet,
                          onWhatsApp: () => _soon(context, 'WhatsApp will open here once the shelter number is connected.'),
                          onCall: () => _soon(context, 'Calling will be available once the shelter number is connected.'),
                          onBreakdown: () => AdoptionCostScreen.open(context, pet),
                          onHealth: () => HealthRecordScreen.open(context, pet),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: context.dp(23),
              top: context.dp(57),
              child: const PawBackButton(),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: barHeight,
              child: _BottomBar(
                pet: pet,
                bottomInset: bottomInset,
                onAdopt: () => AdoptionApplicationScreen.open(context, pet),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _Hero extends StatelessWidget {
  const _Hero({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.dp(374),
      child: Stack(
        children: [
          Positioned(
            top: context.dp(44),
            left: 0,
            right: 0,
            height: context.dp(330),
            child: Center(
              child: SizedBox(
                width: context.dp(330),
                height: context.dp(330),
                child: _FadedEdges(
                  child: PawImage(
                    pet.heroPhoto,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Memudarkan sisi kiri, kanan, dan atas foto agar menyatu dengan warna hero.
class _FadedEdges extends StatelessWidget {
  const _FadedEdges({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
        stops: [0, 0.07, 0.93, 1],
      ).createShader(rect),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000)],
          stops: [0, 0.07],
        ).createShader(rect),
        child: child,
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.pet,
    required this.onWhatsApp,
    required this.onCall,
    required this.onBreakdown,
    required this.onHealth,
  });

  final Pet pet;
  final VoidCallback onWhatsApp;
  final VoidCallback onCall;
  final VoidCallback onBreakdown;
  final VoidCallback onHealth;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(d(28))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: d(32)),
          // Nama + status
          Padding(
            padding: EdgeInsets.only(left: d(23), right: d(25)),
            child: SizedBox(
              height: d(40),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      pet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.inter(context, 31, weight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    width: d(75),
                    height: d(20),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8EADD),
                      borderRadius: BorderRadius.circular(d(10)),
                    ),
                    child: Text(
                      'Available',
                      style: AppText.inter(context, 10, color: const Color(0xFF595C47)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: d(7.5)),
          // Lokasi
          Padding(
            padding: EdgeInsets.only(left: d(25)),
            child: SizedBox(
              height: d(24),
              child: Row(
                children: [
                  PinGlyph(width: 12, height: 20),
                  SizedBox(width: d(12)),
                  Flexible(
                    child: Text(
                      '${pet.city} · ${pet.shelter}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.inter(context, 15.6, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: d(15.5)),
          Padding(
            padding: EdgeInsets.only(left: d(21), right: d(32)),
            child: Container(height: 1, color: AppColors.divider),
          ),
          SizedBox(height: d(17)),
          // Atribut
          Padding(
            padding: EdgeInsets.only(left: d(26), right: d(27)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AttrBox('Species', pet.species),
                _AttrBox('Gender', pet.genderLabel),
                _AttrBox('Age', pet.ageLabel),
                _AttrBox('Size', pet.sizeLabel),
              ],
            ),
          ),
          SizedBox(height: d(18.5)),
          Padding(
            padding: EdgeInsets.only(left: d(23)),
            child: SizedBox(
              height: d(24),
              child: Text('Summary', style: AppText.inter(context, 20, height: 1.2)),
            ),
          ),
          SizedBox(height: d(4.5)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: d(23)),
            child: Text(
              pet.summaryText,
              style: AppText.inter(context, 12, color: AppColors.muted, height: 1.25),
            ),
          ),
          SizedBox(height: d(16)),
          Padding(
            padding: EdgeInsets.only(left: d(23)),
            child: SizedBox(
              height: d(24),
              child: Text('Main contact', style: AppText.inter(context, 20, height: 1.2)),
            ),
          ),
          SizedBox(height: d(12)),
          Padding(
            padding: EdgeInsets.only(left: d(26), right: d(31)),
            child: _ContactCard(pet: pet, onWhatsApp: onWhatsApp, onCall: onCall),
          ),
          SizedBox(height: d(19)),
          Padding(
            padding: EdgeInsets.only(left: d(18), right: d(20)),
            child: _VerificationCard(onHealth: onHealth),
          ),
          SizedBox(height: d(16)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: d(18)),
            child: _CostCard(pet: pet, onBreakdown: onBreakdown),
          ),
        ],
      ),
    );
  }
}

class _AttrBox extends StatelessWidget {
  const _AttrBox(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      height: d(51),
      constraints: BoxConstraints(minWidth: d(78)),
      padding: EdgeInsets.symmetric(horizontal: d(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(14)),
        border: Border.all(color: const Color(0xFFF1F1F1), width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppText.inter(context, 10, color: AppColors.muted, height: 1.2)),
          SizedBox(height: d(2)),
          Text(
            value,
            style: AppText.inter(context, 13, weight: FontWeight.w700, color: PetDetailScreen._brown, height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.pet, required this.onWhatsApp, required this.onCall});

  final Pet pet;
  final VoidCallback onWhatsApp;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      height: d(57),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(28.5)),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(left: d(15), top: d(7.5), child: const AssetIcon('profile', width: 40, height: 40)),
          Positioned(
            left: d(71),
            top: d(11),
            child: Text(
              pet.shelter,
              style: AppText.inter(context, 13, weight: FontWeight.w500, color: AppColors.muted, height: 1.2),
            ),
          ),
          Positioned(
            left: d(71),
            top: d(32),
            child: Row(
              children: [
                const PinGlyph(width: 7, height: 11),
                SizedBox(width: d(6)),
                Text(
                  pet.location,
                  style: AppText.inter(context, 10, color: AppColors.muted, height: 1.2),
                ),
              ],
            ),
          ),
          Positioned(
            left: d(270),
            top: d(12.5),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onWhatsApp,
              child: Container(
                width: d(32),
                height: d(32),
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: PetDetailScreen._brown, shape: BoxShape.circle),
                child: const AssetIcon('wa', width: 18, height: 18),
              ),
            ),
          ),
          Positioned(
            left: d(307),
            top: d(12.5),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCall,
              child: Container(
                width: d(32),
                height: d(32),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.circleBorder, width: 1),
                ),
                child: const AssetIcon('telephone', width: 12, height: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.onHealth});

  final VoidCallback onHealth;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      height: d(239),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: PetDetailScreen._line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: d(36),
            child: Padding(
              padding: EdgeInsets.only(left: d(21)),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Verification status',
                  style: AppText.inter(context, 13, weight: FontWeight.w700, color: const Color(0xFF52524A)),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: d(21), right: d(15)),
            child: Container(height: 1, color: PetDetailScreen._line),
          ),
          const _VerifyRow(
            icon: AssetIcon('protect', width: 16, height: 18),
            title: 'Verified shelter',
            subtitle: 'Shelter identity verified by admin',
          ),
          const _VerifyRow(
            icon: AssetIcon('person', width: 15, height: 16),
            title: 'Rehoming authority checked',
            subtitle: 'Proof of ownership or transfer rights verified',
          ),
          const _VerifyRow(
            icon: AssetIcon('document', width: 11, height: 16),
            title: 'Health records reviewed',
            subtitle: 'Veterinary assessment available',
          ),
          _VerifyRow(
            icon: const AssetIcon('health_record', width: 19, height: 16),
            title: 'View health record',
            subtitle: 'Vaccination & medical history',
            last: true,
            onTap: onHealth,
          ),
        ],
      ),
    );
  }
}

class _VerifyRow extends StatelessWidget {
  const _VerifyRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.last = false,
    this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: d(49),
        child: Stack(
          children: [
            // Ikon rata tengah di kolom 24 lebar (pusat x = 28.5 dari tepi kartu).
            Positioned(
              left: d(16.5),
              top: d(8),
              width: d(24),
              height: d(20),
              child: Center(child: icon),
            ),
            Positioned(
              left: d(47),
              top: d(8.5),
              child: Text(
                title,
                style: AppText.inter(context, 12, weight: FontWeight.w600, height: 1.33),
              ),
            ),
            Positioned(
              left: d(47),
              top: d(26.5),
              child: Text(
                subtitle,
                style: AppText.inter(context, 12, color: AppColors.muted, height: 1.33),
              ),
            ),
            if (last)
              Positioned(
                right: d(16),
                top: d(18),
                child: const AssetIcon('arrow', width: 7, height: 14, color: Color(0xFF52524A)),
              ),
            if (!last)
              Positioned(
                left: d(21),
                right: d(15),
                bottom: 0,
                height: 1,
                child: const ColoredBox(color: PetDetailScreen._line),
              ),
          ],
        ),
      ),
    );
  }
}

class _CostCard extends StatelessWidget {
  const _CostCard({required this.pet, required this.onBreakdown});

  final Pet pet;
  final VoidCallback onBreakdown;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      height: d(60),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: PetDetailScreen._line, width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(17),
            top: d(12),
            child: Text(
              'Care cost contribution',
              style: AppText.inter(context, 11, color: AppColors.muted, height: 1.45),
            ),
          ),
          Positioned(
            left: d(17),
            top: d(29),
            child: Text(
              pet.careCostLabel,
              style: AppText.inter(context, 15, weight: FontWeight.w700, height: 1.25),
            ),
          ),
          Positioned(
            right: d(13),
            top: d(21),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBreakdown,
              child: Text(
                'View breakdown',
                style: AppText.inter(
                  context,
                  11,
                  weight: FontWeight.w600,
                  color: PetDetailScreen._brown,
                  height: 1.4,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.pet, required this.bottomInset, required this.onAdopt});

  final Pet pet;
  final double bottomInset;
  final VoidCallback onAdopt;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(d(22), d(12), d(19), d(24) + bottomInset),
      child: Row(
        children: [
          ListenableBuilder(
            listenable: favoritesStore,
            builder: (context, _) {
              final liked = favoritesStore.isLiked(pet.id);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => favoritesStore.toggle(pet.id),
                child: Container(
                  width: d(56),
                  height: d(56),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(d(18)),
                    border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
                  ),
                  child: liked
                      ? const AssetIcon('heart_full', width: 22, height: 20)
                      : Icon(Icons.favorite_border, size: d(24), color: const Color(0xFFFF0000)),
                ),
              );
            },
          ),
          SizedBox(width: d(15)),
          Expanded(
            child: Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(d(18)),
              child: InkWell(
                borderRadius: BorderRadius.circular(d(18)),
                onTap: onAdopt,
                child: Container(
                  height: d(55),
                  alignment: Alignment.center,
                  child: Text(
                    'Adopt Now',
                    style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
