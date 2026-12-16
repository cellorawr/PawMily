import '../../../core/widgets/paw_image.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/asset_icon.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../payment/screens/payment_screen.dart';
import '../../payment/screens/pickup_information_screen.dart';
import '../../shell/screens/main_shell.dart';
import '../data/adoption_application.dart';
import '../../notification/data/notification_store.dart';
import '../data/adoption_service.dart';
import '../widgets/status_pill.dart';
import 'adoption_certificate_screen.dart';
import 'adoption_details_screen.dart';
import 'adoption_rejected_screen.dart';

enum _Node { done, active, todo, failed }

class _Step {
  const _Step(this.title, this.subtitle, this.node);

  final String title;
  final String subtitle;
  final _Node node;
}

/// Adoption tracking: timeline status aplikasi (Submitted sampai Completed)
/// + status kontribusi biaya. Setelah Approved, timeline bertambah dengan
/// Payment, Pickup & handover, dan Completed (blueprint 4.10 dan 5.4).
class AdoptionTrackingScreen extends StatefulWidget {
  const AdoptionTrackingScreen({
    super.key,
    required this.pet,
    required this.application,
    this.popToHome = true,
  });

  final Pet pet;
  final AdoptionApplication application;

  /// true: tombol back kembali ke Home (setelah kirim aplikasi).
  /// false: back biasa (dibuka dari Application / Adoption History).
  final bool popToHome;

  @override
  State<AdoptionTrackingScreen> createState() => _AdoptionTrackingScreenState();
}

class _AdoptionTrackingScreenState extends State<AdoptionTrackingScreen> {
  Pet get pet => widget.pet;
  AdoptionApplication get application => widget.application;

  static const Color _done = Color(0xFF6D4C41);
  static const Color _active = Color(0xFF866A5A);
  static const Color _todo = Color(0xFFD9D9D9);
  static const Color _red = Color(0xFFB5524A);

  @override
  void initState() {
    super.initState();
    _reload();
    _poll = Timer.periodic(const Duration(seconds: 8), (_) => _reload());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  // --- navigasi ------------------------------------------------------------

  void _back(BuildContext context) {
    if (!widget.popToHome) {
      Navigator.of(context).pop();
      return;
    }
    _home(context);
  }

  void _home(BuildContext context) {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == MainShell.routeName || route.isFirst,
    );
  }

  Future<void> _push(Future<void> Function() open) async {
    await open();
    if (!mounted) return;
    application.refreshExpiry();
    setState(() {});
  }

