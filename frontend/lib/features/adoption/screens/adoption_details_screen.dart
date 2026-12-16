import '../../../core/widgets/paw_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../profile/widgets/settings_widgets.dart';
import '../../payment/screens/payment_screen.dart';
import '../../records/screens/adoption_cost_screen.dart';
import '../../../core/api/api_exception.dart';
import '../data/adoption_application.dart';
import '../data/adoption_service.dart';
import '../widgets/status_pill.dart';

/// Application details: ringkasan aplikasi yang sudah dikirim, status
/// pembayaran, status hewan, hubungi shelter, dan batalkan (hanya saat
/// Under review). Pop dengan hasil `true` bila aplikasi dibatalkan.
class AdoptionDetailsScreen extends StatelessWidget {
  const AdoptionDetailsScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  static const Color _border = Color(0xFFE9E4E1);
  static const Color _gray = Color(0xFF7D7D7B);
  static const Color _brown = Color(0xFF6D4C41);
  static const Color _olive = Color(0xFF595C47);

  BoxDecoration _card(BuildContext context, {double radius = 22, bool shadow = false}) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.dp(radius)),
        border: Border.all(color: _border, width: 1),
        boxShadow: shadow ? const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))] : null,
      );

  Future<void> _cancel(BuildContext context) async {
    final ok = await pawConfirm(
      context,
      title: 'Cancel application?',
      message: 'Your application for ${pet.name} will be withdrawn. You can apply again later.',
      confirmLabel: 'Cancel application',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    try {
      await AdoptionService.cancel(application);
    } on ApiException catch (e) {
      if (context.mounted) pawSnack(context, e.message);
      return;
    }
    if (!context.mounted) return;
    pawSnack(context, 'Application cancelled');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final groups = application.groups;
    String summary(ReviewGroup g) {
      final values = [
        for (final r in g.rows)
          if (r[1].trim().isNotEmpty && r[1] != '-') r[1],
      ];
      return values.take(2).join(' • ');
    }

    final status = application.status;
    String payChip = 'Not billed yet';
    Color payBg = const Color(0xFFE8EADD);
    Color payFg = _olive;
    String payText = 'The estimated contribution of ${pet.careCostLabel} is only early information. '
        'No payment is needed until the application is approved.';
    switch (status) {
      case ApplicationStatus.approved:
        switch (application.payment) {
          case PaymentStatus.awaitingConfirmation:
            payChip = 'Awaiting confirmation';
            payText = 'Your transfer proof is being checked by an admin. It is not marked as paid until confirmed.';
            break;
          case PaymentStatus.proofRejected:
            payChip = 'Proof rejected';
            payBg = const Color(0xFFF6E4E1);
            payFg = const Color(0xFFB5524A);
            payText = 'Your proof was rejected. Upload a new one before the original deadline.';
            break;
          case PaymentStatus.paid:
            payChip = 'Paid';
            payBg = const Color(0xFFDCE9D5);
            payFg = const Color(0xFF3F6B34);
            payText = 'An admin confirmed your transfer. Collect your pet at the partner clinic.';
            break;
          default:
            payChip = 'Awaiting payment';
            payBg = const Color(0xFFF1E3CF);
            payFg = _brown;
            payText = 'Your application is approved. Pay by manual transfer using your payment code within 24 hours.';
        }
        break;
      case ApplicationStatus.completed:
        payChip = 'Paid';
        payBg = const Color(0xFFDCE9D5);
        payFg = const Color(0xFF3F6B34);
        payText = 'Your contribution was confirmed and the adoption is complete.';
        break;
      case ApplicationStatus.rejected:
        payChip = 'Not required';
        payText = 'Your application was not approved, so no contribution is needed.';
        break;
      case ApplicationStatus.cancelled:
        payChip = 'Expired';
        payBg = const Color(0xFFEDEDEB);
        payFg = const Color(0xFF6B6B68);
        payText = 'The payment code expired and the application was cancelled.';
        break;
      case ApplicationStatus.underReview:
        break;
    }

    Widget petStatusChip() {
      final String label;
      final Color bg;
      final Color fg;
      if (application.isCompleted) {
        label = 'Adopted';
        bg = const Color(0xFFDCE9D5);
        fg = const Color(0xFF3F6B34);
      } else if (application.isApproved) {
        label = 'Reserved for you';
        bg = const Color(0xFFF1E3CF);
        fg = _brown;
      } else {
        label = 'Available';
        bg = const Color(0xFFE8EADD);
        fg = _olive;
      }
      return Container(
        height: d(24),
        padding: EdgeInsets.symmetric(horizontal: d(13)),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(d(12))),
        child: Text(label, style: AppText.inter(context, 10.5, weight: FontWeight.w500, color: fg, height: 1.1)),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: d(120),
                    child: Stack(
                      children: [
                        Positioned(left: d(24), top: d(57), child: const PawBackButton()),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: d(68),
                          child: Center(
                            child: Text(
                              'Application details',
                              style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Ringkasan hewan + status.
                  Padding(
                    padding: EdgeInsets.only(left: d(19.5)),
                    child: Container(
                      width: d(372),
                      height: d(86),
                      decoration: _card(context, radius: 18, shadow: true),
                      child: Row(
                        children: [
                          SizedBox(width: d(11)),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(d(14)),
                            child: Container(
                              width: d(60),
                              height: d(60),
                              color: pet.heroColor,
                              child: PawImage(pet.cardPhoto ?? pet.photo, fit: BoxFit.contain),
                            ),
                          ),
                          SizedBox(width: d(12)),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pet.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.inter(context, 15, weight: FontWeight.w700, height: 1.25),
                                ),
                                SizedBox(height: d(3)),
                                Text(
                                  '${application.reference} • ${application.fullDate}',
                                  style: AppText.inter(context, 11.5, color: _gray, height: 1.25),
                                ),
                                SizedBox(height: d(7)),
                                ApplicationStatusPill(application: application),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: d(14)),
                  // Ringkasan jawaban.
                  Padding(
                    padding: EdgeInsets.only(left: d(19.5)),
                    child: Container(
                      width: d(372),
                      padding: EdgeInsets.symmetric(horizontal: d(16)),
                      decoration: _card(context),
                      child: Column(
                        children: [
                          for (var i = 0; i < groups.length; i++)
                            Container(
                              padding: EdgeInsets.symmetric(vertical: d(14)),
                              decoration: BoxDecoration(
                                border: i == groups.length - 1
                                    ? null
                                    : const Border(bottom: BorderSide(color: Color(0xFFECECEC), width: 1)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          groups[i].title,
                                          style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.25),
                                        ),
                                        SizedBox(height: d(3)),
                                        Text(
                                          summary(groups[i]),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.inter(context, 12, color: _gray, height: 1.25),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AssetIcon('pf_check', width: 14, height: 14, color: _brown),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: d(12)),
                  // Status pembayaran.
                  Padding(
                    padding: EdgeInsets.only(left: d(19.5)),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => (application.isApproved || application.isCancelled)
                          ? PaymentScreen.open(context, pet, application)
                          : AdoptionCostScreen.open(context, pet, application: application),
                      child: Container(
                        width: d(372),
                        padding: EdgeInsets.fromLTRB(d(16), d(16), d(16), d(16)),
                        decoration: _card(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Payment status',
                                    style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.25),
                                  ),
                                ),
                                Container(
                                  height: d(24),
                                  padding: EdgeInsets.symmetric(horizontal: d(12)),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: payBg,
                                    borderRadius: BorderRadius.circular(d(12)),
                                  ),
                                  child: Text(
                                    payChip,
                                    style: AppText.inter(context, 10.5, weight: FontWeight.w500, color: payFg, height: 1.1),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: d(9)),
                            Text(payText, style: AppText.inter(context, 11.5, color: _gray, height: 1.4)),
                            SizedBox(height: d(8)),
                            Text(
                              (application.isApproved || application.isCancelled) ? 'View payment' : 'View breakdown',
                              style: AppText.inter(context, 11.5, weight: FontWeight.w600, color: _brown, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: d(12)),
                  // Status hewan.
                  Padding(
                    padding: EdgeInsets.only(left: d(19.5)),
                    child: Container(
                      width: d(372),
                      height: d(56),
                      padding: EdgeInsets.symmetric(horizontal: d(16)),
                      decoration: _card(context, radius: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Pet status',
                              style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.25),
                            ),
                          ),
                          petStatusChip(),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: d(16)),
                  Padding(
                    padding: EdgeInsets.only(left: d(21)),
                    child: SizedBox(
                      width: d(370),
                      height: d(49),
                      child: Material(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(d(16)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(d(16)),
                          // TODO(API): buka WhatsApp shelter dengan template pesan.
                          onTap: () => pawSnack(context, 'WhatsApp will open here once the shelter number is connected.'),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: d(18)),
                              SizedBox(width: d(8)),
                              Text(
                                'Contact shelter',
                                style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (status == ApplicationStatus.underReview) ...[
                    SizedBox(height: d(10)),
                    Padding(
                      padding: EdgeInsets.only(left: d(21)),
                      child: SizedBox(
                        width: d(370),
                        height: d(49),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFD9B5AE), width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(d(16))),
                          ),
                          onPressed: () => _cancel(context),
                          child: Text(
                            'Cancel application',
                            style: AppText.inter(context, 15, weight: FontWeight.w600, color: const Color(0xFFB5524A)),
                          ),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: d(16)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: d(24)),
                    child: Text(
                      'The final adoption decision is made by the shelter or rescuer.',
                      style: AppText.inter(context, 11, color: AppColors.muted, height: 1.4),
                    ),
                  ),
                  SizedBox(height: d(40) + bottomInset),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
