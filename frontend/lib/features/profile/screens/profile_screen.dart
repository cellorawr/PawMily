import 'package:flutter/material.dart';

import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../widgets/settings_widgets.dart';
import 'about_screen.dart';
import 'adoption_history_screen.dart';
import 'application_history_screen.dart';
import 'follow_up_screen.dart';
import 'help_center_screen.dart';
import 'language_screen.dart';
import 'manage_profile_screen.dart';
import 'notifications_screen.dart';
import 'password_security_screen.dart';
import 'saved_pets_screen.dart';

/// Tab Profile: kartu pengguna + tiga kelompok menu (Account, Adoption
/// Activity, Support). Posisi mengikuti desain Figma (frame 412 dp).
/// Foto dan nama sengaja kosong sampai user mengisinya di Manage Profile.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final inset = MediaQuery.viewPaddingOf(context).bottom;

    Widget label(String text, double capTop, double size) => Positioned(
          left: d(43),
          top: d(capTop - 0.1365 * size),
          child: Text(text, style: AppText.inter(context, size, color: kSectionGray, height: 1.0)),
        );

    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: SizedBox(
          height: d(900 + 28 + 70) + inset,
          child: Stack(
            children: [
              // Judul
              Positioned(
                top: d(72 - 0.1365 * 19.4),
                left: 0,
                right: 0,
                child: Text(
                  'Profile',
                  textAlign: TextAlign.center,
                  style: AppText.inter(context, 19.4, weight: FontWeight.w600, height: 1.0),
                ),
              ),
              // Kartu pengguna
              Positioned(
                top: d(129),
                left: d(38),
                width: d(338),
                height: d(84),
                child: ListenableBuilder(
                  listenable: userStore,
                  builder: (context, _) {
                    final hasName = userStore.hasName;
                    final hasEmail = userStore.email.isNotEmpty;
                    return GestureDetector(
                      onTap: () => _go(context, const ManageProfileScreen()),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(d(16)),
                          border: Border.all(color: const Color(0xFFE9E9E9), width: 1),
                          boxShadow: const [
                            BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
                          ],
                        ),
                        child: Stack(
                            children: [
                              Positioned(left: d(14), top: d(11), child: UserAvatar(size: 60)),
                              Positioned(
                                left: d(87.5),
                                top: d(156 - 129 - 0.1365 * 15.9) - d(1),
                                right: d(12),
                                child: Text(
                                  hasName ? userStore.name : 'Your name',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.inter(
                                    context,
                                    15.9,
                                    weight: FontWeight.w600,
                                    color: hasName ? AppColors.ink : const Color(0xFFB9B7B5),
                                    height: 1.0,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: d(87.5),
                                top: d(175.7 - 129) - d(1),
                                right: d(12),
                                child: Text(
                                  hasEmail ? userStore.email : 'Add your email',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.inter(
                                    context,
                                    11.8,
                                    color: hasEmail ? kSectionGray : const Color(0xFFB9B7B5),
                                    height: 1.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ),
                    );
                  },
                ),
              ),
              // Account
              label('Account', 245, 16.2),
              Positioned(
                top: d(271),
                left: 0,
                right: 0,
                child: SettingsGroup(
                  children: [
                    SettingsRow(
                      icon: 'pf_person',
                      title: 'Manage Profile',
                      onTap: () => _go(context, const ManageProfileScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_lock',
                      title: 'Password & Security',
                      onTap: () => _go(context, const PasswordSecurityScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_bell',
                      title: 'Notifications',
                      onTap: () => _go(context, const NotificationsScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_globe',
                      title: 'Language',
                      onTap: () => _go(context, const LanguageScreen()),
                    ),
                  ],
                ),
              ),
              // Adoption Activity
              label('Adoption Activity', 506, 16.3),
              Positioned(
                top: d(535),
                left: 0,
                right: 0,
                child: SettingsGroup(
                  children: [
                    SettingsRow(
                      icon: 'pf_heart',
                      title: 'Saved Pets',
                      onTap: () => _go(context, const SavedPetsScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_clock',
                      title: 'Application History',
                      onTap: () => _go(context, const ApplicationHistoryScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_checklist',
                      title: 'Adoption History',
                      onTap: () => _go(context, const AdoptionHistoryScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_folder',
                      title: 'Follow-up',
                      onTap: () => _go(context, const FollowUpScreen()),
                    ),
                  ],
                ),
              ),
              // Support
              label('Support', 770.5, 15.9),
              Positioned(
                top: d(799),
                left: 0,
                right: 0,
                child: SettingsGroup(
                  children: [
                    SettingsRow(
                      icon: 'pf_info',
                      title: 'About PawMily',
                      onTap: () => _go(context, const AboutScreen()),
                    ),
                    SettingsRow(
                      icon: 'pf_help',
                      title: 'Help Center',
                      onTap: () => _go(context, const HelpCenterScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
