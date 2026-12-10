import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';

/// Adoption application langkah 1 dari 4: data pribadi.
/// Dibuka dari tombol "Adopt Now" di detail hewan.
/// Posisi tiap field mengikuti desain Figma (termasuk geser horizontalnya).
class AdoptionApplicationScreen extends StatefulWidget {
  const AdoptionApplicationScreen({super.key, required this.pet});

  final Pet pet;

  static Future<void> open(BuildContext context, Pet pet) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/adopt/${pet.id}'),
        builder: (_) => AdoptionApplicationScreen(pet: pet),
      ),
    );
  }

  @override
  State<AdoptionApplicationScreen> createState() => _AdoptionApplicationScreenState();
}

class _FieldSpec {
  const _FieldSpec(this.label, this.hint, this.type, this.labelX, this.fieldX);

  final String label;
  final String hint;
  final TextInputType type;
  final double labelX;
  final double fieldX;
}

class _AdoptionApplicationScreenState extends State<AdoptionApplicationScreen> {
  static const List<_FieldSpec> _specs = [
    _FieldSpec('Full name', 'Enter your full name', TextInputType.name, 21, 19),
    _FieldSpec('Age', 'e.g., 24', TextInputType.number, 23, 22),
    _FieldSpec('Phone / WhatsApp number', 'e.g., 0812-3456-7890', TextInputType.phone, 21, 19),
    _FieldSpec('Email address', 'name@example.com', TextInputType.emailAddress, 24, 22),
    _FieldSpec('Full address', 'Street name, district, house number', TextInputType.streetAddress, 24, 22),
    _FieldSpec('City & postal code', 'e.g., Surabaya, 60115', TextInputType.text, 26, 25),
  ];

  static const List<String> _contactOptions = ['Whatsapp', 'Phone call', 'Email'];
  static const List<String> _contactValues = ['WhatsApp', 'Phone call', 'Email'];

