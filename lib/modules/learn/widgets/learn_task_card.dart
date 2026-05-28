import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_card.dart';

class LearnTaskCard extends StatelessWidget {
  const LearnTaskCard({
    super.key,
    required this.title,
    required this.lessonCount,
    required this.level,
    required this.mastery,
    required this.description,
    this.onTap,
  });

  final String title;
  final int lessonCount;
  final String level;
  final double mastery;
  final String description;
  final VoidCallback? onTap;

  Color _getLevelColor() {
    switch (level) {
      case 'Beginner':
        return AppColors.success;
      case 'Intermediate':
        return AppColors.warning;
      case 'Advanced':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getMasteryColor(double normalizedMastery) {
    if (normalizedMastery < 0.40) return Colors.orange;
    if (normalizedMastery < 0.70) return AppColors.primary;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    final normalizedMastery = _normalizedMastery(mastery);
    final masteryPercent = (normalizedMastery * 100).round();

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          if (description.isNotEmpty) ...[
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.35,
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
          Row(
            children: [
              Text(
                '$lessonCount lessons',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Text(' • ', style: TextStyle(color: AppColors.textMuted)),
              Text(
                level,
                style: TextStyle(
                  color: _getLevelColor(),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mastery',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                '$masteryPercent%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: normalizedMastery,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getMasteryColor(normalizedMastery),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _normalizedMastery(double value) {
    if (value.isNaN || value.isInfinite) return 0;
    final normalized = value > 1 ? value / 100 : value;
    return normalized.clamp(0.0, 1.0).toDouble();
  }
}
