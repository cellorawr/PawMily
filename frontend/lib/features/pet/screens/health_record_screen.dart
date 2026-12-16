import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../records/screens/health_document_screen.dart';

/// Health record hewan. Dibuka dari "View health record" di detail hewan.
/// TODO(API): data di bawah masih contoh yang sama untuk semua hewan.
class HealthRecordScreen extends StatefulWidget {
  const HealthRecordScreen({super.key, required this.pet});

  final Pet pet;

  static Future<void> open(BuildContext context, Pet pet) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/health/${pet.id}'),
        builder: (_) => HealthRecordScreen(pet: pet),
      ),
    );
  }

  @override
  State<HealthRecordScreen> createState() => _HealthRecordScreenState();
}

class _Vaccine {
  const _Vaccine(this.title, this.subtitle, this.badge, this.by);

  final String title;
  final String subtitle;
  final String badge;
  final String by;
}

class _HealthRecordScreenState extends State<HealthRecordScreen> {
  static const List<String> _tabs = ['Vaccination', 'History', 'Care', 'Documents'];
  static const List<double> _tabWidths = [106, 78, 57, 95.5];

  List<_Vaccine> get _vaccines {
    final v = PetRecords.vaccineName(widget.pet);
    return [
    _Vaccine('$v vaccine • Dose 1', '12 Sep 2026 • Klinik Hewan Surabaya', 'Document verified', 'Dr. Anita'),
    _Vaccine('$v vaccine • Dose 2', '10 Oct 2026 • Klinik Hewan Surabaya', 'Document verified', 'Dr. Anita'),
    _Vaccine('Next schedule', 'Follows veterinarian assessment', 'Next schedule', 'Dec 2026'),
    ];
  }

  static const Color _line = Color(0xFFECECEC);
  static const Color _olive = Color(0xFF595C47);

  int _tab = 0;

