import 'paw_image.dart';
import 'package:flutter/material.dart';

import '../data/pet.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../utils/design_scale.dart';
import '../../features/pet/screens/pet_detail_screen.dart';
import 'like_button.dart';

class _PetLocation extends StatelessWidget {
  const _PetLocation(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_on_outlined, size: context.dp(15), color: AppColors.primary),
        SizedBox(width: context.dp(1)),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.inter(context, 11, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}

/// Kartu besar "Recomended For You": foto penuh + panel info putih di bawah.
/// [photoHeight] bergantian 209 / 223 agar tersusun masonry seperti Figma.
class PetGridCard extends StatelessWidget {
  const PetGridCard({super.key, required this.pet, required this.photoHeight, this.onTap});

  final Pet pet;
  final double photoHeight;
  final VoidCallback? onTap;

  static const double width = 182;
  static const double panelHeight = 92;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.dp(20));
    return GestureDetector(
      onTap: onTap ?? () => PetDetailScreen.open(context, pet),
      child: Container(
        width: context.dp(width),
        height: context.dp(photoHeight + panelHeight),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: r,
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 2, offset: Offset(0, 1.5)),
          ],
        ),
        child: ClipRRect(
          borderRadius: r,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: context.dp(photoHeight + 24),
                child: PawImage(
                  pet.featuredPhoto ?? pet.photo,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: context.dp(panelHeight),
                child: Container(
                  padding: EdgeInsets.fromLTRB(context.dp(10), context.dp(13.1), context.dp(8), 0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(context.dp(20))),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(context, 16, weight: FontWeight.w700),
                      ),
                      SizedBox(height: context.dp(5.4)),
                      Text(
                        pet.breedAge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(context, 13, color: AppColors.muted),
                      ),
                      SizedBox(height: context.dp(8.8)),
                      _PetLocation(pet.location),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: context.dp(13),
                right: context.dp(7),
                child: LikeButton(petId: pet.id, size: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu kecil horizontal (Near You dan Explore): tinggi 110.
class PetListCard extends StatelessWidget {
  const PetListCard({super.key, required this.pet, this.onTap});

  final Pet pet;
  final VoidCallback? onTap;

  static const double height = 110;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => PetDetailScreen.open(context, pet),
      child: Container(
        height: context.dp(height),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(context.dp(22)),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 3.5),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(context.dp(20)),
              child: PawImage(
                pet.photo,
                width: context.dp(122),
                height: context.dp(height),
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: context.dp(17)),
            Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.only(top: context.dp(17.1)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(context, 20, weight: FontWeight.w700),
                      ),
                      SizedBox(height: context.dp(5.6)),
                      Text(
                        pet.breedAge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.inter(context, 13, color: AppColors.muted),
                      ),
                      SizedBox(height: context.dp(12.9)),
                      _PetLocation(pet.location),
                    ],
                  ),
                ),
              ),
            ),
            LikeButton(petId: pet.id, size: 33, bordered: true),
            SizedBox(width: context.dp(17)),
          ],
        ),
      ),
    );
  }
}
