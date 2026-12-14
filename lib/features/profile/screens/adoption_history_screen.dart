import 'package:flutter/material.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/screens/adoption_certificate_screen.dart';
import '../widgets/settings_widgets.dart';

/// Adopsi yang sudah disetujui shelter. Ketuk untuk membuka sertifikat adopsi.
/// Status "Adopted" baru dipakai setelah serah terima selesai (blueprint),
/// jadi di sini kartu berlabel "Approved".
/// TODO(API): ambil dari endpoint adopsi (status approved / completed).
class AdoptionHistoryScreen extends StatefulWidget {
  const AdoptionHistoryScreen({super.key});

  @override
  State<AdoptionHistoryScreen> createState() => _AdoptionHistoryScreenState();
}

class _AdoptionHistoryScreenState extends State<AdoptionHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final sent = AdoptionApplication.history.length;
    final approved = <MapEntry<AdoptionApplication, Pet>>[
      for (final a in AdoptionApplication.history)
        if (a.isApproved && PetData.byId(a.petId) != null) MapEntry(a, PetData.byId(a.petId)!),
    ];

    Widget stat(String value, String label) => Expanded(
          child: Column(
            children: [
              Text(value, style: AppText.inter(context, 22, weight: FontWeight.w700, color: kBrown, height: 1.1)),
              SizedBox(height: d(4)),
              Text(label, style: AppText.inter(context, 11.5, color: AppColors.muted)),
            ],
          ),
        );

    return SettingsPage(
      title: 'Adoption History',
      children: [
        SizedBox(height: d(4)),
        InfoCard(
          child: Row(
            children: [
              stat('$sent', 'Applications sent'),
              Container(width: 1, height: d(36), color: const Color(0xFFEBDED0)),
              stat('${approved.length}', 'Approved'),
            ],
          ),
        ),
        if (approved.isEmpty)
          const EmptyState(
            icon: 'pf_checklist',
            title: 'No adoptions yet',
            message: 'Once a shelter approves your application, your adoption certificate will be listed here.',
          )
        else ...[
          SizedBox(height: d(8)),
          for (final e in approved) ...[
            _ApprovedCard(
              application: e.key,
              pet: e.value,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(
                    builder: (_) => AdoptionCertificateScreen(pet: e.value, application: e.key),
                  ))
                  .then((_) => setState(() {})),
            ),
            SizedBox(height: d(12)),
          ],
        ],
      ],
    );
  }
}

class _ApprovedCard extends StatelessWidget {
  const _ApprovedCard({required this.application, required this.pet, required this.onTap});

  final AdoptionApplication application;
  final Pet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: d(21)),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(18)),
        child: InkWell(
          borderRadius: BorderRadius.circular(d(18)),
          onTap: onTap,
          child: Ink(
            height: d(80),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(d(18)),
              border: Border.all(color: const Color(0xFFEAE5E2), width: 1),
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1))],
            ),
            padding: EdgeInsets.symmetric(horizontal: d(12)),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(d(14)),
                  child: Container(
                    width: d(56),
                    height: d(56),
                    color: pet.heroColor,
                    child: Image.asset(pet.cardPhoto ?? pet.photo, fit: BoxFit.contain),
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
                        style: AppText.inter(context, 14, weight: FontWeight.w700, height: 1.2),
                      ),
                      SizedBox(height: d(3)),
                      Text(
                        'Approved ${application.decidedDate}',
                        style: AppText.inter(context, 11.5, color: AppColors.muted, height: 1.2),
                      ),
                      SizedBox(height: d(6)),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: d(9), vertical: d(2.5)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCE9D5),
                          borderRadius: BorderRadius.circular(d(8)),
                        ),
                        child: Text(
                          'View certificate',
                          style: AppText.inter(
                            context,
                            9,
                            weight: FontWeight.w600,
                            color: const Color(0xFF3F6B34),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AssetIcon('pf_chevron', width: 14, height: 14, color: kIconGray),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
