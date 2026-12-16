import 'package:flutter/material.dart';

import '../../../core/data/user_store.dart';
import '../widgets/settings_widgets.dart';

/// Pengaturan notifikasi. Switch utama mematikan semua jenis notifikasi push.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'Notifications',
      children: [
        const SectionLabel('General'),
        const SettingsGroup(
          children: [
            SettingsSwitchRow(
              prefKey: 'push',
              icon: 'pf_bell',
              title: 'Push notifications',
              subtitle: 'Allow PawMily to send you notifications',
            ),
          ],
        ),
        const SectionLabel('Activity'),
        ListenableBuilder(
          listenable: userStore,
          builder: (context, _) {
            final on = userStore.isOn('push');
            return SettingsGroup(
              children: [
                SettingsSwitchRow(
                  prefKey: 'adoption',
                  title: 'Adoption updates',
                  subtitle: 'Status changes on your applications',
                  enabled: on,
                ),
                SettingsSwitchRow(
                  prefKey: 'matches',
                  title: 'New pet matches',
                  subtitle: 'Pets that fit your Find My Match result',
                  enabled: on,
                ),
                SettingsSwitchRow(
                  prefKey: 'articles',
                  title: 'Article picks',
                  subtitle: 'Tips and stories chosen for you',
                  enabled: on,
                ),
                SettingsSwitchRow(
                  prefKey: 'followup',
                  title: 'Follow-up reminders',
                  subtitle: 'Check-ins after you bring a pet home',
                  enabled: on,
                ),
              ],
            );
          },
        ),
        const SectionLabel('Other'),
        const SettingsGroup(
          children: [
            SettingsSwitchRow(
              prefKey: 'email',
              title: 'Email updates',
              subtitle: 'Get a summary by email',
            ),
            SettingsSwitchRow(
              prefKey: 'sound',
              title: 'Sound',
              subtitle: 'Play a sound for notifications',
            ),
          ],
        ),
        const SettingsNote('You can also manage notification permission in your device settings.'),
      ],
    );
  }
}
