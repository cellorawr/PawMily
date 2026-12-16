import 'package:flutter/material.dart';

import '../../../core/api/auth_service.dart';

import '../../../core/data/favorites_store.dart';
import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/primary_button.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/widgets/adoption_form_widgets.dart';
import '../../auth/screens/welcome_screen.dart';
import '../widgets/settings_widgets.dart';

/// Ganti password, pengaturan keamanan, keluar dari semua perangkat, dan
/// hapus akun.
class PasswordSecurityScreen extends StatefulWidget {
  const PasswordSecurityScreen({super.key});

  @override
  State<PasswordSecurityScreen> createState() => _PasswordSecurityScreenState();
}

class _PasswordSecurityScreenState extends State<PasswordSecurityScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final Map<String, bool> _visible = {'current': false, 'new': false, 'confirm': false};
  final Map<String, String> _errors = {};

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _update() {
    final errors = <String, String>{};
    final pw = _new.text;
    if (_current.text.isEmpty) errors['current'] = 'Enter your current password';
    if (pw.length < 8 || !RegExp(r'[A-Za-z]').hasMatch(pw) || !RegExp(r'\d').hasMatch(pw)) {
      errors['new'] = 'Use at least 8 characters with a letter and a number';
    } else if (pw == _current.text) {
      errors['new'] = 'New password must be different from the current one';
    }
    if (_confirm.text != pw) errors['confirm'] = 'Passwords do not match';
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
    });
    if (errors.isNotEmpty) return;
    // TODO(API): kirim ke endpoint ganti password.
    FocusScope.of(context).unfocus();
    _current.clear();
    _new.clear();
    _confirm.clear();
    pawSnack(context, 'Password updated');
  }

  Future<void> _logoutAll() async {
    final ok = await pawConfirm(
      context,
      title: 'Log out from all devices?',
      message: 'You will be signed out everywhere, including this device, and need to log in again.',
      confirmLabel: 'Log out',
    );
    if (!ok || !mounted) return;
    // Mencabut token perangkat ini; pencabutan semua perangkat menyusul di backend.
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(WelcomeScreen.routeName, (r) => false);
  }

  Future<void> _deleteAccount() async {
    final ok = await pawConfirm(
      context,
      title: 'Delete your account?',
      message: 'Your profile, saved pets and application history will be removed. '
          'This can’t be undone.',
      confirmLabel: 'Delete',
      danger: true,
    );
    if (!ok || !mounted) return;
    // TODO(API): hapus akun di backend.
    userStore.reset();
    favoritesStore.clear();
    AdoptionApplication.history.clear();
    Navigator.of(context).pushNamedAndRemoveUntil(WelcomeScreen.routeName, (r) => false);
  }

  Widget _pwField(String key, String label, String hint, TextEditingController c) {
    final shown = _visible[key]!;
    return FormBlock(
      label: label,
      labelX: 22,
      error: _errors[key],
      child: FormTextBox(
        controller: c,
        hint: hint,
        x: 21,
        width: 370,
        error: _errors[key],
        obscureText: !shown,
        textInputAction: TextInputAction.next,
        suffix: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _visible[key] = !shown),
          child: Padding(
            padding: EdgeInsets.only(left: context.dp(8)),
            child: AssetIcon('eye', width: 20, height: 20, color: shown ? AppColors.primary : kIconGray),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return SettingsPage(
      title: 'Password & Security',
      children: [
        const SectionLabel('Change password'),
        _pwField('current', 'Current password', 'Enter current password', _current),
        _pwField('new', 'New password', 'At least 8 characters', _new),
        _pwField('confirm', 'Confirm new password', 'Repeat new password', _confirm),
        Padding(
          padding: EdgeInsets.fromLTRB(d(21), d(4), d(21), 0),
          child: PrimaryButton(label: 'Update password', height: 49, onPressed: _update),
        ),
        const SectionLabel('Security'),
        const SettingsGroup(
          children: [
            SettingsSwitchRow(
              prefKey: 'biometric',
              icon: 'pf_device',
              title: 'Biometric login',
              subtitle: 'Use fingerprint or face to sign in',
            ),
            SettingsSwitchRow(
              prefKey: 'twoStep',
              icon: 'pf_shield',
              title: 'Two-step verification',
              subtitle: 'Ask for a code on new devices',
            ),
            SettingsSwitchRow(
              prefKey: 'loginAlerts',
              icon: 'pf_bell',
              title: 'Login alerts',
              subtitle: 'Tell me about new sign-ins',
            ),
          ],
        ),
        const SectionLabel('Account'),
        SettingsGroup(
          children: [
            SettingsRow(icon: 'pf_device', title: 'Log out from all devices', onTap: _logoutAll),
            SettingsRow(icon: 'pf_trash', title: 'Delete account', danger: true, onTap: _deleteAccount),
          ],
        ),
      ],
    );
  }
}
