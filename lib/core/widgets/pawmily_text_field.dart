import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';

/// Field PawMily: label di luar field, ikon di kiri, placeholder singkat,
/// error text di bawah field hanya saat validasi gagal.
class PawMilyTextField extends StatefulWidget {
  const PawMilyTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  State<PawMilyTextField> createState() => _PawMilyTextFieldState();
}

class _PawMilyTextFieldState extends State<PawMilyTextField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      initialValue: widget.controller.text,
      builder: (state) {
        final hasError = state.hasError;
        final borderColor = hasError
            ? AppColors.error
            : (_focus.hasFocus ? AppColors.primary : AppColors.fieldBorder);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: context.dp(1)),
              child: Text(widget.label, style: AppText.label(context)),
            ),
            SizedBox(height: context.dp(10)),
            Container(
              height: context.dp(53),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(context.dp(16)),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                children: [
                  SizedBox(width: context.dp(12)),
                  Icon(
                    widget.icon,
                    size: context.dp(24),
                    color: AppColors.muted,
                  ),
                  SizedBox(width: context.dp(10)),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focus,
                      obscureText: widget.obscureText,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      autofillHints: widget.autofillHints,
                      onSubmitted: widget.onSubmitted,
                      onChanged: state.didChange,
                      cursorColor: AppColors.primary,
                      style: AppText.input(context),
                      decoration: InputDecoration.collapsed(
                        hintText: widget.hint,
                        hintStyle: AppText.hint(context),
                      ),
                    ),
                  ),
                  SizedBox(width: context.dp(12)),
                ],
              ),
            ),
            if (hasError)
              Padding(
                padding: EdgeInsets.only(top: context.dp(6), left: context.dp(4)),
                child: Text(state.errorText!, style: AppText.error(context)),
              ),
          ],
        );
      },
    );
  }
}
