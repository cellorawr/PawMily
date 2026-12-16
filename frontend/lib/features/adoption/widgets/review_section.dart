import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/design_scale.dart';

/// Satu kelompok baris ringkasan jawaban. [onEdit] null = tanpa tombol Edit.
class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key, required this.title, required this.rows, this.onEdit, this.last = false});

  final String title;
  final List<List<String>> rows;
  final VoidCallback? onEdit;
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
              if (onEdit != null)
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