  Future<void> _openDetails() async {
    final cancelled = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => AdoptionDetailsScreen(pet: pet, application: application)),
    );
    if (cancelled == true && mounted) {
      _back(context);
    } else if (mounted) {
      setState(() {});
    }
  }

  void _openPayment() => _push(() => PaymentScreen.open(context, pet, application));

  void _openPickup() => _push(() => PickupInformationScreen.open(context, pet, application));

  void _openCertificate() => _push(() async => AdoptionCertificateScreen.open(context, pet, application));

  void _openDecision() => _push(() async => AdoptionRejectedScreen.open(context, pet, application));

  // --- tahapan -------------------------------------------------------------

  List<_Step> _steps() {
    final a = application;
    final sent = 'Application sent • ${a.shortDate}';
    switch (a.status) {
      case ApplicationStatus.underReview:
        return [
          _Step('Submitted', sent, _Node.done),
          const _Step('Under review', 'Shelter or rescuer is reviewing your form', _Node.active),
          const _Step('Interview', 'If needed, via WhatsApp or phone call', _Node.todo),
          const _Step('Decision', 'Approved or rejected', _Node.todo),
        ];
      case ApplicationStatus.rejected:
        return [
          _Step('Submitted', sent, _Node.done),
          const _Step('Under review', 'Your form was reviewed', _Node.done),
          const _Step('Interview', 'If needed, via WhatsApp or phone call', _Node.todo),
          _Step('Decision', 'Not approved • ${a.decidedDate}', _Node.failed),
        ];
      case ApplicationStatus.cancelled:
        return [
          _Step('Submitted', sent, _Node.done),
          const _Step('Under review', 'Your form was reviewed', _Node.done),
          const _Step('Interview', 'Completed if needed', _Node.done),
          _Step('Approved', 'Approved • ${a.decidedDate}', _Node.done),
          const _Step('Payment', 'Code expired • application cancelled', _Node.failed),
        ];
      case ApplicationStatus.approved:
      case ApplicationStatus.completed:
        final completed = a.isCompleted;
        final paid = a.payment == PaymentStatus.paid || completed;
        String paySub;
        switch (a.payment) {
          case PaymentStatus.awaitingConfirmation:
            paySub = 'Proof sent • awaiting admin confirmation';
            break;
          case PaymentStatus.proofRejected:
            paySub = 'Proof rejected • upload again';
            break;
          case PaymentStatus.paid:
            paySub = 'Paid • confirmed by admin';
            break;
          default:
            paySub = 'Transfer and upload proof within 24 hours';
        }
        return [
          _Step('Submitted', sent, _Node.done),
          const _Step('Under review', 'Your form was reviewed', _Node.done),
          const _Step('Interview', 'Completed if needed', _Node.done),
          _Step('Approved', 'Approved • ${a.decidedDate}', _Node.done),
          _Step('Payment', completed ? 'Paid • confirmed by admin' : paySub, paid ? _Node.done : _Node.active),
          _Step(
            'Pickup & handover',
            completed ? 'Handed over • ${a.completedDate}' : 'At the partner clinic',
            completed ? _Node.done : (paid ? _Node.active : _Node.todo),
          ),
          _Step(
            'Completed',
            completed ? 'Adoption certificate issued' : 'Adoption certificate is issued',
            completed ? _Node.done : _Node.todo,
          ),
        ];
    }
  }

  String get _primaryLabel {
    switch (application.status) {
      case ApplicationStatus.underReview:
        return 'View application details';
      case ApplicationStatus.rejected:
        return 'See decision';
      case ApplicationStatus.cancelled:
        return 'View payment details';
      case ApplicationStatus.completed:
        return 'View adoption certificate';
      case ApplicationStatus.approved:
        switch (application.payment) {
          case PaymentStatus.awaitingConfirmation:
            return 'View payment status';
          case PaymentStatus.proofRejected:
            return 'Upload proof again';
          case PaymentStatus.paid:
            return 'View pickup information';
          default:
            return 'Pay contribution';
        }
    }
  }

  void _primaryAction() {
    switch (application.status) {
      case ApplicationStatus.underReview:
        _openDetails();
        break;
      case ApplicationStatus.rejected:
        _openDecision();
        break;
      case ApplicationStatus.cancelled:
        _openPayment();
        break;
      case ApplicationStatus.completed:
        _openCertificate();
        break;
      case ApplicationStatus.approved:
        if (application.payment == PaymentStatus.paid) {
          _openPickup();
        } else {
          _openPayment();
        }
        break;
    }
  }

  // --- sinkron dengan server ------------------------------------------------

  Timer? _poll;

  /// Ambil status terbaru dari server (admin/shelter mengubahnya di backend).
  Future<void> _reload() async {
    await AdoptionService.refresh(application);
    await NotificationStore.syncFromServer();
    if (mounted) setState(() {});
  }

  // --- build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final steps = _steps();
    final n = steps.length;
    final cardTop = 235.5 + 69.0 * n;
    final twoButtons = application.status != ApplicationStatus.underReview;
    final contentHeight = cardTop + 191.5 + (twoButtons ? 150 : 100);

    return PopScope(
      canPop: !widget.popToHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home(context);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: d(contentHeight) + bottomInset,
                    child: Stack(
                      children: [
                        const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
                        Positioned(left: d(24), top: d(57), child: PawBackButton(onTap: () => _back(context))),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: d(68),
                          child: Center(
                            child: Text(
                              'Adoption tracking',
                              style: AppText.inter(context, 18, weight: FontWeight.w600, height: 1.3),
                            ),
                          ),
                        ),
                        Positioned(
                          right: d(16),
                          top: d(57),
                          child: IconButton(
                            tooltip: 'Refresh status',
                            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF866A5A)),
                            onPressed: _reload,
                          ),
                        ),
                        Positioned(left: d(19.5), top: d(128), child: _summaryCard(context)),
                        // Garis timeline (mengikuti desain: di tepi kiri node).
                        Positioned(
                          left: d(27),
                          top: d(272),
                          width: 1,
                          height: d(69.0 * (n - 1) - 30),
                          child: const ColoredBox(color: Color(0xFFBFBFBF)),
                        ),
                        for (var i = 0; i < n; i++) ..._stepItem(context, i, steps[i]),
                        Positioned(left: d(19.5), top: d(cardTop), child: _contributionCard(context)),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: d(21),
                right: d(21),
                bottom: d(33) + bottomInset,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (twoButtons) ...[
                      SizedBox(
                        height: d(49),
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary, width: 1.2),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(d(16))),
                          ),
                          onPressed: _openDetails,
                          child: Text(
                            'View application details',
                            style: AppText.inter(context, 15, weight: FontWeight.w600, color: AppColors.primary),
                          ),
                        ),
                      ),
                      SizedBox(height: d(10)),
                    ],
                    SizedBox(
                      height: d(49),
                      width: double.infinity,
                      child: Material(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(d(16)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(d(16)),
                          onTap: _primaryAction,
                          child: Center(
                            child: Text(
                              _primaryLabel,
                              style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      width: d(372),
      height: d(80),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(18)),
        border: Border.all(color: const Color(0xFFE9E4E1), width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(11),
            top: d(8),
            width: d(50),
            height: d(50),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(d(14)),
              child: Container(
                color: pet.heroColor,
                child: PawImage(pet.cardPhoto ?? pet.photo, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            left: d(72),
            top: d(8),
            child: Text(
              pet.name,
              style: AppText.inter(context, 13, weight: FontWeight.w700, height: 1.3),
            ),
          ),
          Positioned(
            left: d(72),
            top: d(31),
            child: Text(
              '${application.reference} • ${application.fullDate}',
              style: AppText.inter(context, 11.5, color: AppColors.muted, height: 1.3),
            ),
          ),
          Positioned(
            left: d(70.5),
            top: d(53.5),
            child: ApplicationStatusPill(application: application),
          ),
        ],
      ),
    );
  }

  List<Widget> _stepItem(BuildContext context, int i, _Step step) {
    double d(double v) => context.dp(v);
    final color = step.node == _Node.failed
        ? _red
        : (step.node == _Node.done ? _done : (step.node == _Node.active ? _active : _todo));
    return [
      Positioned(
        left: d(24),
        top: d(242 + 69.0 * i),
        width: d(30),
        height: d(30),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: step.node == _Node.failed
              ? Icon(Icons.close_rounded, color: Colors.white, size: d(16))
              : step.node == _Node.done
                  ? const AssetIcon('check', width: 13, height: 10, color: Colors.white)
                  : (step.node == _Node.active
                      ? Container(
                          width: d(8),
                          height: d(8),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        )
                      : null),
        ),
      ),
      Positioned(
        left: d(71),
        top: d(237 + 69.0 * i),
        child: Text(
          step.title,
          style: AppText.inter(context, 13.7, weight: FontWeight.w600, height: 1.25),
        ),
      ),
      Positioned(
        left: d(71),
        right: d(20),
        top: d(261.5 + 69.0 * i),
        child: Text(
          step.subtitle,
          style: AppText.inter(
            context,
            12,
            color: step.node == _Node.failed ? _red : AppColors.muted,
            height: 1.3,
          ),
        ),
      ),
    ];
  }

  Widget _contributionCard(BuildContext context) {
    double d(double v) => context.dp(v);
    const olive = Color(0xFF52524A);
    final bold = AppText.inter(context, 11, weight: FontWeight.w700, color: olive, height: 1.3);
    final body = AppText.inter(context, 11, color: olive, height: 1.3);
    final a = application;

    String pill = 'Not due yet';
    Color pillColor = AppColors.primary;
    String? head;
    String? text;
    String? link;
    VoidCallback? onLink;

    switch (a.status) {
      case ApplicationStatus.underReview:
        break;
      case ApplicationStatus.rejected:
        pill = 'Not required';
        pillColor = const Color(0xFF9B9B96);
        head = 'Application not approved:';
        text = 'The process ends here. No payment or handover is needed.';
        break;
      case ApplicationStatus.cancelled:
        pill = 'Expired';
        pillColor = const Color(0xFF9B9B96);
        head = 'Application cancelled:';
        text = 'The payment code expired, so the application was cancelled and ${pet.name} is available again.';
        link = 'View payment details';
        onLink = _openPayment;
        break;
      case ApplicationStatus.completed:
        pill = 'Paid';
        pillColor = const Color(0xFF5E8A52);
        head = 'Completed:';
        text = 'Your adoption is complete. Thank you for giving ${pet.name} a home!';
        link = 'View adoption certificate';
        onLink = _openCertificate;
        break;
      case ApplicationStatus.approved:
        switch (a.payment) {
          case PaymentStatus.awaitingConfirmation:
            pill = 'Awaiting confirmation';
            head = 'Being checked:';
            text = 'An admin is validating your transfer. It is not marked as paid until confirmed.';
            link = 'View payment status';
            onLink = _openPayment;
            break;
          case PaymentStatus.proofRejected:
            pill = 'Proof rejected';
            pillColor = _red;
            head = 'Action needed:';
            text = 'Your proof was rejected. Upload a new one before the original deadline.';
            link = 'Upload proof again';
            onLink = _openPayment;
            break;
          case PaymentStatus.paid:
            pill = 'Paid';
            pillColor = const Color(0xFF5E8A52);
            head = 'Next step:';
            text = 'Collect ${pet.name} at the partner clinic and show your adoption code.';
            link = 'View pickup information';
            onLink = _openPickup;
            break;
          default:
            pill = 'Awaiting payment';
            head = 'Next step:';
            text = 'Transfer the contribution and upload your proof within 24 hours.';
            link = 'Pay contribution';
            onLink = _openPayment;
        }
        break;
    }

    return Container(
      width: d(372),
      height: d(191.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(22)),
        border: Border.all(color: const Color(0xFFECECEC), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(19.5),
            top: d(22),
            child: Text(
              'Contribution status (separate)',
              style: AppText.inter(context, 15.8, weight: FontWeight.w700, height: 1.25),
            ),
          ),
          Positioned(
            left: d(19.5),
            top: d(47.5),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: d(18)),
              height: d(30),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pillColor,
                borderRadius: BorderRadius.circular(d(15)),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1)),
                ],
              ),
              child: Text(
                pill,
                style: AppText.inter(context, 13, weight: FontWeight.w500, color: Colors.white, height: 1.2),
              ),
            ),
          ),
          Positioned(
            left: d(19.5),
            right: d(20),
            top: d(87.5),
            height: 1,
            child: const ColoredBox(color: Color(0xFFE0E0E0)),
          ),
          if (head == null) ...[
            Positioned(left: d(19.5), top: d(101), child: Text('If approved:', style: bold)),
            Positioned(
              left: d(19.5),
              right: d(20),
              top: d(118),
              child: Text('Proceed with payment, pickup, and completion.', style: body),
            ),
            Positioned(left: d(19.5), top: d(140), child: Text('If rejected:', style: bold)),
            Positioned(
              left: d(19.5),
              top: d(157),
              child: Text('The process ends here and no payment is required.', style: body),
            ),
          ] else ...[
            Positioned(left: d(19.5), top: d(101), child: Text(head, style: bold)),
            Positioned(left: d(19.5), right: d(20), top: d(118), child: Text(text!, style: body)),
            if (link != null)
              Positioned(
                left: d(19.5),
                bottom: d(14),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onLink,
                  child: Text(
                    link,
                    style: AppText.inter(context, 11.5, weight: FontWeight.w600, color: _done, height: 1.3),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
