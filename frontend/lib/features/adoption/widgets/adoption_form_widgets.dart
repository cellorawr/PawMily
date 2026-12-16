import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';

const Color _borderGray = Color(0xFFECECEC);

/// Label field (13, semibold) dengan geser kiri [x] dari tepi layar.
class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key, this.x = 21});

  final String text;
  final double x;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: context.dp(x), right: context.dp(20)),
      child: Text(text, style: AppText.inter(context, 13, weight: FontWeight.w600, height: 1.23)),
    );
  }
}

/// Teks error kecil di bawah field.
class FormError extends StatelessWidget {
  const FormError(this.text, {super.key, this.x = 33});

  final String text;
  final double x;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: context.dp(x), top: context.dp(3)),
      child: Text(text, style: AppText.inter(context, 10, color: AppColors.error, height: 1.2)),
    );
  }
}

/// Satu blok form: label, jarak 10.5, isi, error (bila ada), jarak 10.5.
class FormBlock extends StatelessWidget {
  const FormBlock({
    super.key,
    required this.label,
    required this.child,
    this.error,
    this.labelX = 21,
    this.errorX = 33,
  });

  final String label;
  final Widget child;
  final String? error;
  final double labelX;
  final double errorX;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel(label, x: labelX),
        SizedBox(height: context.dp(10.5)),
        child,
        if (error != null) FormError(error!, x: errorX),
        SizedBox(height: context.dp(10.5)),
      ],
    );
  }
}

/// Kotak input teks: tinggi 53 (atau [maxLines] > 1 → tinggi lebih besar),
/// radius 16, border #ECECEC, fokus = cokelat, error = merah.
class FormTextBox extends StatefulWidget {
  const FormTextBox({
    super.key,
    required this.controller,
    required this.hint,
    this.x = 20,
    this.width = 372,
    this.type = TextInputType.text,
    this.error,
    this.maxLines = 1,
    this.height = 53,
    this.inputFormatters,
    this.onChanged,
    this.textInputAction,
    this.obscureText = false,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscureText;

  /// Widget di ujung kanan field (mis. tombol mata untuk password).
  final Widget? suffix;
  final double x;
  final double width;
  final TextInputType type;
  final String? error;
  final int maxLines;
  final double height;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  State<FormTextBox> createState() => _FormTextBoxState();
}

class _FormTextBoxState extends State<FormTextBox> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final multi = widget.maxLines > 1;
    final border = widget.error != null
        ? AppColors.error
        : (_focus.hasFocus ? AppColors.primary : _borderGray);
    return Padding(
      padding: EdgeInsets.only(left: d(widget.x)),
      child: Container(
        width: d(widget.width),
        height: d(widget.height),
        alignment: multi ? Alignment.topLeft : Alignment.centerLeft,
        padding: EdgeInsets.symmetric(horizontal: d(14), vertical: multi ? d(16) : 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(d(16)),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          crossAxisAlignment: multi ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Expanded(child: _field(context, multi)),
            if (widget.suffix != null) widget.suffix!,
          ],
        ),
      ),
    );
  }

  Widget _field(BuildContext context, bool multi) {
    return TextField(
          controller: widget.controller,
          focusNode: _focus,
          obscureText: widget.obscureText,
          keyboardType: multi ? TextInputType.multiline : widget.type,
          maxLines: widget.maxLines,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          cursorColor: AppColors.primary,
          style: AppText.inter(context, 13.5, color: AppColors.ink, height: multi ? 1.35 : null),
          onChanged: widget.onChanged,
          decoration: InputDecoration.collapsed(
            hintText: widget.hint,
            hintStyle: AppText.inter(context, 13.5, color: AppColors.muted, height: multi ? 1.35 : null),
          ),
    );
  }
}

/// Dropdown: sebelum dipilih tampil placeholder abu-abu; saat dibuka daftar
/// pilihan muncul tepat di bawah field.
class FormDropdown extends StatelessWidget {
  const FormDropdown({
    super.key,
    required this.items,
    required this.selected,
    required this.open,
    required this.onToggle,
    required this.onSelect,
    this.valueLabels,
    this.placeholder = 'Select',
    this.error = false,
    this.x = 20,
    this.width = 372,
    this.showScrollThumb = false,
  });

