import 'package:flutter/material.dart';

import '../../../core/data/user_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/glyphs.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';

const Color kRowDivider = Color(0xFFECECEC);
const Color kIconGray = Color(0xFFBFBFBF);
const Color kSectionGray = Color(0xFF7D7D7B);
const Color kBrown = Color(0xFF6D4C41);

/// Snackbar singkat.
void pawSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Dialog konfirmasi bergaya PawMily. Mengembalikan true bila user menyetujui.
Future<bool> pawConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title, style: const TextStyle(fontFamily: 'Inter', fontSize: 17, fontWeight: FontWeight.w700)),
      content: Text(
        message,
        style: const TextStyle(fontFamily: 'Inter', fontSize: 13.5, height: 1.4, color: AppColors.muted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            confirmLabel,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              color: danger ? AppColors.error : AppColors.primary,
            ),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Avatar pengguna: foto bila ada, kalau tidak lingkaran kosong dengan ikon profil.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.size});

  /// Diameter dalam satuan desain.
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = context.dp(size);
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final photo = userStore.photo;
        if (photo != null) {
          return ClipOval(
            child: Image.memory(photo, width: s, height: s, fit: BoxFit.cover, gaplessPlayback: true),
          );
        }
        return Container(
          width: s,
          height: s,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Color(0xFFF1E7DF), shape: BoxShape.circle),
          child: ProfileGlyph(width: size * 0.42, color: AppColors.primary, stroke: 1.8),
        );
      },
    );
  }
}

/// Halaman pengaturan: tombol back + judul di tengah (sejajar judul Profile),
/// isi bisa di-scroll, dan area bawah opsional (mis. tombol Save).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children, this.bottom, this.action});

  final String title;
  final List<Widget> children;

  /// Widget tetap di bawah layar (mis. tombol Save).
  final Widget? bottom;

  /// Widget di kanan judul (mis. tombol teks).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
          Positioned.fill(
            child: Column(
        children: [
          SizedBox(
            height: d(124),
            child: Stack(
              children: [
                Positioned(left: d(24), top: d(57), child: const PawBackButton()),
                Positioned(
                  left: d(72),
                  right: d(72),
                  top: d(69.4),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.inter(context, 19.4, weight: FontWeight.w600, height: 1.0),
                  ),
                ),
                if (action != null) Positioned(right: d(22), top: d(66), child: action!),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...children,
                  SizedBox(height: d(24)),
                ],
              ),
            ),
          ),
          if (bottom != null)
            Padding(
              padding: EdgeInsets.fromLTRB(d(21), d(8), d(21), d(24) + inset),
              child: bottom,
            ),
        ],
      ),
          ),
        ],
      ),
    );
  }
}

/// Judul kelompok ("Account", "Adoption Activity", ...) di atas kartu.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(context.dp(43), context.dp(22), 0, context.dp(10)),
      child: Text(
        text,
        style: AppText.inter(context, 16, color: kSectionGray, height: 1.1),
      ),
    );
  }
}

/// Kartu putih border tipis berisi baris-baris dengan pemisah (x 21..391).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(
          Padding(
            padding: EdgeInsets.only(left: d(14), right: d(15)),
            child: Container(height: 1, color: kRowDivider),
          ),
        );
      }
      items.add(children[i]);
    }
    return Padding(
      padding: EdgeInsets.only(left: d(21), right: d(20)),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(d(16)),
          border: Border.all(color: kRowDivider, width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(d(15)),
          child: Column(children: items),
        ),
      ),
    );
  }
}

/// Satu baris pengaturan: ikon abu (opsional), judul, subjudul, widget kanan.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.danger = false,
    this.enabled = true,
    this.minHeight = 49.3,
  });

  final String title;
  final String? icon;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool danger;
  final bool enabled;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final titleColor = danger ? AppColors.error : AppColors.ink;
    final content = Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Container(
        constraints: BoxConstraints(minHeight: d(minHeight)),
        padding: EdgeInsets.only(
          left: d(icon != null ? 21 : 18),
          right: d(16),
          top: d(subtitle != null ? 10 : 0),
          bottom: d(subtitle != null ? 10 : 0),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              AssetIcon(icon!, width: 20, height: 20, color: danger ? AppColors.error : kIconGray),
              SizedBox(width: d(12)),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppText.inter(context, 13.8, weight: FontWeight.w500, color: titleColor, height: 1.2),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: d(3)),
                    Text(
                      subtitle!,
                      style: AppText.inter(context, 11, color: const Color(0xFF9A9A98), height: 1.3),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[SizedBox(width: d(10)), trailing!],
            if (showChevron) ...[
              SizedBox(width: d(8)),
              AssetIcon('pf_chevron', width: 14, height: 14, color: kIconGray),
            ],
          ],
        ),
      ),
    );
    if (onTap == null || !enabled) return content;
    return InkWell(onTap: onTap, child: content);
  }
}

/// Baris dengan switch di kanan. Tersimpan di [userStore] lewat [prefKey].
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.prefKey,
    required this.title,
    this.subtitle,
    this.icon,
    this.enabled = true,
    this.onChanged,
  });

  final String prefKey;
  final String title;
  final String? subtitle;
  final String? icon;
  final bool enabled;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: userStore,
      builder: (context, _) {
        final on = userStore.isOn(prefKey);
        void change(bool v) {
          userStore.setOn(prefKey, v);
          onChanged?.call(v);
        }

        return SettingsRow(
          title: title,
          subtitle: subtitle,
          icon: icon,
          enabled: enabled,
          onTap: () => change(!on),
          trailing: PawSwitch(value: on, onChanged: enabled ? change : null),
        );
      },
    );
  }
}

/// Switch kecil bergaya PawMily (taupe saat aktif).
class PawSwitch extends StatelessWidget {
  const PawSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: d(42),
        height: d(24),
        padding: EdgeInsets.all(d(2)),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? AppColors.primary : const Color(0xFFE2E2E2),
          borderRadius: BorderRadius.circular(d(12)),
        ),
        child: Container(
          width: d(20),
          height: d(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }
}

/// Keterangan kecil di bawah kelompok pengaturan.
class SettingsNote extends StatelessWidget {
  const SettingsNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(context.dp(26), context.dp(10), context.dp(26), 0),
      child: Text(
        text,
        style: AppText.inter(context, 11, color: const Color(0xFF9A9A98), height: 1.4),
      ),
    );
  }
}

/// Tampilan kosong: lingkaran ikon + judul + penjelasan.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  final String icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: d(40), vertical: d(60)),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: d(76),
              height: d(76),
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Color(0xFFF6EFEA), shape: BoxShape.circle),
              child: AssetIcon(icon, width: 32, height: 32, color: AppColors.primary),
            ),
            SizedBox(height: d(18)),
            Text(title, style: AppText.inter(context, 15, weight: FontWeight.w600)),
            SizedBox(height: d(6)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.inter(context, 12.5, color: AppColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu info beige di atas halaman (ringkasan / penjelasan).
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: d(21)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(d(16)),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF6F2),
          borderRadius: BorderRadius.circular(d(16)),
          border: Border.all(color: const Color(0xFFF0E6DD), width: 1),
        ),
        child: child,
      ),
    );
  }
}
