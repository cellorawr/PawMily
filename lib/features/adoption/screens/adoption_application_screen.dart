import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/data/pet.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';
import '../../../core/widgets/header_gradient.dart';
import '../../../core/widgets/paw_back_button.dart';
import '../../../core/widgets/pet_mini_card.dart';
import '../widgets/adoption_form_widgets.dart';
import 'adoption_submitted_screen.dart';

/// Adoption application, 4 langkah:
/// 1 Personal information, 2 Living situation, 3 Experience & care plan,
/// 4 Review & submit. Langkah 1 mengikuti desain Figma; langkah 2-4 memakai
/// gaya komponen yang sama. Dibuka dari tombol "Adopt Now" di detail hewan.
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

class _AdoptionApplicationScreenState extends State<AdoptionApplicationScreen> {
  static const List<String> _stepTitles = [
    'Personal information',
    'Living situation',
    'Experience & care plan',
    'Review & submit',
  ];

  /// Jumlah segmen progress (dari 7) yang terisi di tiap langkah.
  static const List<int> _filled = [1, 3, 5, 7];

  static const Map<String, List<String>> _opts = {
    'contact': ['Whatsapp', 'Phone call', 'Email'],
    'home': ['House with a yard', 'House without a yard', 'Apartment or condo', 'Boarding room', 'Other'],
    'tenure': ['I own it', 'I rent it', 'I live with family'],
    'allowed': ['Yes', 'No', 'Not sure'],
    'household': ['Just me', 'Adults only', 'With young children'],
    'otherPets': ['No other pets', 'Dogs', 'Cats', 'Dogs and cats'],
    'experience': ['Never had a pet', 'Had pets before', 'Experienced owner'],
    'alone': ['Rarely alone', 'Up to 4 hours', '4–8 hours', 'More than 8 hours'],
    'travel': ['Family or friends help', 'Pet sitter or boarding', 'No plan yet'],
    'cost': ['Yes, I can cover it', 'I may need help'],
  };

  static const List<String> _contactValues = ['WhatsApp', 'Phone call', 'Email'];

  // Langkah 1 (posisi x mengikuti desain).
  static const List<List<Object>> _personal = [
    // key, label, hint, keyboard, labelX, fieldX
    ['name', 'Full name', 'Enter your full name', 1, 21, 19],
    ['age', 'Age', 'e.g., 24', 2, 23, 22],
    ['phone', 'Phone / WhatsApp number', 'e.g., 0812-3456-7890', 3, 21, 19],
    ['email', 'Email address', 'name@example.com', 4, 24, 22],
    ['address', 'Full address', 'Street name, district, house number', 5, 24, 22],
    ['city', 'City & postal code', 'e.g., Surabaya, 60115', 0, 26, 25],
  ];

  static const List<TextInputType> _keyboards = [
    TextInputType.text,
    TextInputType.name,
    TextInputType.number,
    TextInputType.phone,
    TextInputType.emailAddress,
    TextInputType.streetAddress,
  ];

  final ScrollController _scroll = ScrollController();
  final Map<String, TextEditingController> _text = {
    for (final k in ['name', 'age', 'phone', 'email', 'address', 'city', 'why']) k: TextEditingController(),
  };
  final Map<String, int?> _sel = {};
  final Map<String, String?> _err = {};
  final List<bool> _agree = [false, false, false];
  bool _agreeError = false;
  String? _openKey;
  int _step = 0;

