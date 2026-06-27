import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/package_model.dart';

/// Row item used in the "All Packages" list (thumbnail + title + rating +
/// price, with a small circular forward affordance on the right).
class PackageCard extends StatelessWidget {
  const PackageCard({super.key, required this.package, required this.onTap});

  final PackageModel package;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          boxShadow: [AppColors.softShadow(opacity: 0.05)],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: CachedNetworkImage(
                imageUrl: package.imageUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 64,
                  height: 64,
                  color: AppColors.surfaceMuted,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(package.title, style: AppTextStyles.h4),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.star, size: 15),
                      const SizedBox(width: 3),
                      Text(
                        '${package.rating} (${package.reviewCount})',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('\$${package.pricePerPerson.toStringAsFixed(0)}', style: AppTextStyles.price),
                Text('/ person', style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
