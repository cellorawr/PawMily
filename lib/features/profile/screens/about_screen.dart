import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../widgets/settings_widgets.dart';

/// Tentang PawMily: logo, versi, deskripsi, dan tautan hukum.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String version = '1.0.0';

  void _legal(BuildContext context, String title, List<List<String>> sections) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LegalScreen(title: title, sections: sections)),
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return SettingsPage(
      title: 'About PawMily',
      children: [
        SizedBox(height: d(8)),
        Center(child: Image.asset('assets/images/logo_pawmily.png', width: d(180), fit: BoxFit.contain)),
        SizedBox(height: d(12)),
        Center(
          child: Text(
            'Find a Friend. Give Them a Home.',
            style: AppText.inter(context, 13, color: AppColors.muted),
          ),
        ),
        SizedBox(height: d(10)),
        Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: d(12), vertical: d(4)),
            decoration: BoxDecoration(
              color: const Color(0xFFF6EFEA),
              borderRadius: BorderRadius.circular(d(10)),
            ),
            child: Text(
              'Version $version',
              style: AppText.inter(context, 11, weight: FontWeight.w600, color: AppColors.primary),
            ),
          ),
        ),
        SizedBox(height: d(20)),
        InfoCard(
          child: Text(
            'PawMily connects people with shelters and rescuers so more pets find a loving home. '
            'Discover pets near you, take the Find My Match quiz, apply to adopt, and follow your '
            'application every step of the way.',
            style: AppText.inter(context, 12.5, color: const Color(0xFF6B5A50), height: 1.5),
          ),
        ),
        SizedBox(height: d(18)),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: 'pf_doc',
              title: 'Terms of Service',
              showChevron: true,
              onTap: () => _legal(context, 'Terms of Service', _terms),
            ),
            SettingsRow(
              icon: 'pf_shield',
              title: 'Privacy Policy',
              showChevron: true,
              onTap: () => _legal(context, 'Privacy Policy', _privacy),
            ),
            SettingsRow(
              icon: 'pf_info',
              title: 'Open-source licenses',
              showChevron: true,
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'PawMily',
                applicationVersion: version,
              ),
            ),
            SettingsRow(
              icon: 'pf_star',
              title: 'Rate PawMily',
              onTap: () => pawSnack(context, 'Thank you! Rating opens once PawMily is on the store.'),
            ),
          ],
        ),
        SizedBox(height: d(22)),
        Center(
          child: Text(
            'Made with love for every paw.',
            style: AppText.inter(context, 11.5, color: AppColors.softGray),
          ),
        ),
      ],
    );
  }

  // TODO: ganti dengan teks hukum final dari tim legal.
  static const List<List<String>> _terms = [
    [
      'Using PawMily',
      'PawMily helps you discover pets and apply to adopt them from partner shelters. '
          'By creating an account you agree to provide accurate information and to use the app '
          'respectfully and lawfully.',
    ],
    [
      'Adoption applications',
      'Submitting an application does not guarantee adoption. Each shelter reviews applications '
          'and makes the final decision, which may include an interview or home check.',
    ],
    [
      'Contributions',
      'Care contributions are separate from your application and are only requested when an '
          'application is approved. Details are shown before you confirm anything.',
    ],
    [
      'Your responsibilities',
      'Adopters agree to provide proper food, shelter, veterinary care, and a safe, loving home, '
          'and to take part in follow-up check-ins requested by the shelter.',
    ],
  ];

  static const List<List<String>> _privacy = [
    [
      'What we collect',
      'We collect the details you give us, such as your name, contact information, and the '
          'answers in your adoption application, plus basic app usage data to improve PawMily.',
    ],
    [
      'How we use it',
      'Your information is used to run your account, share applications with the shelter you '
          'choose, send updates you asked for, and keep the app safe.',
    ],
    [
      'Sharing',
      'We only share your application with the shelter you apply to. We do not sell your '
          'personal information.',
    ],
    [
      'Your choices',
      'You can update your profile, change notification settings, or delete your account at '
          'any time from Profile.',
    ],
  ];
}

/// Halaman teks hukum sederhana (judul bagian + paragraf).
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.title, required this.sections});

  final String title;
  final List<List<String>> sections;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return SettingsPage(
      title: title,
      children: [
        SizedBox(height: d(4)),
        for (final s in sections)
          Padding(
            padding: EdgeInsets.fromLTRB(d(24), 0, d(24), d(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s[0], style: AppText.inter(context, 14.5, weight: FontWeight.w600)),
                SizedBox(height: d(6)),
                Text(
                  s[1],
                  style: AppText.inter(context, 13, weight: FontWeight.w300, color: const Color(0xFF101010), height: 1.5),
                ),
              ],
            ),
          ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: d(24)),
          child: Text(
            'Last updated: December 2026',
            style: AppText.inter(context, 11, color: AppColors.softGray),
          ),
        ),
      ],
    );
  }
}