  @override
  void dispose() {
    _scroll.dispose();
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  // --- helpers ---------------------------------------------------------------

  String _t(String k) => _text[k]!.text.trim();

  String? _pick(String k) {
    final i = _sel[k];
    return i == null ? null : _opts[k]![i];
  }

  bool get _needsPermission => _sel['tenure'] != null && _sel['tenure'] != 0;

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      _openKey = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _prev() {
    if (_step == 0) {
      Navigator.of(context).maybePop();
    } else {
      _goTo(_step - 1);
    }
  }

  void _setSel(String k, int i) {
    setState(() {
      _sel[k] = i;
      _err[k] = null;
      if (_openKey == k) _openKey = null;
    });
  }

  void _toggleOpen(String k) {
    FocusScope.of(context).unfocus();
    setState(() => _openKey = _openKey == k ? null : k);
  }

  // --- validasi --------------------------------------------------------------

  bool _validate(int step) {
    final e = <String, String?>{};
    switch (step) {
      case 0:
        e['name'] = _t('name').length < 3 ? 'Please enter your full name' : null;
        final age = int.tryParse(_t('age'));
        e['age'] = age == null
            ? 'Please enter your age'
            : (age < 18 ? 'You must be at least 18 years old' : (age > 100 ? 'Please enter a valid age' : null));
        final digits = _t('phone').replaceAll(RegExp(r'[^0-9+]'), '');
        e['phone'] = digits.length < 9 ? 'Please enter a valid phone number' : null;
        e['email'] = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_t('email'))
            ? null
            : 'Please enter a valid email address';
        e['address'] = _t('address').length < 8 ? 'Please enter your full address' : null;
        e['city'] = _t('city').length < 3 ? 'Please enter your city and postal code' : null;
        e['contact'] = _sel['contact'] == null ? 'Please choose a contact method' : null;
        break;
      case 1:
        e['home'] = _sel['home'] == null ? 'Please choose your type of home' : null;
        e['tenure'] = _sel['tenure'] == null ? 'Please choose one option' : null;
        e['allowed'] = (_needsPermission && _sel['allowed'] == null) ? 'Please choose one option' : null;
        e['household'] = _sel['household'] == null ? 'Please choose one option' : null;
        e['otherPets'] = _sel['otherPets'] == null ? 'Please choose one option' : null;
        break;
      case 2:
        e['experience'] = _sel['experience'] == null ? 'Please choose one option' : null;
        e['alone'] = _sel['alone'] == null ? 'Please choose one option' : null;
        e['travel'] = _sel['travel'] == null ? 'Please choose one option' : null;
        e['cost'] = _sel['cost'] == null ? 'Please choose one option' : null;
        e['why'] = _t('why').length < 10 ? 'Please tell us a little more (at least 10 characters)' : null;
        break;
    }
    setState(() => _err.addAll(e));
    return e.values.every((v) => v == null);
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    setState(() => _openKey = null);
    if (_step < 3) {
      if (_validate(_step)) _goTo(_step + 1);
      return;
    }
    if (_agree.any((a) => !a)) {
      setState(() => _agreeError = true);
      return;
    }
    // TODO(API): kirim seluruh data aplikasi ke backend, lalu tampilkan hasilnya.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => AdoptionSubmittedScreen(
          pet: widget.pet,
          applicantName: _t('name'),
          contactMethod: _contactValues[_sel['contact']!],
        ),
      ),
    );
  }

  // --- build -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _prev();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
              if (_openKey != null) setState(() => _openKey = null);
            },
            child: SingleChildScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context),
                  SizedBox(height: d(19)),
                  Padding(
                    padding: EdgeInsets.only(left: d(21)),
                    child: Text(
                      _stepTitles[_step],
                      style: AppText.inter(context, 19.5, weight: FontWeight.w700, height: 1.25),
                    ),
                  ),
                  SizedBox(height: d(21.5)),
                  ..._stepBody(context),
                  SizedBox(height: d(13.5)),
                  Padding(
                    padding: EdgeInsets.only(left: d(27)),
                    child: SizedBox(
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
                              _step == 3 ? 'Submit application' : 'Continue',
                              style: AppText.inter(context, 16, weight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: d(38) + bottomInset),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    double d(double v) => context.dp(v);
    final filled = _filled[_step];
    return SizedBox(
      height: d(241),
      child: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: HeaderGradient()),
          Positioned(left: d(24), top: d(57), child: PawBackButton(onTap: _prev)),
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
                        color: i < filled ? AppColors.primary : Colors.white,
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
              'Step ${_step + 1} of 4',
              style: AppText.inter(context, 11.5, color: AppColors.muted, height: 1.3),
            ),
          ),
          Positioned(left: d(19.5), top: d(175), child: PetMiniCard(pet: widget.pet)),
        ],
      ),
    );
  }

  List<Widget> _stepBody(BuildContext context) {
    switch (_step) {
      case 0:
        return _stepPersonal(context);
      case 1:
        return _stepHome(context);
      case 2:
        return _stepExperience(context);
      default:
        return _stepReview(context);
    }
  }

  // --- langkah 1 -------------------------------------------------------------

  List<Widget> _stepPersonal(BuildContext context) {
    return [
      for (final spec in _personal)
        FormBlock(
          label: spec[1] as String,
          labelX: (spec[4] as int).toDouble(),
          errorX: (spec[5] as int).toDouble() + 14,
          error: _err[spec[0] as String],
          child: FormTextBox(
            controller: _text[spec[0] as String]!,
            hint: spec[2] as String,
            type: _keyboards[spec[3] as int],
            x: (spec[5] as int).toDouble(),
            width: 376,
            error: _err[spec[0] as String],
            inputFormatters: spec[0] == 'age'
                ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)]
                : null,
            onChanged: (_) {
              final k = spec[0] as String;
              if (_err[k] != null) setState(() => _err[k] = null);
            },
          ),
        ),
      FormBlock(
        label: 'Preferred contact method',
        labelX: 27,
        errorX: 39,
        error: _err['contact'],
        child: FormDropdown(
          x: 25,
          width: 376,
          items: _opts['contact']!,
          valueLabels: _contactValues,
          selected: _sel['contact'],
          open: _openKey == 'contact',
          placeholder: 'Select contact method',
          error: _err['contact'] != null,
          showScrollThumb: true,
          onToggle: () => _toggleOpen('contact'),
          onSelect: (i) => _setSel('contact', i),
        ),
      ),
    ];
  }

  // --- langkah 2 -------------------------------------------------------------

  Widget _chips(String key, {String? label, String? labelOverride}) {
    return FormBlock(
      label: labelOverride ?? label ?? '',
      error: _err[key],
      errorX: 21,
      child: FormChoiceChips(
        options: _opts[key]!,
        selected: _sel[key],
        hasError: _err[key] != null,
        onSelect: (i) => _setSel(key, i),
      ),
    );
  }

  Widget _drop(String key, String label, String placeholder) {
    return FormBlock(
      label: label,
      error: _err[key],
      errorX: 33,
      child: FormDropdown(
        items: _opts[key]!,
        selected: _sel[key],
        open: _openKey == key,
        placeholder: placeholder,
        error: _err[key] != null,
        onToggle: () => _toggleOpen(key),
        onSelect: (i) => _setSel(key, i),
      ),
    );
  }

  List<Widget> _stepHome(BuildContext context) {
    final tenure = _sel['tenure'];
    return [
      _drop('home', 'What type of home do you live in?', 'Select type of home'),
      _chips('tenure', label: 'Do you own or rent your home?'),
      if (_needsPermission)
        _chips(
          'allowed',
          labelOverride: tenure == 1
              ? 'Does your landlord allow pets?'
              : 'Does everyone in your home agree to adopt a pet?',
        ),
      _chips('household', label: 'Who lives in your home?'),
      _chips('otherPets', label: 'Do you have other pets at home?'),
    ];
  }

  // --- langkah 3 -------------------------------------------------------------

  List<Widget> _stepExperience(BuildContext context) {
    final pet = widget.pet;
    return [
      _chips('experience', label: 'What is your experience with pets?'),
      _drop('alone', 'How long will ${pet.name} be alone each day?', 'Select hours alone'),
      _drop('travel', 'Who will care for ${pet.name} when you travel?', 'Select travel plan'),
      _chips(
        'cost',
        labelOverride: 'Can you cover the care cost contribution (${pet.careCostLabel}) and routine vet costs?',
      ),
      FormBlock(
        label: 'Why do you want to adopt ${pet.name}?',
        error: _err['why'],
        errorX: 33,
        child: FormTextBox(
          controller: _text['why']!,
          hint: 'Tell the shelter a little about you and your plans',
          maxLines: 4,
          height: 112,
          error: _err['why'],
          onChanged: (_) {
            if (_err['why'] != null) setState(() => _err['why'] = null);
          },
        ),
      ),
    ];
  }

  // --- langkah 4 -------------------------------------------------------------

  List<Widget> _stepReview(BuildContext context) {
    double d(double v) => context.dp(v);
    final contact = _sel['contact'] == null ? '-' : _contactValues[_sel['contact']!];
    return [
      Padding(
        padding: EdgeInsets.only(left: d(20)),
        child: Container(
          width: d(372),
          padding: EdgeInsets.fromLTRB(d(18), d(6), d(18), d(6)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(d(22)),
            border: Border.all(color: const Color(0xFFECECEC), width: 1),
          ),
          child: Column(
            children: [
              _ReviewSection(
                title: 'Personal information',
                onEdit: () => _goTo(0),
                rows: [
                  ['Full name', _t('name')],
                  ['Age', _t('age')],
                  ['Phone / WhatsApp', _t('phone')],
                  ['Email', _t('email')],
                  ['Address', '${_t('address')}, ${_t('city')}'],
                  ['Preferred contact', contact],
                ],
              ),
              _ReviewSection(
                title: 'Living situation',
                onEdit: () => _goTo(1),
                rows: [
                  ['Home', _pick('home') ?? '-'],
                  ['Ownership', _pick('tenure') ?? '-'],
                  if (_needsPermission) ['Pets allowed', _pick('allowed') ?? '-'],
                  ['Household', _pick('household') ?? '-'],
                  ['Other pets', _pick('otherPets') ?? '-'],
                ],
              ),
              _ReviewSection(
                title: 'Experience & care plan',
                onEdit: () => _goTo(2),
                last: true,
                rows: [
                  ['Experience', _pick('experience') ?? '-'],
                  ['Time alone', _pick('alone') ?? '-'],
                  ['When traveling', _pick('travel') ?? '-'],
                  ['Care costs', _pick('cost') ?? '-'],
                  ['Reason', _t('why')],
                ],
              ),
            ],
          ),
        ),
      ),
      SizedBox(height: d(18)),
      FormCheckRow(
        checked: _agree[0],
        hasError: _agreeError && !_agree[0],
        text: 'I confirm that the information above is true and accurate.',
        onTap: () => setState(() => _agree[0] = !_agree[0]),
      ),
      FormCheckRow(
        checked: _agree[1],
        hasError: _agreeError && !_agree[1],
        text: 'I agree to a home visit or video check if the shelter asks for one.',
        onTap: () => setState(() => _agree[1] = !_agree[1]),
      ),
      FormCheckRow(
        checked: _agree[2],
        hasError: _agreeError && !_agree[2],
        text: 'I understand that sending this form does not guarantee adoption. '
            'The final approval is made by the shelter.',
        onTap: () => setState(() => _agree[2] = !_agree[2]),
      ),
      if (_agreeError && _agree.any((a) => !a)) const FormError('Please tick all boxes to continue', x: 24),
    ];
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.title, required this.rows, required this.onEdit, this.last = false});

  final String title;
  final List<List<String>> rows;
  final VoidCallback onEdit;
  final bool last;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
      padding: EdgeInsets.symmetric(vertical: d(12)),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: Color(0xFFECECEC), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.inter(context, 13, weight: FontWeight.w700, color: const Color(0xFF52524A)),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onEdit,
                child: Text(
                  'Edit',
                  style: AppText.inter(
                    context,
                    11,
                    weight: FontWeight.w600,
                    color: const Color(0xFF6D4C41),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: d(8)),
          for (final r in rows)
            Padding(
              padding: EdgeInsets.only(bottom: d(6)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: d(110),
                    child: Text(r[0], style: AppText.inter(context, 11, color: AppColors.muted, height: 1.35)),
                  ),
                  Expanded(
                    child: Text(
                      r[1].isEmpty ? '-' : r[1],
                      style: AppText.inter(context, 11, weight: FontWeight.w600, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