  /// Teks di daftar pilihan.
  final List<String> items;

  /// Teks yang tampil di field setelah dipilih (default = [items]).
  final List<String>? valueLabels;
  final int? selected;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<int> onSelect;
  final String placeholder;
  final bool error;
  final double x;
  final double width;
  final bool showScrollThumb;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    final labels = valueLabels ?? items;
    final border = error ? AppColors.error : (open ? AppColors.primary : _borderGray);
    return Padding(
      padding: EdgeInsets.only(left: d(x)),
      child: SizedBox(
        width: d(width),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: Container(
                height: d(53),
                padding: EdgeInsets.only(left: d(11), right: d(25)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(d(16)),
                  border: Border.all(color: border, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selected == null ? placeholder : labels[selected!],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: selected == null
                            ? AppText.inter(context, 13.5, color: AppColors.muted, height: 1.2)
                            : AppText.inter(context, 13.5, weight: FontWeight.w700, height: 1.2),
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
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
            if (open) ...[
              SizedBox(height: d(7)),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(d(20)),
                  border: Border.all(color: _borderGray, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(d(19)),
                  child: Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: d(14.5), bottom: d(1.5)),
                        child: Column(
                          children: [
                            for (var i = 0; i < items.length; i++)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => onSelect(i),
                                child: SizedBox(
                                  height: d(47),
                                  child: Center(
                                    child: Container(
                                      height: d(38),
                                      alignment: Alignment.centerLeft,
                                      padding: EdgeInsets.only(left: d(21)),
                                      color: i == selected ? _borderGray : Colors.transparent,
                                      child: Text(
                                        items[i],
                                        style: AppText.inter(context, 13.4, color: AppColors.muted, height: 1.2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (showScrollThumb)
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
            ],
          ],
        ),
      ),
    );
  }
}

/// Pilihan cepat berbentuk pill (satu pilihan).
class FormChoiceChips extends StatelessWidget {
  const FormChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.x = 20,
    this.hasError = false,
  });

  final List<String> options;
  final int? selected;
  final ValueChanged<int> onSelect;
  final double x;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Padding(
      padding: EdgeInsets.only(left: d(x), right: d(20)),
      child: Wrap(
        spacing: d(8),
        runSpacing: d(8),
        children: [
          for (var i = 0; i < options.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(i),
              child: Container(
                height: d(40),
                padding: EdgeInsets.symmetric(horizontal: d(18)),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(d(20)),
                  border: Border.all(
                    color: i == selected
                        ? AppColors.primary
                        : (hasError ? AppColors.error : _borderGray),
                    width: 1,
                  ),
                ),
                child: Text(
                  options[i],
                  style: AppText.inter(
                    context,
                    13,
                    weight: i == selected ? FontWeight.w600 : FontWeight.w400,
                    color: i == selected ? Colors.white : AppColors.ink,
                    height: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Baris persetujuan dengan kotak centang.
class FormCheckRow extends StatelessWidget {
  const FormCheckRow({super.key, required this.checked, required this.text, required this.onTap, this.hasError = false});

  final bool checked;
  final String text;
  final VoidCallback onTap;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(left: d(24), right: d(24), bottom: d(14)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: d(20),
              height: d(20),
              margin: EdgeInsets.only(top: d(1)),
              decoration: BoxDecoration(
                color: checked ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(d(6)),
                border: Border.all(
                  color: checked ? AppColors.primary : (hasError ? AppColors.error : const Color(0xFFD6D6D6)),
                  width: 1.5,
                ),
              ),
              child: checked ? Icon(Icons.check, size: d(14), color: Colors.white) : null,
            ),
            SizedBox(width: d(12)),
            Expanded(
              child: Text(text, style: AppText.inter(context, 12, height: 1.4)),
            ),
          ],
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
