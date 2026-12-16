import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/api/api_exception.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/data/adoption_service.dart';
import '../../profile/widgets/settings_widgets.dart';
import '../widgets/pay_widgets.dart';

/// Upload Payment Proof: pilih foto/screenshot bukti transfer lalu kirim.
/// Pop dengan `true` bila bukti terkirim. Status baru Awaiting Confirmation;
/// admin yang memutuskan Paid.
class UploadProofScreen extends StatefulWidget {
  const UploadProofScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  static Future<bool?> open(BuildContext context, Pet pet, AdoptionApplication application) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => UploadProofScreen(pet: pet, application: application)),
    );
  }

  @override
  State<UploadProofScreen> createState() => _UploadProofScreenState();
}

class _UploadProofScreenState extends State<UploadProofScreen> {
  static const int _maxBytes = 5 * 1024 * 1024;

  Uint8List? _bytes;
  String _name = 'transfer-proof.jpg';
  String? _error;
  bool _sending = false;

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > _maxBytes) {
        setState(() => _error = 'This image is larger than 5 MB. Please choose a smaller one.');
        return;
      }
      setState(() {
        _bytes = bytes;
        _name = file.name;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'The image could not be opened. Allow camera or photo access in your device settings.');
      }
    }
  }

  void _chooseSource() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: kPayBrown),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: kPayBrown),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _send() async {
    final a = widget.application;
    if (_bytes == null) {
      setState(() => _error = 'Please add your transfer proof first.');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await AdoptionService.uploadProof(a, _bytes!, _name);
      if (!mounted) return;
      pawSnack(context, 'Proof sent. An admin will validate your transfer.');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      // Server menolak (mis. kode kedaluwarsa, berkas bukan gambar, > 5 MB).
      await AdoptionService.refresh(a);
      if (!mounted) return;
      if (a.status == ApplicationStatus.cancelled) {
        pawSnack(context, 'The payment code has expired, so the application was cancelled.');
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final a = widget.application;
    final amount = PetRecords.rupiah(a.paymentAmount ?? PetRecords.costFor(widget.pet).total);

    return PayScaffold(
      title: 'Upload Proof',
      bottom: PayButton(label: _sending ? 'Sending...' : 'Send proof', onTap: _sending ? null : _send),
      children: [
        PayCard(
          padding: EdgeInsets.fromLTRB(d(16), d(6), d(16), d(6)),
          child: Column(
            children: [
              PayRow(label: 'Payment code', value: a.paymentCode ?? '-'),
              PayRow(label: 'Amount', value: amount, big: true, last: true),
            ],
          ),
        ),
        SizedBox(height: d(16)),
        Padding(
          padding: EdgeInsets.only(left: d(21)),
          child: Text('Transfer proof', style: AppText.inter(context, 13, weight: FontWeight.w600, height: 1.23)),
        ),
        SizedBox(height: d(10)),
        Padding(
          padding: EdgeInsets.only(left: d(20)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _chooseSource,
            child: CustomPaint(
              painter: _Dashed(radius: d(16), error: _error != null && _bytes == null),
              child: SizedBox(
                width: d(372),
                height: d(_bytes == null ? 150 : 260),
                child: _bytes == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file_rounded, color: kPayBrown, size: d(30)),
                          SizedBox(height: d(8)),
                          Text(
                            'Tap to add your transfer proof',
                            style: AppText.inter(context, 13, weight: FontWeight.w500, color: kPayBrown),
                          ),
                          SizedBox(height: d(4)),
                          Text(
                            'JPG or PNG, up to 5 MB',
                            style: AppText.inter(context, 11, color: kPayGray),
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
                                child: Image.memory(_bytes!, fit: BoxFit.contain),
                              ),
                            ),
                          ),
                          Positioned(
                            top: d(14),
                            right: d(14),
                            child: GestureDetector(
                              onTap: () => setState(() => _bytes = null),
                              child: Container(
                                width: d(26),
                                height: d(26),
                                decoration: const BoxDecoration(color: Color(0xCC000000), shape: BoxShape.circle),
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
        if (_error != null)
          Padding(
            padding: EdgeInsets.only(left: d(24), right: d(24), top: d(8)),
            child: Text(_error!, style: AppText.inter(context, 10.5, color: AppColors.error, height: 1.3)),
          ),
        SizedBox(height: d(16)),
        PayCard(
          color: AppColors.softBeige.withValues(alpha: 0.55),
          borderColor: const Color(0xFFE3D5C6),
          padding: EdgeInsets.all(d(14)),
          radius: 16,
          child: Text(
            'Make sure the amount, date and recipient are visible. Uploading a proof does not mean your payment '
            'is successful. An admin must validate it first. If it is rejected, you can upload again before '
            'the original deadline.',
            style: AppText.inter(context, 11.5, color: kPayBrown, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _Dashed extends CustomPainter {
  _Dashed({required this.radius, required this.error});

  final double radius;
  final bool error;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = error ? AppColors.error : const Color(0xFFD9B8A6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < m.length) {
        canvas.drawPath(m.extractPath(dist, dist + 5), paint);
        dist += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Dashed old) => old.radius != radius || old.error != error;
}
