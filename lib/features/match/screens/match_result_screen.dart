import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../explore/screens/explore_screen.dart';
import '../../shell/screens/main_shell.dart';
import '../data/match_engine.dart';
import 'match_quiz_screen.dart';

/// Hasil Find My Match. Skor berasal dari [MatchEngine] (bobot transparan),
/// bersifat rekomendasi awal; keputusan akhir ada di shelter/rescuer.
/// Catatan: layout halaman ini belum ada di Figma, dibuat mengikuti gaya
/// Home/Explore.
class MatchResultScreen extends StatelessWidget {
  const MatchResultScreen({super.key, required this.answers});

  final Map<String, String> answers;

  void _backToHome(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MainShell.routeName || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = MatchEngine.recommend(
      answers,
      [...PetData.recommended, ...PetData.nearby],
    );
    // Hindari duplikat (id sama) bila ada.
    final seen = <String>{};
    final results = all.where((r) => seen.add(r.pet.id)).take(6).toList();
    final notes = MatchEngine.preparationNotes(answers);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final barHeight = context.dp(18 + 50 + 24) + bottomInset;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHome(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              SingleChildScrollView(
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
                                child: PawBackButton(onTap: () => _backToHome(context)),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                top: context.dp(7.1),
                                child: Center(
                                  child: Text(
                                    'Your Matches',
                                    style: AppText.inter(context, 20, weight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: context.dp(30)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: context.dp(21)),
                          child: _InfoPanel(
                            text: results.isEmpty
                                ? 'No pets match your answers yet. Try changing your preferences.'
                                : 'Based on your answers. A match is only a starting point. '
                                    'The final decision is made by the shelter or rescuer.',
                          ),
                        ),
                        SizedBox(height: context.dp(18)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: context.dp(21)),
                          child: Column(
                            children: [
                              for (var i = 0; i < results.length; i++) ...[
                                if (i > 0) SizedBox(height: context.dp(14)),
                                _MatchCard(result: results[i]),
                              ],
                            ],
                          ),
                        ),
                        if (notes.isNotEmpty) ...[
                          SizedBox(height: context.dp(22)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: context.dp(21)),
                            child: _PrepPanel(notes: notes),
                          ),
                        ],
                        SizedBox(height: barHeight + context.dp(16)),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: barHeight,
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(
                    context.dp(20),
                    context.dp(18),
                    context.dp(22),
                    context.dp(24) + bottomInset,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: context.dp(113),
                        child: SecondaryButton(
                          label: 'Ulangi',
                          onPressed: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(builder: (_) => const MatchQuizScreen()),
                          ),
                        ),
                      ),
                      SizedBox(width: context.dp(9)),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Lihat Semua',
                          height: 50,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => const ExploreScreen()),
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
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: context.dp(14), vertical: context.dp(12)),
      decoration: BoxDecoration(
        color: AppColors.softBeige,
        borderRadius: BorderRadius.circular(context.dp(14)),
      ),
      child: Text(
        text,
        style: AppText.inter(context, 12, color: AppColors.muted, height: 16 / 12),
      ),
    );
  }
}

class _PrepPanel extends StatelessWidget {
  const _PrepPanel({required this.notes});

  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.dp(14)),
      decoration: BoxDecoration(
        color: AppColors.softBeige,
        borderRadius: BorderRadius.circular(context.dp(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Before you apply',
            style: AppText.inter(context, 14, weight: FontWeight.w700),
          ),
          SizedBox(height: context.dp(8)),
          for (final n in notes)
            Padding(
              padding: EdgeInsets.only(bottom: context.dp(6)),
              child: _Bullet(icon: Icons.info_outline, color: AppColors.primary, text: n),
            ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: context.dp(1)),
          child: Icon(icon, size: context.dp(14), color: color),
        ),
        SizedBox(width: context.dp(6)),
        Expanded(
          child: Text(
            text,
            style: AppText.inter(context, 12, color: AppColors.muted, height: 15 / 12),
          ),
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.result});

  final MatchResult result;

  @override
  Widget build(BuildContext context) {
    final pet = result.pet;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.dp(22)),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3.5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: context.dp(110),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(context.dp(20)),
                  child: Image.asset(
                    pet.photo,
                    width: context.dp(122),
                    height: context.dp(110),
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: context.dp(17)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(context, 20, weight: FontWeight.w700),
                      ),
                      SizedBox(height: context.dp(4)),
                      Text(
                        pet.breedAge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(context, 13, color: AppColors.muted),
                      ),
                      SizedBox(height: context.dp(8)),
                      _ScoreBadge(result: result),
                    ],
                  ),
                ),
                SizedBox(width: context.dp(12)),
              ],
            ),
          ),
          if (result.reasons.isNotEmpty || result.considerations.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(context.dp(16), context.dp(4), context.dp(16), context.dp(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (result.reasons.isNotEmpty) ...[
                    Text('Why it fits', style: AppText.inter(context, 12, weight: FontWeight.w700)),
                    SizedBox(height: context.dp(6)),
                    for (final r in result.reasons)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.dp(4)),
                        child: _Bullet(
                          icon: Icons.check_circle_outline,
                          color: AppColors.primary,
                          text: r,
                        ),
                      ),
                  ],
                  if (result.considerations.isNotEmpty) ...[
                    SizedBox(height: context.dp(6)),
                    Text('Keep in mind', style: AppText.inter(context, 12, weight: FontWeight.w700)),
                    SizedBox(height: context.dp(6)),
                    for (final c in result.considerations)
                      Padding(
                        padding: EdgeInsets.only(bottom: context.dp(4)),
                        child: _Bullet(
                          icon: Icons.error_outline,
                          color: result.critical ? AppColors.error : AppColors.muted,
                          text: c,
                        ),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.result});

  final MatchResult result;

  @override
  Widget build(BuildContext context) {
    final critical = result.critical;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: context.dp(10), vertical: context.dp(4)),
      decoration: BoxDecoration(
        color: critical ? const Color(0xFFFBE9E7) : AppColors.primary,
        borderRadius: BorderRadius.circular(context.dp(12)),
      ),
      child: Text(
        critical ? 'Not recommended for your home' : '${result.score}% match',
        style: AppText.inter(
          context,
          11,
          weight: FontWeight.w600,
          color: critical ? AppColors.error : Colors.white,
        ),
      ),
    );
  }
}
