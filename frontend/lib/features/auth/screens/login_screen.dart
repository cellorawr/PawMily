import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/pawmily_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../shell/screens/main_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _resetInfo =
      'Reset password mandiri belum tersedia di versi. Hubungi admin PawMily '
      'resmi untuk bantuan.';

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
    return ok ? null : 'Format email tidak valid';
  }

  String? _validatePassword(String? v) {
    if ((v ?? '').isEmpty) return 'Password wajib diisi';
    return null;
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await AuthService.login(email: _emailCtrl.text, password: _passwordCtrl.text);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(MainShell.routeName, (_) => false);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.status == 401 ? 'Email atau password salah.' : e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final footerBottom = math.max(context.dp(33.4), bottomInset + context.dp(8));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: context.dp(66)),
                    // Logo PawMily.
                    Padding(
                      padding: EdgeInsets.only(left: context.dp(17)),
                      child: Image.asset(
                        'assets/images/logo_pawmily.png',
                        width: context.dp(119),
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(height: context.dp(25.7)),
                    Padding(
                      padding: EdgeInsets.only(left: context.dp(17)),
                      child: Text(
                        'Selamat Datang Kembali',
                        style: AppText.h1(context),
                      ),
                    ),
                    SizedBox(height: context.dp(8.4)),
                    Padding(
                      padding: EdgeInsets.only(left: context.dp(19)),
                      child: Text(
                        'Masuk untuk melanjutkan pencarian sahabat barumu.',
                        style: AppText.subtitle(context),
                      ),
                    ),
                    SizedBox(height: context.dp(17.5)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.dp(18)),
                      child: PawMilyTextField(
                        label: 'Email',
                        hint: 'Masukkan alamat email',
                        icon: Icons.mail_outline,
                        controller: _emailCtrl,
                        validator: _validateEmail,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                      ),
                    ),
                    SizedBox(height: context.dp(22.4)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.dp(18)),
                      child: PawMilyTextField(
                        label: 'Password',
                        hint: 'Masukkan password',
                        icon: Icons.lock_outline,
                        controller: _passwordCtrl,
                        validator: _validatePassword,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        autofillHints: const [AutofillHints.password],
                      ),
                    ),
                    SizedBox(height: context.dp(5.6)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: context.dp(23)),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _showMessage(_resetInfo),
                          child: Text(
                            'Lupa password?',
                            style: AppText.inter(
                              context,
                              14,
                              weight: FontWeight.w600,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: context.dp(34.5)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.dp(17)),
                      child: PrimaryButton(
                        label: _busy ? 'Memproses...' : 'Masuk',
                        onPressed: _busy ? null : _submit,
                      ),
                    ),
                    SizedBox(height: context.dp(24)),
                    const _OrDivider(),
                    SizedBox(height: context.dp(23)),
                    Padding(
                      padding: EdgeInsets.only(
                        left: context.dp(16),
                        right: context.dp(17),
                      ),
                      child: _InfoBox(text: _resetInfo),
                    ),
                    const Spacer(),
                    Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context)
                            .pushReplacementNamed(RegisterScreen.routeName),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Belum punya akun? ',
                                style: AppText.inter(
                                  context,
                                  13,
                                  weight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                              TextSpan(
                                text: 'Daftar',
                                style: AppText.inter(
                                  context,
                                  13,
                                  weight: FontWeight.w600,
                                  color: AppColors.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: footerBottom),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Garis pemisah dengan teks "atau" (monospace, letter-spacing lebar).
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(height: 1, color: AppColors.divider);

    return SizedBox(
      height: context.dp(11),
      child: Padding(
        padding: EdgeInsets.only(left: context.dp(19), right: context.dp(21)),
        child: Row(
          children: [
            SizedBox(width: context.dp(164), child: line()),
            SizedBox(
              width: context.dp(66),
              child: Center(
                child: Text(
                  'atau',
                  style: AppText.inter(
                    context,
                    11,
                    color: AppColors.dividerText,
                    letterSpacing: 5,
                    family: 'monospace',
                  ),
                ),
              ),
            ),
            Expanded(child: line()),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: context.dp(65),
      padding: EdgeInsets.symmetric(horizontal: context.dp(11)),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: AppColors.softBeige,
        borderRadius: BorderRadius.circular(context.dp(14)),
      ),
      child: Text(
        text,
        style: AppText.inter(
          context,
          12,
          color: AppColors.muted,
          height: 16 / 12,
        ),
      ),
    );
  }
}
