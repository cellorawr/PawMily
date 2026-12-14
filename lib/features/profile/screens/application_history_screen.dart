import 'package:flutter/material.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/screens/adoption_tracking_screen.dart';
import '../widgets/settings_widgets.dart';

/// Semua aplikasi adopsi yang pernah dikirim. Ketuk untuk melihat tracking.
/// TODO(API): ambil riwayat dari backend (sekarang hanya sesi ini).
class ApplicationHistoryScreen extends StatefulWidget {
  const ApplicationHistoryScreen({super.key});

  @override
  State<ApplicationHistoryScreen> createState() => _ApplicationHistoryScreenState();
}

class _ApplicationHistoryScreenState extends State<ApplicationHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final items = <MapEntry<AdoptionApplication, Pet>>[
      for (final a in AdoptionApplication.history)
        if (PetData.byId(a.petId) != null) MapEntry(a, PetData.byId(a.petId)!),
    ];
    return SettingsPage(
      title: 'Application History',
      children: [
        if (items.isEmpty)
          const EmptyState(
            icon: 'pf_clock',
            title: 'No applications yet',
            message: 'When you apply to adopt a pet, your application and its status will show up here.',
          )
        else ...[
          Padding(
            padding: EdgeInsets.only(left: d(24), bottom: d(12)),
            child: Text(
              '${items.length} ${items.length == 1 ? 'application' : 'applications'}',
              style: AppText.inter(context, 12.5, color: kSectionGray),
            ),
          ),
          for (final e in items) ...[
            _ApplicationCard(application: e.key, pet: e.value, onReturn: () => setState(() {})),
            SizedBox(height: d(12)),
          ],
        ],
      ],
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application, required this.pet, required this.onReturn});

  final AdoptionApplication application;
  final Pet pet;
  final VoidCallback onReturn;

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
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: '/adoption-tracking'),
                builder: (_) => AdoptionTrackingScreen(pet: pet, application: application, popToHome: false),
              ),
            ).then((_) => onReturn());
          },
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
                        '${application.reference}  •  ${application.fullDate}',
                        style: AppText.inter(context, 11.5, color: AppColors.muted, height: 1.2),
                      ),
                      SizedBox(height: d(6)),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: d(9), vertical: d(2.5)),
                        decoration: BoxDecoration(
                          color: application.isApproved
                              ? const Color(0xFFDCE9D5)
                              : (application.isRejected ? const Color(0xFFF6E4E1) : const Color(0xFFEBDED0)),
                          borderRadius: BorderRadius.circular(d(8)),
                        ),
                        child: Text(
                          application.statusLabel,
                          style: AppText.inter(
                            context,
                            9,
                            weight: FontWeight.w600,
                            color: application.isApproved
                                ? const Color(0xFF3F6B34)
                                : (application.isRejected ? const Color(0xFFB5524A) : kBrown),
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
