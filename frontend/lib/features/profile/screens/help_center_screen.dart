import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/primary_button.dart';
import '../../adoption/widgets/adoption_form_widgets.dart';
import '../widgets/settings_widgets.dart';

/// Pusat bantuan: FAQ yang bisa dibuka-tutup, kontak, dan laporan masalah.
/// TODO: ganti kontak contoh dengan kontak resmi PawMily.
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static const String supportEmail = 'support@pawmily.app';
  static const String supportWhatsapp = '+62 812-0000-0000';

  static const List<List<String>> _faq = [
    [
      'How does Find My Match work?',
      'Answer a few quick questions about your home, routine, and what you’re looking for. '
          'PawMily then ranks pets by how well they fit and shows the traits that matter most to you.',
    ],
    [
      'How do I apply to adopt a pet?',
      'Open a pet’s page and tap Adopt Now. Fill in your details over four short steps, review '
          'your answers, and submit. You can follow the status in Adoption Tracking.',
    ],
    [
      'How long does the review take?',
      'Each shelter reviews applications on its own schedule. Most replies come within a few days, '
          'and you’ll get a notification whenever the status changes.',
    ],
    [
      'What is the care contribution?',
      'It is a separate contribution toward the pet’s care costs. It is only requested if your '
          'application is approved, and it never affects the review decision.',
    ],
    [
      'Can I cancel an application?',
      'Yes. Contact the shelter or our support team before the final decision and we will help '
          'you withdraw the application.',
    ],
    [
      'How do I change my account details?',
      'Go to Profile > Manage Profile to update your photo, name, username, email, or phone. '
          'Use Password & Security to change your password.',
    ],
  ];

  Future<void> _copy(BuildContext context, String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) pawSnack(context, message);
  }

  Future<void> _report(BuildContext context) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(context.dp(24)))),
      builder: (_) => const _ReportSheet(),
    );
    if (sent == true && context.mounted) {
      pawSnack(context, 'Thanks! Your report was sent.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'Help Center',
      children: [
        const SectionLabel('Frequently asked questions'),
        SettingsGroup(
          children: [for (final f in _faq) _FaqTile(question: f[0], answer: f[1])],
        ),
        const SectionLabel('Contact us'),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: 'pf_mail',
              title: 'Email support',
              subtitle: supportEmail,
              onTap: () => _copy(context, supportEmail, 'Email address copied'),
            ),
            SettingsRow(
              icon: 'pf_help',
              title: 'WhatsApp',
              subtitle: supportWhatsapp,
              onTap: () => _copy(context, supportWhatsapp, 'WhatsApp number copied'),
            ),
            SettingsRow(
              icon: 'pf_doc',
              title: 'Report a problem',
              subtitle: 'Tell us what went wrong',
              showChevron: true,
              onTap: () => _report(context),
            ),
          ],
        ),
        const SettingsNote('Our team usually replies within one business day.'),
      ],
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      child: Padding(
        padding: EdgeInsets.fromLTRB(d(18), d(14), d(16), d(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.question,
                    style: AppText.inter(context, 13.8, weight: FontWeight.w500, height: 1.25),
                  ),
                ),
                SizedBox(width: d(10)),
                AnimatedRotation(
                  turns: _open ? 0.25 : 0,
                  duration: const Duration(milliseconds: 160),
                  child: AssetIcon('pf_chevron', width: 14, height: 14, color: kIconGray),
                ),
              ],
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 160),
              crossFadeState: _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: EdgeInsets.only(top: d(8), right: d(14)),
                child: Text(
                  widget.answer,
                  style: AppText.inter(context, 12.5, color: AppColors.muted, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet();

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (_text.text.trim().length < 10) {
      setState(() => _error = 'Please describe the problem (at least 10 characters)');
      return;
    }
    // TODO(API): kirim laporan ke backend / email support.
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(d(24), 0, d(24), d(12)),
              child: Text('Report a problem', style: AppText.inter(context, 17, weight: FontWeight.w700)),
            ),
            FormTextBox(
              controller: _text,
              hint: 'Describe what happened…',
              x: 21,
              width: 370,
              maxLines: 5,
              height: 130,
              error: _error,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            if (_error != null) FormError(_error!, x: 33),
            SizedBox(height: d(16)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: d(21)),
              child: PrimaryButton(label: 'Send report', height: 49, onPressed: _send),
            ),
            SizedBox(height: d(16)),
          ],
        ),
      ),
    );
  }
}
