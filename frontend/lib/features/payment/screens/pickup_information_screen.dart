import 'package:flutter/material.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/screens/adoption_certificate_screen.dart';
import '../../profile/widgets/settings_widgets.dart';
import '../widgets/pay_widgets.dart';

/// Pickup Information: tampil setelah pembayaran Paid. Hewan diambil di
/// klinik/vet mitra yang ditentukan shelter/rescuer (adopter tidak memilih).
/// Setelah admin mengonfirmasi serah terima, pengajuan Completed dan hewan
/// Adopted, lalu sertifikat adopsi tersedia.
class PickupInformationScreen extends StatelessWidget {
  const PickupInformationScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  static Future<void> open(BuildContext context, Pet pet, AdoptionApplication application) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PickupInformationScreen(pet: pet, application: application)),
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final clinic = application.clinic ?? PetRecords.clinicFor(pet);
    final done = application.isCompleted;

    Widget infoLine(IconData icon, String text) => Padding(
          padding: EdgeInsets.only(top: d(8)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: d(16), color: kPayBrown),
              SizedBox(width: d(10)),
              Expanded(child: Text(text, style: AppText.inter(context, 12, height: 1.4))),
            ],
          ),
        );

    Widget check(String text) => Padding(
          padding: EdgeInsets.only(bottom: d(8)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline_rounded, size: d(16), color: kPayBrown),
              SizedBox(width: d(10)),
              Expanded(child: Text(text, style: AppText.inter(context, 11.5, height: 1.4))),
            ],
          ),
        );

    return PayScaffold(
      title: 'Pickup Information',
      bottom: done
          ? PayButton(
              label: 'View adoption certificate',
              onTap: () => AdoptionCertificateScreen.open(context, pet, application),
            )
          : PayButton(
              label: 'Contact shelter to schedule',
              // TODO(API): buka WhatsApp shelter dengan template pesan.
              onTap: () => pawSnack(context, 'WhatsApp will open here once the shelter number is connected.'),
            ),
      children: [
        Padding(padding: EdgeInsets.only(left: d(19.5)), child: PetMiniCard(pet: pet)),
        SizedBox(height: d(14)),
        PayCard(
          color: done ? const Color(0xFFF1F6EE) : const Color(0xFFF8F1EA),
          borderColor: done ? const Color(0xFFD3E3CB) : const Color(0xFFEBDED0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                done ? 'Handover completed' : 'Ready for pickup',
                style: AppText.inter(
                  context,
                  13.5,
                  weight: FontWeight.w700,
                  color: done ? const Color(0xFF3F6B34) : kPayBrown,
                  height: 1.3,
                ),
              ),
              SizedBox(height: d(5)),
              Text(
                done
                    ? '${pet.name} is now officially adopted. Your adoption certificate is ready.'
                    : 'Your payment is confirmed. Coordinate the schedule with ${pet.shelter}, then go to the '
                        'clinic below. ${pet.name} is handed over after a check there.',
                style: AppText.inter(context, 11.5, color: done ? const Color(0xFF55704D) : kPayGray, height: 1.45),
              ),
            ],
          ),
        ),
        SizedBox(height: d(12)),
        PayCard(
          padding: EdgeInsets.fromLTRB(d(16), d(6), d(16), d(6)),
          child: PayRow(label: 'Adoption code', value: application.pickupCode, copy: true, big: true, last: true),
        ),
        SizedBox(height: d(12)),
        PayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Partner clinic', style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.3)),
              SizedBox(height: d(8)),
              Text(clinic.name, style: AppText.inter(context, 14, weight: FontWeight.w700, color: kPayBrown, height: 1.3)),
              infoLine(Icons.location_on_outlined, clinic.address),
              infoLine(Icons.phone_outlined, clinic.phone),
              infoLine(Icons.schedule_rounded, clinic.hours),
              infoLine(
                Icons.event_available_outlined,
                'Pickup schedule: to be coordinated with ${pet.shelter} and the clinic.',
              ),
            ],
          ),
        ),
        SizedBox(height: d(12)),
        PayCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Before you go', style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.3)),
              SizedBox(height: d(10)),
              check('Show your adoption code and a valid ID.'),
              check('Bring a carrier (cats) or a leash and collar (dogs).'),
              check('Prepare a quiet, safe space at home for the first days.'),
            ],
          ),
        ),
        SizedBox(height: d(14)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: d(24)),
          child: Text(
            'Pickup is only done at the clinic chosen by the shelter/rescuer. ${pet.name} is marked as adopted '
            'after the handover is confirmed.',
            style: AppText.inter(context, 10.5, color: kPayGray, height: 1.4),
          ),
        ),
      ],
    );
  }
}
