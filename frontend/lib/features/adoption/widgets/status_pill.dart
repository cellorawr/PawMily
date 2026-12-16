import 'package:flutter/material.dart';

import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../data/adoption_application.dart';

/// Warna pil status untuk tahap aplikasi saat ini.
({Color bg, Color fg}) applicationStageColors(AdoptionApplication a) {
  const green = (bg: Color(0xFFDCE9D5), fg: Color(0xFF3F6B34));
  const red = (bg: Color(0xFFF6E4E1), fg: Color(0xFFB5524A));
  const olive = (bg: Color(0xFFE8EADD), fg: Color(0xFF595C47));
  const sand = (bg: Color(0xFFF1E3CF), fg: Color(0xFF6D4C41));
  const gray = (bg: Color(0xFFEDEDEB), fg: Color(0xFF6B6B68));
  switch (a.status) {
    case ApplicationStatus.underReview:
      return olive;
    case ApplicationStatus.rejected:
      return red;
    case ApplicationStatus.cancelled:
      return gray;
    case ApplicationStatus.completed:
      return green;
    case ApplicationStatus.approved:
      switch (a.payment) {
        case PaymentStatus.proofRejected:
          return red;
        case PaymentStatus.paid:
          return green;
        case PaymentStatus.awaitingConfirmation:
          return olive;
        default:
          return sand;
      }
  }
}

/// Pil status aplikasi dengan warna yang sama di tracking, riwayat, dan detail.
class ApplicationStatusPill extends StatelessWidget {
  const ApplicationStatusPill({super.key, required this.application, this.fontSize = 9, this.height = 15});

  final AdoptionApplication application;
  final double fontSize;
  final double height;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final c = applicationStageColors(application);
    return Container(
      height: d(height),
      padding: EdgeInsets.symmetric(horizontal: d(12)),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(d(height / 2))),
      child: Text(
        application.statusLabel,
        style: AppText.inter(context, fontSize, weight: FontWeight.w500, color: c.fg, height: 1.1),
      ),
    );
  }
}
