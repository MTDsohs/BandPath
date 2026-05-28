import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../controllers/review_controller.dart';

// 1. Question selector row on the detail screen.
class ReviewNumberSelector extends GetView<ReviewController> {
  const ReviewNumberSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      child: Obx(
        () => Row(
          children: List.generate(controller.questions.length, (index) {
            final q = controller.questions[index];
            final isSelected = controller.currentReviewIndex.value == index;
            final userAns = q.userAnswer ?? controller.userAnswers[q.id];
            final isCorrect = q.isCorrect;

            Color bgColor;
            Color textColor;

            if (userAns == null) {
              bgColor = AppColors.surfaceSoft; // Chưa làm
              textColor = AppColors.textSecondary;
            } else {
              bgColor = isCorrect ? AppColors.success : AppColors.danger;
              textColor = Colors.white;
            }

            return GestureDetector(
              onTap: () => controller.currentReviewIndex.value = index,
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected ? bgColor : bgColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.black : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// 2. Box giải thích AI Insight
class ReviewAIInsightBox extends StatelessWidget {
  const ReviewAIInsightBox({
    super.key,
    required this.title,
    this.desc,
    this.phrase,
    this.evidence,
  });

  final String title;
  final String? desc;
  final String? phrase;
  final String? evidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AppColors.secondary,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          if (desc != null)
            Text(
              desc!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),

          if ((phrase?.trim().isNotEmpty ?? false)) ...[
            const Text(
              'Question phrase',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              '"$phrase"',
              style: const TextStyle(
                fontStyle: FontStyle.italic,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
          if ((evidence?.trim().isNotEmpty ?? false)) ...[
            const Text(
              'Passage evidence',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.secondary, width: 3),
                ),
              ),
              child: Text(
                evidence ?? '',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
