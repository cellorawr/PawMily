import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/auth_service.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pawmily_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../shell/screens/main_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const String routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  // Blueprint 7.3: checkbox komitmen tidak boleh otomatis tercentang.
  bool _committed = false;
  bool _commitmentError = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    if ((v ?? '').trim().isEmpty) return 'Nama lengkap wajib diisi';
    return null;
  }

  String? _validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
    return ok ? null : 'Format email tidak valid';
  }

  String? _validatePhone(String? v) {
    final value = (v ?? '').trim().replaceAll(RegExp(r'[\s-]'), '');
    if (value.isEmpty) return 'Nomor telepon wajib diisi';
    final ok = RegExp(r'^(\+62|62|0)8[0-9]{7,12}$').hasMatch(value);
    return ok ? null : 'Nomor telepon tidak valid (contoh: 08123456789)';
  }

  String? _validatePassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Password wajib diisi';
    if (value.length < 8) return 'Password minimal 8 karakter';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password harus mengandung huruf dan angka';
    }
    return null;
  }

  String? _validateConfirm(String? v) {
    if ((v ?? '').isEmpty) return 'Konfirmasi password wajib diisi';
    if (v != _passwordCtrl.text) return 'Konfirmasi password tidak sama';
    return null;
  }

  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _commitmentError = !_committed);
    if (!formOk || !_committed) return;
    setState(() => _busy = true);
    try {
      await AuthService.register(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        phone: _phoneCtrl.text,
        password: _passwordCtrl.text,
        confirmation: _confirmCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(MainShell.routeName, (_) => false);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(e.field('email') != null ? 'Email ini sudah terdaftar.' : e.message),
        ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    Widget fieldPadding(Widget child) => Padding(
          padding: EdgeInsets.symmetric(horizontal: context.dp(18)),
          child: child,
        );
    // Jarak antar grup field: pitch 90 dp (label 16.9 + 10 + field 53 + 10.1).
    final gap = SizedBox(height: context.dp(10.1));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: context.dp(61)),
                Padding(
                  padding: EdgeInsets.only(left: context.dp(18)),
                  child: const PawBackButton(),
                ),
                SizedBox(height: context.dp(21.2)),
                Padding(
                  padding: EdgeInsets.only(left: context.dp(16)),
                  child: Text(
                    'Daftar Sebagai Adopter',
                    style: AppText.h2(context),
                  ),
                ),
                SizedBox(height: context.dp(10.8)),
                Padding(
                  padding: EdgeInsets.only(left: context.dp(17)),
                  child: Text(
                    'Data ini dipakai untuk pengajuan adopsi.',
                    style: AppText.subtitle(context, size: 12),
                  ),
                ),
                SizedBox(height: context.dp(18)),
                fieldPadding(
                  PawMilyTextField(
                    label: 'Nama lengkap',
                    hint: 'Masukkan nama lengkap',
                    icon: Icons.person_outline,
                    controller: _nameCtrl,
                    validator: _validateName,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                  ),
                ),
                gap,
                fieldPadding(
                  PawMilyTextField(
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
                gap,
                fieldPadding(
                  PawMilyTextField(
                    label: 'Nomor telepon',
                    hint: 'Masukkan nomor telepon',
                    icon: Icons.phone_outlined,
                    controller: _phoneCtrl,
                    validator: _validatePhone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                  ),
                ),
                gap,
                fieldPadding(
                  PawMilyTextField(
                    label: 'Password',
                    hint: 'Masukkan password',
                    icon: Icons.lock_outline,
                    controller: _passwordCtrl,
                    validator: _validatePassword,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                ),
                gap,
                fieldPadding(
                  PawMilyTextField(
                    label: 'Konfirmasi password',
                    hint: 'Masukkan kembali password',
                    icon: Icons.lock_outline,
                    controller: _confirmCtrl,
                    validator: _validateConfirm,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    autofillHints: const [AutofillHints.newPassword],
                  ),
                ),
                SizedBox(height: context.dp(20.8)),
                Padding(
                  padding: EdgeInsets.only(
                    left: context.dp(23),
                    right: context.dp(21),
                  ),
                  child: _CommitmentRow(
                    checked: _committed,
                    showError: _commitmentError,
                    onChanged: (v) => setState(() {
                      _committed = v;
                      if (v) _commitmentError = false;
                    }),
                  ),
                ),
                SizedBox(height: context.dp(29.2)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.dp(17)),
                  child: PrimaryButton(
                    label: _busy ? 'Memproses...' : 'Daftar',
                    onPressed: _busy ? null : _submit,
                  ),
                ),
                SizedBox(height: context.dp(24) + bottomInset),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Checkbox komitmen adopsi (20x20, radius 4) + teks 12 dp.
class _CommitmentRow extends StatelessWidget {
  const _CommitmentRow({
    required this.checked,
    required this.showError,
    required this.onChanged,
  });

  final bool checked;
  final bool showError;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final boxBorder = showError ? AppColors.error : AppColors.subtitle;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!checked),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: context.dp(4.2)),
                child: Container(
                  width: context.dp(20),
                  height: context.dp(20),
                  decoration: BoxDecoration(
                    color: checked ? AppColors.primary : AppColors.white,
                    borderRadius: BorderRadius.circular(context.dp(4)),
                    border: checked
                        ? null
                        : Border.all(color: boxBorder, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: checked
                      ? Icon(
                          Icons.check_rounded,
                          size: context.dp(16),
                          color: AppColors.white,
                        )
                      : null,
                ),
              ),
              SizedBox(width: context.dp(8)),
              Expanded(
                child: Text(
                  'Saya berkomitmen merawat hewan seumur hidupnya, tidak '
                  'menelantarkan, dan tidak memperjualbelikannya',
                  style: AppText.inter(
                    context,
                    12,
                    color: AppColors.muted,
                    height: 17 / 12,
                  ),
                ),
              ),
            ],
          ),
          if (showError)
            Padding(
              padding: EdgeInsets.only(top: context.dp(6), left: context.dp(28)),
              child: Text(
                'Kamu perlu menyetujui komitmen adopsi',
                style: AppText.error(context),
              ),
            ),
        ],
      ),
    );
  }
}
