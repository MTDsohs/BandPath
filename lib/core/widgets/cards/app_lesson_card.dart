import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../chips/skill_chip.dart';
import '../progress/progress_bar.dart';
import 'app_card.dart';

class AppLessonCard extends StatelessWidget {
  const AppLessonCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.skill,
    this.durationLabel,
    this.progress,
    this.isCompleted = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String skill;
  final String? durationLabel;
  final double? progress;
  final bool isCompleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkillChip(skill: skill),
              const Spacer(),
              if (isCompleted)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 20,
                ),
              if (!isCompleted && durationLabel != null)
                Text(
                  durationLabel!,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (progress != null) ...[
            const SizedBox(height: AppSizes.md),
            ProgressBar(value: progress!),
          ],
        ],
      ),
    );
  }
}
