import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../chips/app_chip.dart';
import '../chips/skill_chip.dart';
import '../progress/mastery_bar.dart';
import 'app_card.dart';

class AppTaskTypeCard extends StatelessWidget {
  const AppTaskTypeCard({
    super.key,
    required this.title,
    required this.description,
    required this.skill,
    this.level,
    this.mastery,
    this.onTap,
  });

  final String title;
  final String description;
  final String skill;
  final String? level;
  final double? mastery;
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
              if (level != null) ...[
                const SizedBox(width: AppSizes.sm),
                AppChip(text: level!, type: AppChipType.neutral),
              ],
              const Spacer(),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            description,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (mastery != null) ...[
            const SizedBox(height: AppSizes.md),
            MasteryBar(value: mastery!, label: 'Mastery'),
          ],
        ],
      ),
    );
  }
}
