import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../adoption/data/adoption_application.dart';
import 'health_document_screen.dart';

/// Cost Contribution: rincian biaya perawatan hewan + status pembayaran.
/// PawMily tidak memproses pembayaran: setelah Approved, user transfer manual
/// memakai kode unik dan admin yang memvalidasi.
class AdoptionCostScreen extends StatelessWidget {
  const AdoptionCostScreen({super.key, required this.pet, this.application});

  final Pet pet;

  /// Aplikasi milik user untuk hewan ini (bila ada); menentukan status tagihan.
  final AdoptionApplication? application;

  static void open(BuildContext context, Pet pet, {AdoptionApplication? application}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AdoptionCostScreen(pet: pet, application: application)),
    );
  }

  static const Color _olive = Color(0xFF595C47);
  static const Color _brown = Color(0xFF6D4C41);
  static const Color _gray = Color(0xFF8C8C8A);
  static const Color _border = Color(0xFFE6E6E6);
  static const Color _line = Color(0xFFE3E3E3);

  // Posisi blok item relatif terhadap atasnya (pusat teks, dp desain).
  static const double _titleBand = 44;
  static const double _totalBand = 61;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final cost = PetRecords.costFor(pet);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    var itemsHeight = 0.0;
    for (final i in cost.items) {
      itemsHeight += i.proofDocId != null ? 77.5 : 63;
    }
    final donationBand = cost.donation > 0 ? 46.0 : 0.0;
    final cardHeight = _titleBand + itemsHeight + donationBand + _totalBand;
    final cardTop = 206.0;
    final payTop = cardTop + cardHeight + 18;

    // Teks sejajar pada titik pusat (dp desain).
    Widget centered(BuildContext c, double cy, double size, Widget Function(double top) build) =>
        build(cy - size * 0.62);

    Widget line(double top) => Positioned(
          left: d(15.5),
          right: d(16.5),
          top: d(top),
          height: 1,
          child: const ColoredBox(color: _line),
        );

    final rows = <Widget>[];
    var y = _titleBand;
    for (final item in cost.items) {
      final proof = item.proofDocId != null;
      final h = proof ? 77.5 : 63.0;
      rows.add(line(y));
      rows.add(centered(context, y + 24, 11.9, (t) => Positioned(
            left: d(16.5),
            top: d(t),
            child: Text(item.name, style: AppText.inter(context, 11.9, weight: FontWeight.w600, height: 1.2)),
          )));
      rows.add(centered(context, y + 41, 11, (t) => Positioned(
            left: d(16.5),
            top: d(t),
            child: Text(item.dateLabel, style: AppText.inter(context, 11, color: _gray, height: 1.2)),
          )));
      if (proof) {
        rows.add(Positioned(
          left: d(16.5),
          top: d(y + 58 - 10.2 * 0.62 - 4),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final doc = PetRecords.docById(pet, item.proofDocId!);
              if (doc != null) HealthDocumentScreen.open(context, pet, doc);
            },
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: d(4), horizontal: d(0)),
              child: Text(
                'Proof available',
                style: AppText.inter(context, 10.2, weight: FontWeight.w500, color: _brown, height: 1.2),
              ),
            ),
          ),
        ));
      }
      rows.add(Positioned(
        right: d(16),
        top: d(y + (proof ? 41 : 36) - 12.7 * 0.62),
        child: Text(
          PetRecords.rupiah(item.amount),
          style: AppText.inter(context, 12.7, weight: FontWeight.w700, height: 1.2),
        ),
      ));
      y += h;
    }

    if (cost.donation > 0) {
      rows.add(line(y));
      rows.add(Positioned(
        left: d(16.5),
        top: d(y + 23 - 11.9 * 0.62),
        child: Text('Special donation', style: AppText.inter(context, 11.9, weight: FontWeight.w600, height: 1.2)),
      ));
      rows.add(Positioned(
        right: d(16),
        top: d(y + 23 - 12.7 * 0.62),
        child: Text(
          '- ${PetRecords.rupiah(cost.donation)}',
          style: AppText.inter(context, 12.7, weight: FontWeight.w700, color: _olive, height: 1.2),
        ),
      ));
      y += donationBand;
    }

    rows.add(line(y));
    rows.add(Positioned(
      left: d(17.5),
      top: d(y + 30 - 16.3 * 0.62),
      child: Text('Total contribution', style: AppText.inter(context, 16.3, weight: FontWeight.w700, height: 1.2)),
    ));
    rows.add(Positioned(
      right: d(15.5),
      top: d(y + 30 - 20.2 * 0.62),
      child: Text(
        PetRecords.rupiah(cost.total),
        style: AppText.inter(context, 20.2, weight: FontWeight.w700, color: _brown, height: 1.2),
      ),
    ));

    final app = application;
    String chipText = 'Not billed yet';
    Color chipBg = const Color(0xFFE8EADD);
    Color chipFg = _olive;
    String body = 'No payment yet. After your application is approved you pay by manual transfer using a unique '
        'payment code. An admin then confirms the status.';
    if (app != null) {
      switch (app.status) {
        case ApplicationStatus.rejected:
          chipText = 'Not required';
          body = 'Your application was not approved, so no contribution is needed for this pet.';
          break;
        case ApplicationStatus.cancelled:
          chipText = 'Expired';
          chipBg = const Color(0xFFEDEDEB);
          chipFg = const Color(0xFF6B6B68);
          body = 'The payment code expired and the application was cancelled. No payment was recorded.';
          break;
        case ApplicationStatus.completed:
          chipText = 'Paid';
          chipBg = const Color(0xFFDCE9D5);
          chipFg = const Color(0xFF3F6B34);
          body = 'Your contribution was confirmed by an admin and the adoption is complete.';
          break;
        case ApplicationStatus.approved:
          switch (app.payment) {
            case PaymentStatus.awaitingConfirmation:
              chipText = 'Awaiting confirmation';
              body = 'Your transfer proof is being checked by an admin. It is not marked as paid until confirmed.';
              break;
            case PaymentStatus.proofRejected:
              chipText = 'Proof rejected';
              chipBg = const Color(0xFFF6E4E1);
              chipFg = const Color(0xFFB5524A);
              body = 'Your proof was rejected. Upload a new one before the original deadline.';
              break;
            case PaymentStatus.paid:
              chipText = 'Paid';
              chipBg = const Color(0xFFDCE9D5);
              chipFg = const Color(0xFF3F6B34);
              body = 'An admin confirmed your transfer. Next, collect your pet at the partner clinic.';
              break;
            default:
              chipText = 'Awaiting payment';
              chipBg = const Color(0xFFF1E3CF);
              chipFg = _brown;
              body = 'Your application is approved. Pay this amount by manual transfer using your payment '
                  'code before the 24-hour deadline.';
          }
          break;
        case ApplicationStatus.underReview:
          break;
      }
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: SizedBox(
            height: d(payTop + 97 + 70) + bottomInset,
            child: Stack(
              children: [
                const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                Positioned(left: d(24), top: d(57), child: const PawBackButton()),
                Positioned(
                  left: 0,
                  right: 0,
                  top: d(68),
                  child: Center(
                    child: Text(
                      'Cost Contribution',
                      style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                    ),
                  ),
                ),
                Positioned(left: d(19.5), top: d(120), child: PetMiniCard(pet: pet)),
                Positioned(
                  left: d(19.5),
                  top: d(cardTop),
                  width: d(372),
                  height: d(cardHeight),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(d(20)),
                      border: Border.all(color: _border, width: 1),
                      boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: d(15.5),
                          top: d(23 - 14.2 * 0.62),
                          child: Text(
                            'Care cost breakdown',
                            style: AppText.inter(context, 14.2, weight: FontWeight.w700, height: 1.2),
                          ),
                        ),
                        ...rows,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: d(19.5),
                  top: d(payTop),
                  width: d(372),
                  height: d(97),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(d(20)),
                      border: Border.all(color: _border, width: 1),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: d(16),
                          top: d(23 - 13.7 * 0.62),
                          child: Text(
                            'Payment history',
                            style: AppText.inter(context, 13.7, weight: FontWeight.w700, height: 1.2),
                          ),
                        ),
                        Positioned(
                          right: d(13.5),
                          top: d(14),
                          child: Container(
                            height: d(18),
                            padding: EdgeInsets.symmetric(horizontal: d(10)),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(d(9))),
                            child: Text(
                              chipText,
                              style: AppText.inter(context, 8.9, weight: FontWeight.w500, color: chipFg, height: 1.1),
                            ),
                          ),
                        ),
                        Positioned(
                          left: d(15.5),
                          right: d(11),
                          top: d(40),
                          child: Text(
                            body,
                            style: AppText.inter(context, 10.9, color: _gray, height: 1.31),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: d(24),
                  right: d(24),
                  top: d(payTop + 97 + 14),
                  child: Text(
                    'Updated ${cost.updatedOn} • Based on actual care costs, not a purchase price. '
                    'Pets are never sold on PawMily.',
                    style: AppText.inter(context, 10.5, color: _gray, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
