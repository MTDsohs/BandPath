import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../chips/app_chip.dart';
import 'app_card.dart';

class AppActionCard extends StatelessWidget {
  const AppActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.label,
    this.trailingText,
    this.accentColor = AppColors.primary,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData? icon;
  final String? label;
  final String? trailingText;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Icon(icon ?? Icons.arrow_forward, color: accentColor),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (label != null)
                      AppChip(text: label!, type: AppChipType.info),
                  ],
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (trailingText != null) ...[
            const SizedBox(width: AppSizes.sm),
            Text(
              trailingText!,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
