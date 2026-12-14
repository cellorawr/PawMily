import 'package:flutter/material.dart';

import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../widgets/settings_widgets.dart';

/// Pengaturan follow-up setelah adopsi: pengingat check-in, frekuensi, dan
/// berbagi foto perkembangan ke shelter.
class FollowUpScreen extends StatelessWidget {
  const FollowUpScreen({super.key});

  static const List<List<String>> _freq = [
    ['weekly', 'Weekly'],
    ['biweekly', 'Every 2 weeks'],
    ['monthly', 'Monthly'],
  ];

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return SettingsPage(
      title: 'Follow-up',
      children: [
        SizedBox(height: d(4)),
        InfoCard(
          child: Text(
            'After adoption, shelters check in to make sure your pet is settling in. '
            'Choose how you want to hear about those check-ins.',
            style: AppText.inter(context, 12.5, color: const Color(0xFF6B5A50), height: 1.45),
          ),
        ),
        const SectionLabel('Reminders'),
        const SettingsGroup(
          children: [
            SettingsSwitchRow(
              prefKey: 'followupReminders',
              icon: 'pf_bell',
              title: 'Check-in reminders',
              subtitle: 'Remind me to send updates to the shelter',
            ),
            SettingsSwitchRow(
              prefKey: 'sharePhotos',
              icon: 'pf_gallery',
              title: 'Share photo updates',
              subtitle: 'Let shelters see photos you send',
            ),
          ],
        ),
        const SectionLabel('How often'),
        ListenableBuilder(
          listenable: userStore,
          builder: (context, _) {
            final enabled = userStore.isOn('followupReminders');
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: d(21)),
              child: Opacity(
                opacity: enabled ? 1 : 0.45,
                child: Wrap(
                  spacing: d(10),
                  runSpacing: d(10),
                  children: [
                    for (final f in _freq)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: enabled ? () => userStore.setFollowUpEvery(f[0]) : null,
                        child: Container(
                          height: d(40),
                          padding: EdgeInsets.symmetric(horizontal: d(18)),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: userStore.followUpEvery == f[0] ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(d(20)),
                            border: Border.all(
                              color: userStore.followUpEvery == f[0] ? AppColors.primary : kRowDivider,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            f[1],
                            style: AppText.inter(
                              context,
                              13,
                              weight: FontWeight.w600,
                              color: userStore.followUpEvery == f[0] ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SectionLabel('Upcoming'),
        const SettingsGroup(
          children: [
            SettingsRow(
              icon: 'pf_folder',
              title: 'No follow-ups scheduled',
              subtitle: 'They appear after your adoption is approved',
            ),
          ],
        ),
      ],
    );
  }
}
