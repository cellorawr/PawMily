import '../../../core/widgets/paw_image.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/data/user_store.dart';
import '../../notification/data/notification_store.dart';
import '../../profile/widgets/settings_widgets.dart';
import '../data/adoption_application.dart';
import '../../../core/api/api_exception.dart';
import '../data/follow_up_report.dart';
import '../data/follow_up_service.dart';
import '../widgets/adoption_form_widgets.dart';

/// Follow-up report: laporan perkembangan hewan setelah adopsi.
/// Jadwal hari ke-7 / 30 / 90 adalah rancangan monitoring PawMily,
/// bukan standar medis.
class FollowUpReportScreen extends StatefulWidget {
  const FollowUpReportScreen({super.key, required this.pet, this.initialDay = 7});

  final Pet pet;
  final int initialDay;

  static Future<void> open(BuildContext context, Pet pet, {int day = 7}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FollowUpReportScreen(pet: pet, initialDay: day)),
    );
  }

  @override
  State<FollowUpReportScreen> createState() => _FollowUpReportScreenState();
}

class _FollowUpReportScreenState extends State<FollowUpReportScreen> {
  static const List<String> _conditions = ['Healthy', 'Needs attention', 'See a vet'];
  static const List<String> _signs = ['Eating well', 'Settling in'];
  static const Color _brown = Color(0xFF6D4C41);
  static const Color _gray = Color(0xFF7D7D7B);

  final TextEditingController _notes = TextEditingController();
  late int _day = widget.initialDay;
  int _condition = 0;
  final Set<int> _sign = {0};
  Uint8List? _photo;

