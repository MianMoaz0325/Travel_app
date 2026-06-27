import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Small stat tile on the destination detail screen — e.g. "4D / 5N",
/// "Island", "2087 reviews".
class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppColors.primaryBlue),
            const SizedBox(height: 6),
            Text(value, style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            )),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
