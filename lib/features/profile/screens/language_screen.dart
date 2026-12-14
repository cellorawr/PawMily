import 'package:flutter/material.dart';

import '../../../core/data/user_store.dart';
import '../../../core/widgets/asset_icon.dart';
import '../widgets/settings_widgets.dart';

/// Pilih bahasa aplikasi. Pilihan tersimpan di [userStore].
/// TODO: terapkan terjemahan (l10n) setelah teks Indonesia tersedia.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const List<List<String>> _langs = [
    ['en', 'English', 'Default'],
    ['id', 'Bahasa Indonesia', 'Indonesian'],
  ];

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'Language',
      children: [
        const SectionLabel('App language'),
        ListenableBuilder(
          listenable: userStore,
          builder: (context, _) {
            return SettingsGroup(
              children: [
                for (final l in _langs)
                  SettingsRow(
                    title: l[1],
                    subtitle: l[2],
                    trailing: userStore.language == l[0]
                        ? const AssetIcon('pf_check', width: 18, height: 18, color: Color(0xFF866A5A))
                        : null,
                    onTap: () {
                      userStore.setLanguage(l[0]);
                      pawSnack(context, 'Language set to ${l[1]}');
                    },
                  ),
              ],
            );
          },
        ),
        const SettingsNote('More languages are coming soon. Some screens may stay in English for now.'),
      ],
    );
  }
}