  @override
  void initState() {
    super.initState();
    final app = FollowUpService.applicationFor(widget.pet.id);
    if (app != null) {
      FollowUpService.load(app).then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  bool get _sent => FollowUpReport.find(widget.pet.id, _day) != null;

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() => _photo = bytes);
    } catch (_) {
      if (mounted) pawSnack(context, 'Gallery could not be opened. Allow photo access in your device settings.');
    }
  }

  bool _sending = false;

  Future<void> _submit() async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    final app = FollowUpService.applicationFor(widget.pet.id);
    if (app == null) {
      pawSnack(context, 'Reports open after your adoption is completed.');
      return;
    }
    setState(() => _sending = true);
    try {
      await FollowUpService.submit(
        app: app,
        day: _day,
        condition: _conditions[_condition],
        signs: [for (final i in _sign) _signs[i]],
        notes: _notes.text.trim(),
        photo: _photo,
      );
      await NotificationStore.syncFromServer(); // pengingat dibuat server
      if (!mounted) return;
      pawSnack(context, 'Day-$_day report for ${widget.pet.name} sent to ${widget.pet.shelter}.');
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) pawSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final pet = widget.pet;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final sentChip = _sent;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                                    'Follow-up report',
                                    style: AppText.inter(context, 19.6, weight: FontWeight.w600, height: 1.3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: d(19.5)),
                          child: Container(
                            width: d(372),
                            height: d(66),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(d(18)),
                              border: Border.all(color: const Color(0xFFEAE5E2), width: 1),
                              boxShadow: const [
                                BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
                              ],
                            ),
                            child: Row(
                              children: [
                                SizedBox(width: d(11)),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(d(14)),
                                  child: Container(
                                    width: d(50),
                                    height: d(50),
                                    color: pet.heroColor,
                                    child: PawImage(pet.cardPhoto ?? pet.photo, fit: BoxFit.contain),
                                  ),
                                ),
                                SizedBox(width: d(11)),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pet.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.inter(context, 13, weight: FontWeight.w700, height: 1.3),
                                      ),
                                      SizedBox(height: d(2)),
                                      Text(
                                        'Day-$_day report',
                                        style: AppText.inter(context, 12, color: _gray, height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: d(20),
                                  padding: EdgeInsets.symmetric(horizontal: d(11)),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: sentChip ? const Color(0xFFDCE9D5) : const Color(0xFFE8EADD),
                                    borderRadius: BorderRadius.circular(d(10)),
                                  ),
                                  child: Text(
                                    sentChip ? 'Sent' : 'Pending',
                                    style: AppText.inter(
                                      context,
                                      10,
                                      weight: FontWeight.w500,
                                      color: sentChip ? const Color(0xFF3F6B34) : const Color(0xFF595C47),
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                                SizedBox(width: d(12)),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: d(20)),
                        FormBlock(
                          label: 'Report schedule (monitoring plan)',
                          child: FormChoiceChips(
                            options: [for (final x in FollowUpReport.days) 'Day $x'],
                            selected: FollowUpReport.days.indexOf(_day),
                            onSelect: (i) => setState(() => _day = FollowUpReport.days[i]),
                          ),
                        ),
                        FormBlock(
                          label: 'Health condition',
                          child: FormChoiceChips(
                            options: _conditions,
                            selected: _condition,
                            onSelect: (i) => setState(() => _condition = i),
                          ),
                        ),
                        if (_condition == 2)
                          Padding(
                            padding: EdgeInsets.only(left: d(21), right: d(21), bottom: d(10)),
                            child: Text(
                              'Please visit a vet as soon as you can. This report does not replace a check-up.',
                              style: AppText.inter(context, 11, color: AppColors.error, height: 1.35),
                            ),
                          ),
                        FormBlock(
                          label: 'Appetite & adjustment',
                          child: Padding(
                            padding: EdgeInsets.only(left: d(20), right: d(20)),
                            child: Wrap(
                              spacing: d(8),
                              runSpacing: d(8),
                              children: [
                                for (var i = 0; i < _signs.length; i++)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() => _sign.contains(i) ? _sign.remove(i) : _sign.add(i)),
                                    child: Container(
                                      height: d(40),
                                      padding: EdgeInsets.symmetric(horizontal: d(18)),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _sign.contains(i) ? AppColors.primary : Colors.white,
                                        borderRadius: BorderRadius.circular(d(20)),
                                        border: Border.all(
                                          color: _sign.contains(i) ? AppColors.primary : const Color(0xFFECECEC),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        _signs[i],
                                        style: AppText.inter(
                                          context,
                                          13,
                                          weight: _sign.contains(i) ? FontWeight.w600 : FontWeight.w400,
                                          color: _sign.contains(i) ? Colors.white : AppColors.ink,
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        FormBlock(
                          label: 'Behavior changes & challenges',
                          child: FormTextBox(
                            controller: _notes,
                            hint: 'Tell us how ${pet.name} is doing...',
                            maxLines: 4,
                            height: 72,
                            type: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                          ),
                        ),
                        FormBlock(
                          label: 'Progress photo',
                          child: Padding(
                            padding: EdgeInsets.only(left: d(20)),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _pickPhoto,
                              child: CustomPaint(
                                painter: _DashedBorderPainter(radius: d(16)),
                                child: SizedBox(
                                  width: d(372),
                                  height: d(_photo == null ? 70 : 150),
                                  child: _photo == null
                                      ? Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.photo_camera_outlined, color: _brown, size: d(20)),
                                            SizedBox(width: d(8)),
                                            Text(
                                              'Upload photo',
                                              style: AppText.inter(context, 13, weight: FontWeight.w500, color: _brown),
                                            ),
                                          ],
                                        )
                                      : Stack(
                                          children: [
                                            Positioned.fill(
                                              child: Padding(
                                                padding: EdgeInsets.all(d(8)),
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(d(10)),
                                                  child: Image.memory(_photo!, fit: BoxFit.cover),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: d(14),
                                              right: d(14),
                                              child: GestureDetector(
                                                onTap: () => setState(() => _photo = null),
                                                child: Container(
                                                  width: d(26),
                                                  height: d(26),
                                                  decoration: const BoxDecoration(
                                                    color: Color(0xCC000000),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Icon(Icons.close, color: Colors.white, size: d(15)),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: d(20)),
                          child: Container(
                            width: d(372),
                            padding: EdgeInsets.fromLTRB(d(14), d(14), d(14), d(14)),
                            decoration: BoxDecoration(
                              color: AppColors.softBeige.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(d(16)),
                              border: Border.all(color: const Color(0xFFE3D5C6), width: 1),
                            ),
                            child: Text(
                              'This schedule is a PawMily monitoring plan, not a medical standard. '
                              'Reports do not replace a veterinary check-up.',
                              style: AppText.inter(context, 11.5, color: _brown, height: 1.4),
                            ),
                          ),
                        ),
                        SizedBox(height: d(110) + bottomInset),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: d(21),
              right: d(21),
              bottom: d(33) + bottomInset,
              height: d(49),
              child: Material(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(d(16)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(d(16)),
                  onTap: _sending ? null : _submit,
                  child: Center(
                    child: Text(
                      _sending ? 'Sending...' : (_sent ? 'Update report' : 'Submit report'),
                      style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.radius});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9B8A6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        canvas.drawPath(metric.extractPath(dist, dist + 5), paint);
        dist += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => oldDelegate.radius != radius;
}
