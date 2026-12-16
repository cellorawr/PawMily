import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';

/// Search bar pill putih. Di Home dipakai sebagai tombol ([readOnly] + [onTap]),
/// di Explore sebagai input sungguhan.
class PawSearchBar extends StatelessWidget {
  const PawSearchBar({
    super.key,
    required this.width,
    required this.height,
    this.controller,
    this.readOnly = false,
    this.autofocus = false,
    this.onTap,
    this.onChanged,
  });

  final double width;
  final double height;
  final TextEditingController? controller;
  final bool readOnly;
  final bool autofocus;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.dp(width),
      height: context.dp(height),
      padding: EdgeInsets.only(left: context.dp(14), right: context.dp(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.dp(height / 2)),
        border: Border.all(color: AppColors.searchBorder, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: context.dp(24), color: AppColors.iconGray),
          SizedBox(width: context.dp(7)),
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              autofocus: autofocus,
              onTap: onTap,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              cursorColor: AppColors.primary,
              style: AppText.inter(context, 15),
              decoration: InputDecoration.collapsed(
                hintText: 'Search pets, breeds...',
                hintStyle: AppText.inter(context, 15, color: AppColors.iconGray),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
