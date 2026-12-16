import '../../../core/widgets/paw_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/user_store.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../pet/screens/pet_detail_screen.dart';
import '../../shell/screens/main_shell.dart';
import '../data/match_engine.dart';
import '../data/trait_engine.dart';
import 'match_quiz_screen.dart';

/// Hasil Find My Match: 3 trait gaya hidup (stamp) + 3 hewan teratas.
/// Trait dihitung oleh [TraitEngine], hewan oleh [MatchEngine] (bobot
/// transparan). Ini rekomendasi awal; keputusan akhir ada di shelter.
class MatchResultScreen extends StatelessWidget {
  const MatchResultScreen({super.key, required this.answers});

  final Map<String, String> answers;

  // TODO(API): nama dari akun yang login.

  void _backToHome(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MainShell.routeName || route.isFirst,
    );
  }

  void _changeAnswers(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => MatchQuizScreen(initialAnswers: answers)),
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final traits = TraitEngine.top(answers);
    final results = MatchEngine.recommend(answers, PetData.all).take(3).toList();
    final notes = MatchEngine.preparationNotes(answers);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHome(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: d(62)),
                    SizedBox(
                      height: d(40),
                      child: Stack(
                        children: [
                          Positioned(
                            left: d(25),
                            top: 0,
                            child: PawBackButton(onTap: () => _backToHome(context)),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: d(8),
                            child: Center(
                              child: Text(
                                'Your match results',
                                style: AppText.inter(context, 20, weight: FontWeight.w600, height: 1.2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: d(42)),
                    Padding(
                      padding: EdgeInsets.only(left: d(29)),
                      child: _TraitCard(traits: traits),
                    ),
                    SizedBox(height: d(34)),
                    Padding(
                      padding: EdgeInsets.only(left: d(24)),
                      child: SizedBox(
                        height: d(30),
                        child: Text(
                          'Good to know',
                          style: AppText.inter(context, 24, weight: FontWeight.w700, height: 1.25),
                        ),
                      ),
                    ),
                    SizedBox(height: d(5)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: d(24)),
                      child: Text(
                        'Suggested based on your lifestyle. Final adoption approval is made by the shelter.',
                        style: AppText.inter(context, 12, color: AppColors.muted, height: 1.33),
                      ),
                    ),
                    SizedBox(height: d(10.5)),
                    if (results.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: d(24), vertical: d(24)),
                        child: Text(
                          'No pets match your answers yet. Try changing your answers.',
                          style: AppText.inter(context, 13, color: AppColors.muted),
                        ),
                      )
                    else
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: d(15.5)),
                        child: Column(
                          children: [
                            for (var i = 0; i < results.length; i++) ...[
                              if (i > 0) SizedBox(height: d(10)),
                              _ResultCard(
                                result: results[i],
                                onTap: () => PetDetailScreen.open(context, results[i].pet),
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (notes.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(d(24), d(16), d(24), 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final n in notes)
                              Padding(
                                padding: EdgeInsets.only(bottom: d(4)),
                                child: Text(
                                  '• $n',
                                  style: AppText.inter(context, 11, color: AppColors.muted, height: 1.3),
                                ),
                              ),
                          ],
                        ),
                      ),
                    SizedBox(height: d(70)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: d(18)),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(d(22)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(d(22)),
                          onTap: () => _changeAnswers(context),
                          child: Container(
                            height: d(55),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(d(22)),
                              border: Border.all(color: const Color(0xFFEAEAEA), width: 1),
                            ),
                            child: Text(
                              'Ubah Jawaban',
                              style: AppText.inter(context, 16, weight: FontWeight.w700, color: AppColors.primary),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: d(32) + bottomInset),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------

class _TraitCard extends StatelessWidget {
  const _TraitCard({required this.traits});

  final List<TraitScore> traits;

  // Per peringkat: ukuran stamp, posisi (relatif kartu), badge, pill.
  static const _slots = <_Slot>[
    _Slot(stamp: 100, sx: 133, sy: 115, bx: 218, by: 120, bw: 61, bh: 30, bf: 14, px: 86, py: 221, pw: 194, pf: 20),
    _Slot(stamp: 90, sx: 43, sy: 278, bx: 102, by: 277, bw: 47, bh: 20, bf: 11, px: 21, py: 376, pw: 131.5, pf: 14),
    _Slot(stamp: 80, sx: 223, sy: 303, bx: 288, by: 311.5, bw: 47, bh: 20, bf: 11, px: 197, py: 391, pw: 132, pf: 13),
  ];

  static const Color _badge = Color(0xFFE23A4E);
  static const Color _pill = Color(0xFFD38C63);

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final children = <Widget>[
      Positioned(
        left: 0,
        right: 0,
        top: d(37),
        child: Padding(
          padding: EdgeInsets.only(left: d(8)),
          child: Center(
            child: Text(
              'Great job, ${userStore.hasName ? userStore.firstName : 'Pawparent'}',
              style: AppText.inter(context, 20, weight: FontWeight.w600, color: const Color(0xFF6D4C41), height: 1.2),
            ),
          ),
        ),
      ),
      Positioned(
        left: d(46),
        width: d(260),
        top: d(69),
        child: Text(
          'Based on your lifestyle, you’re a great fit for pets with these traits:',
          textAlign: TextAlign.center,
          style: AppText.inter(context, 12, color: AppColors.primary, height: 1.25),
        ),
      ),
    ];

    for (var i = 0; i < traits.length && i < _slots.length; i++) {
      final s = _slots[i];
      final t = traits[i];
      children.addAll([
        Positioned(
          left: d(s.sx),
          top: d(s.sy),
          child: Image.asset(
            t.trait.asset,
            width: d(s.stamp),
            height: d(s.stamp),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
        Positioned(
          left: d(s.px),
          top: d(s.py),
          child: Container(
            width: d(s.pw),
            height: d(34),
            padding: EdgeInsets.symmetric(horizontal: d(6)),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _pill, borderRadius: BorderRadius.circular(d(17))),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                t.trait.label,
                maxLines: 1,
                style: AppText.inter(context, s.pf, weight: FontWeight.w700, color: Colors.white),
              ),
            ),
          ),
        ),
        Positioned(
          left: d(s.bx),
          top: d(s.by),
          child: Container(
            width: d(s.bw),
            height: d(s.bh),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _badge, borderRadius: BorderRadius.circular(d(s.bh / 2))),
            child: Text(
              '${t.percent}%',
              style: AppText.inter(context, s.bf, weight: FontWeight.w500, color: Colors.white, height: 1.1),
            ),
          ),
        ),
      ]);
    }

    return Container(
      width: d(344),
      height: d(452),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(20)),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 5, offset: Offset(0, 0.5)),
        ],
      ),
      child: Stack(children: children),
    );
  }
}