  final List<TextEditingController> _controllers =
      List.generate(_specs.length, (_) => TextEditingController());
  final List<FocusNode> _focus = List.generate(_specs.length, (_) => FocusNode());
  final List<String?> _errors = List.filled(_specs.length, null);
  int _contact = -1; // belum dipilih
  String? _contactError;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    for (final f in _focus) {
      f.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  String? _validate(int i, String raw) {
    final v = raw.trim();
    switch (i) {
      case 0:
        return v.length < 3 ? 'Please enter your full name' : null;
      case 1:
        final age = int.tryParse(v);
        if (age == null) return 'Please enter your age';
        if (age < 18) return 'You must be at least 18 years old';
        if (age > 100) return 'Please enter a valid age';
        return null;
      case 2:
        final digits = v.replaceAll(RegExp(r'[^0-9+]'), '');
        return digits.length < 9 ? 'Please enter a valid phone number' : null;
      case 3:
        return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)
            ? null
            : 'Please enter a valid email address';
      case 4:
        return v.length < 8 ? 'Please enter your full address' : null;
      default:
        return v.length < 3 ? 'Please enter your city and postal code' : null;
    }
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    var ok = true;
    setState(() {
      _open = false;
      _contactError = _contact < 0 ? 'Please choose a contact method' : null;
      if (_contactError != null) ok = false;
      for (var i = 0; i < _specs.length; i++) {
        _errors[i] = _validate(i, _controllers[i].text);
        if (_errors[i] != null) ok = false;
      }
    });
    if (!ok) return;
    // TODO(API): simpan data langkah 1, lalu buka langkah 2 dari 4.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Step 2 of 4 is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
            if (_open) setState(() => _open = false);
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: keyboard),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: SizedBox(
              height: d(1233),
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
                        'Adoption application',
                        style: AppText.inter(context, 18, weight: FontWeight.w600, height: 1.3),
                      ),
                    ),
                  ),
                  // Progress 7 segmen: segmen pertama aktif.
                  Positioned(
                    left: d(17),
                    right: d(19),
                    top: d(129),
                    height: d(4),
                    child: Row(
                      children: [
                        for (var i = 0; i < 7; i++) ...[
                          if (i > 0) SizedBox(width: d(9)),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: i == 0 ? AppColors.primary : Colors.white,
                                borderRadius: BorderRadius.circular(d(2)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    left: d(20),
                    top: d(143),
                    child: Text(
                      'Step 1 of 4',
                      style: AppText.inter(context, 11.5, color: AppColors.muted, height: 1.3),
                    ),
                  ),
                  Positioned(left: d(19.5), top: d(175), child: PetMiniCard(pet: widget.pet)),
                  Positioned(
                    left: d(21),
                    top: d(260),
                    child: Text(
                      'Personal information',
                      style: AppText.inter(context, 19.5, weight: FontWeight.w700, height: 1.25),
                    ),
                  ),
                  for (var i = 0; i < _specs.length; i++) ..._buildField(context, i),
                  ..._buildDropdown(context),
                  Positioned(
                    left: d(27),
                    top: d(1147),
                    width: d(370),
                    height: d(49),
                    child: Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(d(16)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(d(16)),
                        onTap: _continue,
                        child: Center(
                          child: Text(
                            'Continue',
                            style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_open) _buildPanel(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text, double x, double centerY) {
    return Positioned(
      left: context.dp(x),
      top: context.dp(centerY - 8),
      child: Text(text, style: AppText.inter(context, 13, weight: FontWeight.w600, height: 1.23)),
    );
  }

  List<Widget> _buildField(BuildContext context, int i) {
    double d(double v) => context.dp(v);
    final s = _specs[i];
    final err = _errors[i];
    final border = err != null
        ? AppColors.error
        : (_focus[i].hasFocus ? AppColors.primary : const Color(0xFFECECEC));
    final top = 332.0 + 90 * i;
    return [
      _label(context, s.label, s.labelX, 313.5 + 90 * i),
      Positioned(
        left: d(s.fieldX),
        top: d(top),
        width: d(376),
        height: d(53),
        child: Container(
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: d(14)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(d(16)),
            border: Border.all(color: border, width: 1),
          ),
          child: TextField(
            controller: _controllers[i],
            focusNode: _focus[i],
            keyboardType: s.type,
            textInputAction: i == _specs.length - 1 ? TextInputAction.done : TextInputAction.next,
            inputFormatters: i == 1 ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)] : null,
            cursorColor: AppColors.primary,
            style: AppText.inter(context, 13.5, color: AppColors.ink),
            onChanged: (_) {
              if (_errors[i] != null) setState(() => _errors[i] = null);
            },
            decoration: InputDecoration.collapsed(
              hintText: s.hint,
              hintStyle: AppText.inter(context, 13.5, color: AppColors.muted),
            ),
          ),
        ),
      ),
      if (err != null)
        Positioned(
          left: d(s.fieldX + 14),
          top: d(top + 55),
          child: Text(err, style: AppText.inter(context, 10, color: AppColors.error, height: 1.2)),
        ),
    ];
  }

  List<Widget> _buildDropdown(BuildContext context) {
    double d(double v) => context.dp(v);
    return [
      _label(context, 'Preferred contact method', 27, 853.5),
      Positioned(
        left: d(25),
        top: d(872),
        width: d(376),
        height: d(53),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() => _open = !_open);
          },
          child: Container(
            padding: EdgeInsets.only(left: d(11), right: d(25)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(d(16)),
              border: Border.all(
                color: _contactError != null
                    ? AppColors.error
                    : (_open ? AppColors.primary : const Color(0xFFECECEC)),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _contact < 0 ? 'Select contact method' : _contactValues[_contact],
                    style: _contact < 0
                        ? AppText.inter(context, 13.5, color: AppColors.muted, height: 1.2)
                        : AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.2),
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: CustomPaint(
                    size: Size(d(13), d(7)),
                    painter: _ChevronDownPainter(d(1.6)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      if (_contactError != null && !_open)
        Positioned(
          left: d(39),
          top: d(927),
          child: Text(_contactError!, style: AppText.inter(context, 10, color: AppColors.error, height: 1.2)),
        ),
    ];
  }

  Widget _buildPanel(BuildContext context) {
    double d(double v) => context.dp(v);
    return Positioned(
      left: d(26),
      top: d(932),
      width: d(372),
      height: d(157),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(d(20)),
          border: Border.all(color: const Color(0xFFECECEC), width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(d(19)),
          child: Stack(
            children: [
              Positioned(
                top: d(14.5),
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    for (var i = 0; i < _contactOptions.length; i++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() {
                          _contact = i;
                          _contactError = null;
                          _open = false;
                        }),
                        child: SizedBox(
                          height: d(47),
                          child: Center(
                            child: Container(
                              height: d(38),
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(left: d(21)),
                              color: i == _contact ? const Color(0xFFECECEC) : Colors.transparent,
                              child: Text(
                                _contactOptions[i],
                                style: AppText.inter(context, 13.4, color: AppColors.muted, height: 1.2),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                right: d(1),
                top: d(50),
                width: d(3),
                height: d(24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.muted,
                    borderRadius: BorderRadius.circular(d(1.5)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChevronDownPainter extends CustomPainter {
  _ChevronDownPainter(this.stroke);

  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(stroke / 2, stroke / 2)
      ..lineTo(size.width / 2, size.height - stroke / 2)
      ..lineTo(size.width - stroke / 2, stroke / 2);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _ChevronDownPainter old) => old.stroke != stroke;
}
