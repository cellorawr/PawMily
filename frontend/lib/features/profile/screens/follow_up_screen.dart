import 'package:flutter/material.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/data/adoption_service.dart';
import '../../adoption/data/follow_up_service.dart';
import '../../adoption/data/follow_up_report.dart';
import '../../adoption/screens/follow_up_report_screen.dart';
import '../widgets/settings_widgets.dart';

/// Pengaturan follow-up setelah adopsi: pengingat check-in, frekuensi, dan
/// berbagi foto perkembangan ke shelter.
class FollowUpScreen extends StatefulWidget {
  const FollowUpScreen({super.key});

  @override
  State<FollowUpScreen> createState() => _FollowUpScreenState();
}

class _FollowUpScreenState extends State<FollowUpScreen> {
  @override
  void initState() {
    super.initState();
    AdoptionService.loadAll().then((_) => FollowUpService.loadAll()).then((_) {
      if (mounted) setState(() {});
    });
  }


  static const List<List<String>> _freq = [
    ['weekly', 'Weekly'],
    ['biweekly', 'Every 2 weeks'],
    ['monthly', 'Monthly'],
  ];

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  Future<void> _open(Pet pet, int day) async {
    await FollowUpReportScreen.open(context, pet, day: day);
    if (mounted) setState(() {});
  }

  /// Daftar laporan: satu tombol "Add report" per hewan yang sudah diadopsi,
  /// lalu laporan yang sudah dikirim. Form bisa diisi kapan saja.
  List<Widget> _reports(BuildContext context) {
    final rows = <Widget>[];
    for (final a in AdoptionApplication.history) {
      final pet = PetData.byId(a.petId);
      if (pet == null || !a.isCompleted) continue;
      final next = FollowUpReport.nextDay(pet.id);
      rows.add(SettingsRow(
        icon: 'pf_checklist',
        title: 'Add report • ${pet.name}',
        subtitle: next == null ? 'All scheduled reports sent' : 'Next: Day-$next report',
        showChevron: true,
        onTap: () => _open(pet, next ?? FollowUpReport.days.last),
      ));
    }
    for (final r in FollowUpReport.all) {
      final pet = PetData.byId(r.petId);
      if (pet == null) continue;
      final t = r.submittedAt;
      rows.add(SettingsRow(
        icon: 'pf_check',
        title: 'Day-${r.day} report • ${pet.name}',
        subtitle: 'Sent ${t.day} ${_months[t.month - 1]} ${t.year}',
        showChevron: true,
        onTap: () => _open(pet, r.day),
      ));
    }
    if (rows.isEmpty) {
      rows.add(const SettingsRow(
        icon: 'pf_folder',
        title: 'No adopted pets yet',
        subtitle: 'You can add reports after your adoption is completed',
      ));
    }
    return rows;
  }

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
        const SectionLabel('Reports'),
        SettingsGroup(children: _reports(context)),
      ],
    );
  }
}