class _Slot {
  const _Slot({
    required this.stamp,
    required this.sx,
    required this.sy,
    required this.bx,
    required this.by,
    required this.bw,
    required this.bh,
    required this.bf,
    required this.px,
    required this.py,
    required this.pw,
    required this.pf,
  });

  final double stamp, sx, sy, bx, by, bw, bh, bf, px, py, pw, pf;
}

// -----------------------------------------------------------------------------

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onTap});

  final MatchResult result;
  final VoidCallback onTap;

  static const Color _clock = Color(0xFF7F5B15);

  String get _label {
    if (result.critical) return 'Low match';
    if (result.score >= 80) return 'High match';
    if (result.score >= 60) return 'Good match';
    return 'Low match';
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final pet = result.pet;
    final reasons = result.reasons.isEmpty
        ? const ['Suggested from your answers']
        : result.reasons.take(2).toList();
    final notes = result.considerations.isEmpty
        ? const ['Final approval is made by the shelter']
        : result.considerations.take(2).toList();
    final small = AppText.inter(context, 10, color: AppColors.muted, height: 1.2);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFCFCFA),
          borderRadius: BorderRadius.circular(d(26)),
          border: Border.all(color: const Color(0xFFEDEDE8), width: 1),
        ),
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(d(14), d(16), d(12), d(14)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(d(16)),
                    child: PawImage(
                      pet.cardPhoto ?? pet.photo,
                      width: d(100),
                      height: d(100),
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: d(15)),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: d(1)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: d(18),
                            child: Text(
                              pet.name,
                              maxLines: 1,
                              style: AppText.inter(context, 14, weight: FontWeight.w700, height: 1.2),
                            ),
                          ),
                          SizedBox(height: d(1)),
                          SizedBox(
                            height: d(16),
                            child: Text(
                              '${pet.species} · ${pet.genderLabel} · ${pet.ageShort}',
                              maxLines: 1,
                              style: AppText.inter(context, 12, color: AppColors.muted, height: 1.3),
                            ),
                          ),
                          SizedBox(height: d(3)),
                          SizedBox(height: d(14), child: Text('Why it\'s a good fit', style: small)),
                          SizedBox(height: d(1)),
                          for (final r in reasons)
                            SizedBox(
                              height: d(15),
                              child: Row(
                                children: [
                                  SizedBox(width: d(14.5), child: const Align(alignment: Alignment.centerLeft, child: AssetIcon('check', width: 8, height: 6))),
                                  Expanded(
                                    child: Text(
                                      r,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.inter(context, 10, color: const Color(0xFF5F6856), height: 1.2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          SizedBox(height: d(2)),
                          SizedBox(height: d(14), child: Text('Things to consider', style: small)),
                          SizedBox(height: d(2)),
                          for (final n in notes)
                            Padding(
                              padding: EdgeInsets.only(bottom: d(1)),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: d(14.5),
                                    height: d(12),
                                    child: const Align(alignment: Alignment.centerLeft, child: AssetIcon('clock', width: 9, height: 9)),
                                  ),
                                  Expanded(
                                    child: Text(
                                      n,
                                      style: AppText.inter(context, 10, color: _clock, height: 1.2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: d(13),
              right: d(11.5),
              child: Container(
                width: d(77),
                height: d(19.5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EADD),
                  borderRadius: BorderRadius.circular(d(10)),
                ),
                child: Text(_label, style: AppText.inter(context, 10, color: const Color(0xFF595C47), height: 1.1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
