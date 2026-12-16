import 'paw_image.dart';
import 'package:flutter/material.dart';

import '../data/pet.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';

/// Kartu ringkas hewan (foto 50x50, nama, "Dog · Male · 4 Month") di atas
/// halaman Adoption application dan Health record.
class PetMiniCard extends StatelessWidget {
  const PetMiniCard({super.key, required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    double d(double v) => context.dp(v);
    return Container(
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
                  '${pet.species} · ${pet.genderLabel} · ${pet.ageShort}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.inter(context, 12, color: AppColors.muted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