  void _soon(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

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
                              'Health record',
                              style: AppText.inter(context, 18, weight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: d(19.5)),
                    child: PetMiniCard(pet: widget.pet),
                  ),
                  SizedBox(height: d(11.5)),
                  Padding(
                    padding: EdgeInsets.only(left: d(26)),
                    child: Row(
                      children: [
                        for (var i = 0; i < _tabs.length; i++) ...[
                          if (i > 0) SizedBox(width: d(8)),
                          _TabPill(
                            label: _tabs[i],
                            width: _tabWidths[i],
                            selected: i == _tab,
                            onTap: () => setState(() => _tab = i),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: d(11)),
                  if (_tab == 0) ...[
                    Padding(padding: EdgeInsets.only(left: d(21)), child: _banner(context)),
                    SizedBox(height: d(12)),
                    Padding(padding: EdgeInsets.only(left: d(19.5)), child: _vaccinationCard(context)),
                    SizedBox(height: d(16)),
                    Padding(padding: EdgeInsets.only(left: d(21)), child: _note(context)),
                    SizedBox(height: d(16)),
                  ] else if (_tab == 3) ...[
                    Padding(padding: EdgeInsets.only(left: d(19.5)), child: _documentsCard(context)),
                    SizedBox(height: d(16)),
                  ] else if (_tab != 2) ...[
                    Padding(
                      padding: EdgeInsets.only(left: d(19.5)),
                      child: _emptyCard(context, _tabs[_tab].toLowerCase()),
                    ),
                    SizedBox(height: d(16)),
                  ],
                  Padding(padding: EdgeInsets.only(left: d(20.5)), child: _careCard(context)),
                  SizedBox(height: d(40) + bottomInset),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(368),
      height: d(62),
      padding: EdgeInsets.only(left: d(14)),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0xFFE3EBD3),
        borderRadius: BorderRadius.circular(d(14)),
        border: Border.all(color: const Color(0xFFDDE5CC), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Adoption readiness assessment',
            style: AppText.inter(context, 12, weight: FontWeight.w600, color: _olive, height: 1.3),
          ),
          SizedBox(height: d(3)),
          Text(
            'Assessed as ready for adoption by Dr. Anita on 10 Oct 2026.',
            style: AppText.inter(context, 11, color: _olive, height: 1.3),
          ),
        ],
      ),
    );
  }

  Widget _vaccinationCard(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(372.5),
      height: d(196),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: _line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: d(35),
            child: Padding(
              padding: EdgeInsets.only(left: d(20)),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Vaccination record',
                  style: AppText.inter(context, 13, weight: FontWeight.w700, color: const Color(0xFF52524A)),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: d(20), right: d(15)),
            child: Container(height: 1, color: _line),
          ),
          for (var i = 0; i < _vaccines.length; i++)
            _VaccineRow(item: _vaccines[i], last: i == _vaccines.length - 1),
        ],
      ),
    );
  }

  Widget _note(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(368),
      height: d(57),
      padding: EdgeInsets.only(left: d(14)),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0xFFEBDED0),
        borderRadius: BorderRadius.circular(d(14)),
        border: Border.all(color: const Color(0xFFE3D5C6), width: 1),
      ),
      child: Text(
        '"Document verified" means the record has been checked by an admin.\n'
        'It does not guarantee a complete vaccine series or that the\n'
        'pet is disease-free.',
        style: AppText.inter(context, 10, color: const Color(0xFF6D4C41), height: 1.2),
      ),
    );
  }

  Widget _documentsCard(BuildContext context) {
    double d(double v) => context.dp(v);
    final docs = PetRecords.documentsFor(widget.pet);
    return Container(
      width: d(372.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: _line, width: 1),
      ),
      child: Column(
        children: [
          for (var i = 0; i < docs.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: d(18)),
                child: Container(height: 1, color: _line),
              ),
            InkWell(
              borderRadius: BorderRadius.circular(d(22)),
              onTap: () => HealthDocumentScreen.open(context, widget.pet, docs[i]),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: d(18), vertical: d(14)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(docs[i].name, style: AppText.inter(context, 13, weight: FontWeight.w700, height: 1.3)),
                          SizedBox(height: d(3)),
                          Text(
                            '${docs[i].issuedLabel} • ${docs[i].issuer}',
                            style: AppText.inter(context, 11, color: AppColors.muted, height: 1.3),
                          ),
                          SizedBox(height: d(6)),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: d(9), vertical: d(2.5)),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EADD),
                              borderRadius: BorderRadius.circular(d(8)),
                            ),
                            child: Text(
                              docs[i].status,
                              style: AppText.inter(context, 9, weight: FontWeight.w600, color: _olive, height: 1.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: const Color(0xFF9A9A98), size: d(22)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyCard(BuildContext context, String what) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(372.5),
      height: d(120),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: _line, width: 1),
      ),
      child: Text(
        'No $what records yet.',
        style: AppText.inter(context, 12, color: AppColors.muted),
      ),
    );
  }

  Widget _careCard(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(371.5),
      height: d(160),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: _line, width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(19.5),
            top: d(20),
            child: Text(
              'Care information',
              style: AppText.inter(context, 16, weight: FontWeight.w700, height: 1.25),
            ),
          ),
          Positioned(
            left: d(19.5),
            top: d(46),
            child: Container(
              width: d(83),
              height: d(21),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(d(10.5)),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
              child: Text(
                'Submitter note',
                style: AppText.inter(context, 10, weight: FontWeight.w500, color: Colors.white, height: 1.2),
              ),
            ),
          ),
          Positioned(
            left: d(108.5),
            top: d(51.5),
            child: Text(
              'Puppy food 3x daily. No known dietary restrictions.',
              style: AppText.inter(context, 10, color: AppColors.muted, height: 1.2),
            ),
          ),
          Positioned(
            left: d(19.5),
            right: d(18.5),
            top: d(86.5),
            height: 1,
            child: const ColoredBox(color: Color(0xFFE0E0E0)),
          ),
          Positioned(
            left: d(20.5),
            top: d(107.5),
            child: const AssetIcon('health_record', width: 19, height: 16),
          ),
          Positioned(
            left: d(49.5),
            top: d(107.5),
            child: Text(
              'View health record',
              style: AppText.inter(context, 12, weight: FontWeight.w600, height: 1.33),
            ),
          ),
          Positioned(
            left: d(49.5),
            top: d(125.5),
            child: Text(
              'Vaccination & medical history',
              style: AppText.inter(context, 12, color: AppColors.muted, height: 1.33),
            ),
          ),
          Positioned(
            right: d(18),
            top: d(118.5),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => HealthDocumentScreen.open(
                context,
                widget.pet,
                PetRecords.documentsFor(widget.pet).first,
              ),
              child: const AssetIcon('eye', width: 21, height: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({required this.label, required this.width, required this.selected, required this.onTap});

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: d(width),
        height: d(34),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(d(17)),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFEADDD5),
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x26000000), blurRadius: 3, offset: Offset(0, 1)),
          ],
        ),
        child: Text(
          label,
          style: AppText.inter(
            context,
            12,
            color: selected ? Colors.white : const Color(0xFF6D4C41),
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

class _VaccineRow extends StatelessWidget {
  const _VaccineRow({required this.item, required this.last});

  final _Vaccine item;
  final bool last;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final isSchedule = item.badge == 'Next schedule';
    return SizedBox(
      height: d(49),
      child: Stack(
        children: [
          Positioned(
            left: d(20),
            top: d(8),
            child: Text(
              item.title,
              style: AppText.inter(context, 12, weight: FontWeight.w600, height: 1.33),
            ),
          ),
          Positioned(
            left: d(20),
            top: d(26),
            child: Text(
              item.subtitle,
              style: AppText.inter(context, 12, color: AppColors.muted, height: 1.33),
            ),
          ),
          Positioned(
            right: d(15),
            top: d(8),
            child: Container(
              width: d(isSchedule ? 90.5 : 104.5),
              height: d(16.5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EADD),
                borderRadius: BorderRadius.circular(d(8.25)),
              ),
              child: Text(
                item.badge,
                style: AppText.inter(context, 10, color: const Color(0xFF595C47), height: 1.2),
              ),
            ),
          ),
          Positioned(
            right: d(15),
            top: d(30.5),
            child: Text(
              item.by,
              style: AppText.inter(context, 10, color: AppColors.muted, height: 1.2),
            ),
          ),
          if (!last)
            Positioned(
              left: d(20),
              right: d(15),
              bottom: 0,
              height: 1,
              child: const ColoredBox(color: Color(0xFFECECEC)),
            ),
        ],
      ),
    );
  }
}
