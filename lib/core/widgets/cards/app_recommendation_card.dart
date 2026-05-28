import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../buttons/app_button.dart';
import 'app_card.dart';

class AppRecommendationCard extends StatelessWidget {
  const AppRecommendationCard({
    super.key,
    required this.title,
    required this.description,
    required this.buttonText,
    this.badge,
    this.icon = Icons.auto_awesome,
    this.onPressed,
  });

  final String title;
  final String description;
  final String buttonText;
  final String? badge;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.primary.withValues(alpha: 0.06),
      borderColor: AppColors.primary.withValues(alpha: 0.14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (badge != null)
                Text(
                  badge!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            description,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.lg),
          AppButton(text: buttonText, onPressed: onPressed),
        ],
      ),
    );
  }
}
