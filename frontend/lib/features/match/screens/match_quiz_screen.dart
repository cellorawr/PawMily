import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../data/quiz_data.dart';
import 'match_result_screen.dart';

/// Kuis Find My Match: 7 langkah, tiap langkah berisi beberapa pertanyaan
/// pilihan tunggal. Setelah langkah terakhir langsung ke hasil.
class MatchQuizScreen extends StatefulWidget {
  const MatchQuizScreen({super.key, this.initialAnswers});

  /// Jawaban sebelumnya (dari tombol "Ubah Jawaban" di hasil).
  final Map<String, String>? initialAnswers;

  @override
  State<MatchQuizScreen> createState() => _MatchQuizScreenState();
}

class _MatchQuizScreenState extends State<MatchQuizScreen> {
  final ScrollController _scroll = ScrollController();
  late final Map<String, String> _answers = {...?widget.initialAnswers};
  int _step = 0;

  int get _total => QuizData.steps.length;
  QuizStep get _current => QuizData.steps[_step];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _stepComplete =>
      _current.questions.every((q) => _answers.containsKey(q.id));

  void _goTo(int step) {
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _prev() {
    if (_step == 0) {
      Navigator.of(context).maybePop();
    } else {
      _goTo(_step - 1);
    }
  }

  void _next() {
    if (!_stepComplete) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please answer all questions to continue.')),
        );
      return;
    }
    if (_step < _total - 1) {
      _goTo(_step + 1);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MatchResultScreen(answers: Map.of(_answers)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final barHeight = context.dp(18 + 50 + 24) + bottomInset;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _prev();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              SingleChildScrollView(
                controller: _scroll,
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
                                child: PawBackButton(onTap: _prev),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                top: context.dp(7.1),
                                child: Center(
                                  child: Text(
                                    'Find My Match',
                                    style: AppText.inter(context, 20, weight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: context.dp(25)),
                        Padding(
                          padding: EdgeInsets.only(left: context.dp(18), right: context.dp(19)),
                          child: Row(
                            children: [
                              for (var i = 0; i < _total; i++) ...[
                                if (i > 0) SizedBox(width: context.dp(10)),
                                Expanded(
                                  child: Container(
                                    height: context.dp(6),
                                    decoration: BoxDecoration(
                                      color: i <= _step ? AppColors.primary : Colors.white,
                                      borderRadius: BorderRadius.circular(context.dp(3)),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: context.dp(8.1)),
                        Padding(
                          padding: EdgeInsets.only(left: context.dp(19)),
                          child: Text(
                            'Step ${_step + 1} of $_total',
                            style: AppText.inter(context, 12, color: AppColors.muted),
                          ),
                        ),
                        SizedBox(height: context.dp(26.4)),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Column(
                            key: ValueKey<int>(_step),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < _current.questions.length; i++) ...[
                                if (i > 0) SizedBox(height: context.dp(22)),
                                _QuestionBlock(
                                  question: _current.questions[i],
                                  selected: _answers[_current.questions[i].id],
                                  onSelect: (id) => setState(
                                    () => _answers[_current.questions[i].id] = id,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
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
                        child: SecondaryButton(label: 'Kembali', onPressed: _prev),
                      ),
                      SizedBox(width: context.dp(9)),
                      Expanded(
                        child: PrimaryButton(
                          label: _step == _total - 1 ? 'Lihat Hasil' : 'Lanjut',
                          height: 50,
                          onPressed: _next,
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

class _QuestionBlock extends StatelessWidget {
  const _QuestionBlock({
    required this.question,
    required this.selected,
    required this.onSelect,
  });

  final QuizQuestion question;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: context.dp(22)),
          child: SizedBox(
            width: context.dp(320),
            child: Text(
              question.title,
              style: AppText.inter(
                context,
                24,
                weight: FontWeight.w800,
                height: 29.5 / 24,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ),
        SizedBox(height: context.dp(8.3)),
        Padding(
          padding: EdgeInsets.only(left: context.dp(22), right: context.dp(24)),
          child: Text(
            question.subtitle,
            style: AppText.inter(context, 12, color: AppColors.muted, height: 16 / 12),
          ),
        ),
        SizedBox(height: context.dp(11)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.dp(18)),
          child: Wrap(
            spacing: context.dp(9),
            runSpacing: context.dp(9),
            children: [
              for (final o in question.options)
                _OptionChip(
                  label: o.label,
                  selected: o.id == selected,
                  onTap: () => onSelect(o.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.dp(18));
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: context.dp(36),
        padding: EdgeInsets.symmetric(horizontal: context.dp(24)),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: r,
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3.5)],
        ),
        child: Text(
          label,
          style: AppText.inter(
            context,
            12,
            weight: FontWeight.w500,
            color: selected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
