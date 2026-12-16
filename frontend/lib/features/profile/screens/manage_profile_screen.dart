import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/profile_service.dart';
import '../../../core/data/user_store.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pawmily_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../widgets/settings_widgets.dart';

enum _PhotoAction { camera, gallery, remove }

/// Edit profil (desain "Edit Profile"): header gradient coklat, foto bulat
/// dengan tombol kamera, lalu field nama, username, email, telepon, alamat.
/// Foto bisa dari kamera atau galeri.
class ManageProfileScreen extends StatefulWidget {
  const ManageProfileScreen({super.key});

  @override
  State<ManageProfileScreen> createState() => _ManageProfileScreenState();
}

class _ManageProfileScreenState extends State<ManageProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: userStore.name);
  late final TextEditingController _username = TextEditingController(text: userStore.username);
  late final TextEditingController _email = TextEditingController(text: userStore.email);
  late final TextEditingController _phone = TextEditingController(text: userStore.phone);
  late final TextEditingController _address = TextEditingController(text: userStore.address);

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    if ((v ?? '').trim().length < 2) return 'Nama lengkap wajib diisi';
    return null;
  }

  String? _validateUsername(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Username wajib diisi';
    if (!RegExp(r'^[a-zA-Z0-9._]{3,20}$').hasMatch(value)) {
      return 'Username 3–20 karakter: huruf, angka, titik, atau _';
    }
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
    if (value.isEmpty) return null; // opsional
    final ok = RegExp(r'^(\+62|62|0)8[0-9]{7,12}$').hasMatch(value);
    return ok ? null : 'Nomor telepon tidak valid (contoh: 08123456789)';
  }

  Future<void> _choosePhoto() async {
    FocusScope.of(context).unfocus();
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(context.dp(24)))),
      builder: (ctx) => _PhotoSheet(hasPhoto: userStore.hasPhoto),
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _PhotoAction.camera:
        await _pick(ImageSource.camera);
      case _PhotoAction.gallery:
        await _pick(ImageSource.gallery);
      case _PhotoAction.remove:
        try {
          await ProfileService.removePhoto();
          userStore.setPhoto(null);
          if (mounted) pawSnack(context, 'Foto profil dihapus');
        } on ApiException catch (e) {
          if (mounted) pawSnack(context, e.message);
        }
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await ProfileService.uploadPhoto(bytes, file.name);
      userStore.setPhoto(bytes);
      if (mounted) pawSnack(context, 'Foto profil diperbarui');
    } on ApiException catch (e) {
      if (mounted) pawSnack(context, e.message);
    } catch (_) {
      if (!mounted) return;
      pawSnack(
        context,
        source == ImageSource.camera
            ? 'Kamera tidak bisa dibuka. Izinkan akses kamera di pengaturan perangkat, atau pilih dari galeri.'
            : 'Galeri tidak bisa dibuka. Izinkan akses foto di pengaturan perangkat.',
      );
    }
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ProfileService.save(
        name: _name.text,
        username: _username.text,
        email: _email.text,
        phone: _phone.text,
        address: _address.text,
      );
      if (!mounted) return;
      pawSnack(context, 'Profil berhasil diperbarui');
      Navigator.of(context).maybePop();
    } on ApiException catch (e) {
      if (!mounted) return;
      final taken = e.field('username') != null ? 'Username sudah dipakai.' : null;
      pawSnack(context, taken ?? (e.field('email') != null ? 'Email sudah dipakai.' : e.message));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    final buttonBottom = math.max(d(33.4), inset + d(8));
    final gap = SizedBox(height: d(10.1));
    Widget pad(Widget c) => Padding(padding: EdgeInsets.symmetric(horizontal: d(18)), child: c);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(bottom: d(49 + 24 + 24) + buttonBottom),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: d(257),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                          Positioned(left: d(24), top: d(57), child: const PawBackButton()),
                          Positioned(
                            left: d(72),
                            right: d(72),
                            top: d(69.4),
                            child: Text(
                              'Manage Profile',
                              textAlign: TextAlign.center,
                              style: AppText.inter(context, 19.4, weight: FontWeight.w600, height: 1.0),
                            ),
                          ),
                          Positioned(
                            top: d(129),
                            left: 0,
                            right: 0,
                            child: Center(
                              child: GestureDetector(
                                onTap: _choosePhoto,
                                child: SizedBox(
                                  width: d(90),
                                  height: d(90),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      const UserAvatar(size: 90),
                                      Positioned(
                                        left: d(67.2),
                                        top: d(61.3),
                                        child: Container(
                                          width: d(31),
                                          height: d(31),
                                          padding: EdgeInsets.all(d(2.5)),
                                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                          child: Container(
                                            alignment: Alignment.center,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFE1D6CD),
                                              shape: BoxShape.circle,
                                            ),
                                            child: AssetIcon('pf_camera', width: 15, height: 15, color: kBrown),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    pad(PawMilyTextField(
                      label: 'Nama lengkap',
                      hint: 'Masukkan nama lengkap',
                      icon: Icons.person_outline,
                      controller: _name,
                      validator: _validateName,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                    )),
                    gap,
                    pad(PawMilyTextField(
                      label: 'Username',
                      hint: 'Masukkan username',
                      icon: Icons.alternate_email,
                      controller: _username,
                      validator: _validateUsername,
                      textInputAction: TextInputAction.next,
                    )),
                    gap,
                    pad(PawMilyTextField(
                      label: 'Email',
                      hint: 'Masukkan alamat email',
                      icon: Icons.mail_outline,
                      controller: _email,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    )),
                    gap,
                    pad(PawMilyTextField(
                      label: 'Nomor telepon',
                      hint: 'Masukkan nomor telepon',
                      icon: Icons.phone_outlined,
                      controller: _phone,
                      validator: _validatePhone,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                    )),
                    gap,
                    pad(PawMilyTextField(
                      label: 'Alamat tempat tinggal',
                      hint: 'Masukkan alamat tempat tinggal',
                      controller: _address,
                      maxLines: 4,
                      fieldHeight: 94,
                      keyboardType: TextInputType.multiline,
                    )),
                  ],
                ),
              ),
            ),
            Positioned(
              left: d(21),
              right: d(21),
              bottom: buttonBottom,
              child: PrimaryButton(label: _saving ? 'Menyimpan...' : 'Simpan perubahan', height: 49, onPressed: _saving ? null : _save),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    void pick(_PhotoAction a) => Navigator.of(context).pop(a);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: d(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(d(24), 0, d(24), d(8)),
              child: Text('Foto profil', style: AppText.inter(context, 17, weight: FontWeight.w700)),
            ),
            SettingsRow(
              icon: 'pf_camera',
              title: 'Ambil foto',
              subtitle: 'Gunakan kamera',
              minHeight: 56,
              onTap: () => pick(_PhotoAction.camera),
            ),
            SettingsRow(
              icon: 'pf_gallery',
              title: 'Pilih dari galeri',
              subtitle: 'Pakai foto yang sudah ada',
              minHeight: 56,
              onTap: () => pick(_PhotoAction.gallery),
            ),
            if (hasPhoto)
              SettingsRow(
                icon: 'pf_trash',
                title: 'Hapus foto saat ini',
                danger: true,
                minHeight: 56,
                onTap: () => pick(_PhotoAction.remove),
              ),
          ],
        ),
      ),
    );
  }
}
