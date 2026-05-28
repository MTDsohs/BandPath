import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../progress/progress_bar.dart';
import 'app_card.dart';

class AppProgressSnapshotCard extends StatelessWidget {
  const AppProgressSnapshotCard({
    super.key,
    required this.title,
    required this.primaryMetric,
    required this.subtitle,
    required this.progress,
    this.onTap,
  });

  final String title;
  final String primaryMetric;
  final String subtitle;
  final double progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            primaryMetric,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.md),
          ProgressBar(value: progress),
        ],
      ),
    );
  }
}
