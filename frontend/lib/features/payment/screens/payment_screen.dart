import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/data/pet.dart';
import '../../../core/data/pet_records.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../../adoption/data/adoption_application.dart';
import '../../adoption/data/adoption_service.dart';
import '../../shell/screens/main_shell.dart';
import '../widgets/pay_widgets.dart';
import 'pickup_information_screen.dart';
import 'upload_proof_screen.dart';

/// Payment: transfer manual kontribusi biaya setelah pengajuan Approved.
/// Kode unik 24 jam (waktu server). Upload bukti BUKAN berarti lunas:
/// admin harus memvalidasi dulu. PawMily tidak memproses pembayaran.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.pet, required this.application});

  final Pet pet;
  final AdoptionApplication application;

  static Future<void> open(BuildContext context, Pet pet, AdoptionApplication application) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PaymentScreen(pet: pet, application: application)),
    );
  }

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  Timer? _timer;

  AdoptionApplication get a => widget.application;
  Pet get pet => widget.pet;

  @override
  void initState() {
    super.initState();
    AdoptionService.refresh(a).then((_) {
      if (mounted) setState(() {});
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      a.refreshExpiry();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _countdown() {
    final t = a.timeLeft;
    return '${_two(t.inHours)} : ${_two(t.inMinutes % 60)} : ${_two(t.inSeconds % 60)}';
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _dateTime(DateTime? t) {
    if (t == null) return '-';
    return '${t.day} ${_months[t.month - 1]} ${t.year}, ${_two(t.hour)}:${_two(t.minute)}';
  }

  Future<void> _upload() async {
    final sent = await UploadProofScreen.open(context, pet, a);
    if (sent == true && mounted) setState(() {});
  }

  Widget _statusCard(BuildContext context) {
    double d(double v) => context.dp(v);
    Widget title(String t, Color c) => Text(t, style: AppText.inter(context, 13.5, weight: FontWeight.w700, color: c, height: 1.3));
    Widget body(String t, {Color color = kPayGray}) =>
        Text(t, style: AppText.inter(context, 11.5, color: color, height: 1.45));

    switch (a.payment) {
      case PaymentStatus.pending:
      case PaymentStatus.proofRejected:
        final rejected = a.payment == PaymentStatus.proofRejected;
        final low = a.timeLeft < const Duration(hours: 1);
        return PayCard(
          color: rejected ? const Color(0xFFFBF1EF) : const Color(0xFFF8F1EA),
          borderColor: rejected ? const Color(0xFFEBCBC6) : const Color(0xFFEBDED0),
          child: Column(
            children: [
              if (rejected) ...[
                Align(alignment: Alignment.centerLeft, child: title('Proof rejected', const Color(0xFFB5524A))),
                SizedBox(height: d(6)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: body(
                    '${a.proofRejectReason ?? 'The transfer could not be validated.'} '
                    'You can upload a new proof until the deadline below.',
                    color: const Color(0xFF7A4A44),
                  ),
                ),
                SizedBox(height: d(14)),
              ],
              Text('Pay within', style: AppText.inter(context, 11.5, color: kPayGray)),
              SizedBox(height: d(6)),
              Text(
                _countdown(),
                style: AppText.inter(
                  context,
                  30,
                  weight: FontWeight.w700,
                  color: low ? const Color(0xFFB5524A) : kPayBrown,
                  height: 1.1,
                ),
              ),
              SizedBox(height: d(6)),
              Text(
                'Deadline ${_dateTime(a.paymentDeadline)}',
                style: AppText.inter(context, 11, color: kPayGray),
              ),
            ],
          ),
        );
      case PaymentStatus.awaitingConfirmation:
        final proof = a.proofs.isNotEmpty ? a.proofs.last : null;
        return PayCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (proof != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(d(12)),
                  child: proof.hasImage
                      ? Image.memory(proof.bytes, width: d(64), height: d(64), fit: BoxFit.cover)
                      : Container(
                          width: d(64),
                          height: d(64),
                          color: const Color(0xFFF1E9E1),
                          child: const Icon(Icons.receipt_long_outlined, color: Color(0xFFB9A89A)),
                        ),
                ),
              if (proof != null) SizedBox(width: d(14)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title('Awaiting confirmation', kPayBrown),
                    SizedBox(height: d(5)),
                    body(
                      'Your proof was uploaded ${_dateTime(proof?.uploadedAt)}. An admin is checking the '
                      'transfer. Your application will not be cancelled while it is being checked.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      case PaymentStatus.paid:
        return PayCard(
          color: const Color(0xFFF1F6EE),
          borderColor: const Color(0xFFD3E3CB),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title('Payment confirmed', const Color(0xFF3F6B34)),
              SizedBox(height: d(5)),
              body(
                'An admin has confirmed your transfer. Next, collect ${pet.name} at the partner clinic.',
                color: const Color(0xFF55704D),
              ),
            ],
          ),
        );
      case PaymentStatus.expired:
        return PayCard(
          color: const Color(0xFFFBF1EF),
          borderColor: const Color(0xFFEBCBC6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title('Payment code expired', const Color(0xFFB5524A)),
              SizedBox(height: d(5)),
              body(
                'The 24-hour window ended without a proof to check, so this application was cancelled and '
                '${pet.name} is available again. This code cannot be used again.',
                color: const Color(0xFF7A4A44),
              ),
            ],
          ),
        );
      case PaymentStatus.none:
        return PayCard(
          child: body('No payment is needed yet. Payment opens after your application is approved.'),
        );
    }
  }

  Widget _steps(BuildContext context) {
    double d(double v) => context.dp(v);
    Widget step(int n, String text) => Padding(
          padding: EdgeInsets.only(bottom: d(10)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: d(22),
                height: d(22),
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Color(0xFFEBDED0), shape: BoxShape.circle),
                child: Text('$n', style: AppText.inter(context, 11, weight: FontWeight.w700, color: kPayBrown, height: 1.1)),
              ),
              SizedBox(width: d(10)),
              Expanded(child: Text(text, style: AppText.inter(context, 11.5, height: 1.4))),
            ],
          ),
        );
    return PayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How to pay', style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.3)),
          SizedBox(height: d(12)),
          step(1, 'Transfer the exact amount to the account above and keep your receipt.'),
          step(2, 'Upload a clear photo or screenshot of the transfer proof.'),
          Padding(
            padding: EdgeInsets.zero,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: d(22),
                  height: d(22),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: Color(0xFFEBDED0), shape: BoxShape.circle),
                  child: Text('3', style: AppText.inter(context, 11, weight: FontWeight.w700, color: kPayBrown, height: 1.1)),
                ),
                SizedBox(width: d(10)),
                Expanded(
                  child: Text(
                    'Wait for an admin to validate the transfer. Only then is it marked as paid.',
                    style: AppText.inter(context, 11.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final cost = PetRecords.costFor(pet);
    final account = a.account ?? PetRecords.accountFor(pet);
    final total = a.paymentAmount ?? cost.total;
    final amount = PetRecords.rupiah(total);
    final unpaid = a.payment == PaymentStatus.pending || a.payment == PaymentStatus.proofRejected;

    Widget? bottom;
    switch (a.payment) {
      case PaymentStatus.pending:
        bottom = PayButton(label: 'Upload transfer proof', onTap: _upload);
        break;
      case PaymentStatus.proofRejected:
        bottom = PayButton(label: 'Upload proof again', onTap: _upload);
        break;
      case PaymentStatus.awaitingConfirmation:
        bottom = const PayButton(label: 'Waiting for admin validation', onTap: null);
        break;
      case PaymentStatus.paid:
        bottom = PayButton(
          label: 'View pickup information',
          onTap: () => PickupInformationScreen.open(context, pet, a),
        );
        break;
      case PaymentStatus.expired:
        bottom = PayButton(
          label: 'Find other pets',
          onTap: () {
            MainShell.tab.value = 0;
            Navigator.of(context).popUntil(
              (route) => route.settings.name == MainShell.routeName || route.isFirst,
            );
          },
        );
        break;
      case PaymentStatus.none:
        bottom = null;
    }

    return PayScaffold(
      title: 'Payment',
      bottom: bottom,
      children: [
        Padding(padding: EdgeInsets.only(left: d(19.5)), child: PetMiniCard(pet: pet)),
        SizedBox(height: d(14)),
        _statusCard(context),
        SizedBox(height: d(12)),
        PayCard(
          padding: EdgeInsets.fromLTRB(d(16), d(14), d(16), d(4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Payment details', style: AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.3)),
              SizedBox(height: d(6)),
              PayRow(label: 'Payment code', value: a.paymentCode ?? '-', copy: a.paymentCode != null),
              PayRow(label: 'Pet', value: pet.name),
              PayRow(label: 'Amount', value: amount, big: true, copy: true, copyValue: total.toString()),
              PayRow(label: 'Bank', value: account.bank),
              PayRow(
                label: 'Account no.',
                value: account.number,
                copy: true,
                copyValue: account.number.replaceAll(' ', ''),
              ),
              PayRow(label: 'Recipient', value: account.holder, last: true),
            ],
          ),
        ),
        if (unpaid) ...[
          SizedBox(height: d(12)),
          _steps(context),
        ],
        SizedBox(height: d(14)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: d(24)),
          child: Text(
            'Transfer only to the account shown here, set by the shelter/rescuer. PawMily does not process '
            'payments. Uploading a proof does not mean the payment succeeded, and uploading again does not '
            'reset the deadline.',
            style: AppText.inter(context, 10.5, color: kPayGray, height: 1.4),
          ),
        ),
      ],
    );
  }
}
