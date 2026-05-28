import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/states/app_loading.dart';
import '../../../core/widgets/states/empty_state.dart';
import '../../../data/models/review_result_model.dart';
import '../controllers/review_controller.dart';

class ReviewResultView extends GetView<ReviewController> {
  const ReviewResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(body: AppLoading(message: 'Building result...'));
      }

      if (controller.currentResult == null) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Results'),
            backgroundColor: AppColors.background,
            elevation: 0,
          ),
          body: const EmptyState(
            title: 'No review result',
            message: 'No completed Firestore session is available yet.',
          ),
        );
      }

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Obx(
            () => Text(
              controller.reviewTitle.value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: AppColors.background,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              children: [
                AppCard(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSizes.lg),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            height: 140,
                            child: CircularProgressIndicator(
                              value: controller.accuracy,
                              strokeWidth: 12,
                              backgroundColor: AppColors.border,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.warning,
                              ),
                            ),
                          ),
                          Column(
                            children: [
                              Text(
                                '${(controller.accuracy * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Text(
                                'Accuracy',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.xl),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: AppSizes.lg),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricBlock(
                              icon: Icons.assignment_turned_in,
                              color: AppColors.danger,
                              value:
                                  '${controller.correctCount}/${controller.totalQuestions}',
                              label: 'Correct answers',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 50,
                            color: AppColors.border,
                          ),
                          Expanded(
                            child: _MetricBlock(
                              icon: Icons.timer_outlined,
                              color: AppColors.primary,
                              value: controller.timeString,
                              label: 'Time spent',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.xl),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'Review answers',
                              type: AppButtonType.outline,
                              onPressed: controller.goToReviewDetail,
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          Expanded(
                            child: AppButton(
                              text: 'Retry',
                              onPressed: controller.retryExercise,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (controller.hasMultipleParts) ...[
                  const SizedBox(height: AppSizes.lg),
                  Expanded(
                    child: ListView.separated(
                      itemCount: controller.partResults.length,
                      separatorBuilder:
                          (_, __) => const SizedBox(height: AppSizes.md),
                      itemBuilder: (context, index) {
                        final part = controller.partResults[index];
                        return _PartResultCard(index: index, part: part);
                      },
                    ),
                  ),
                ] else
                  const Spacer(),
                AppButton(
                  text: 'Confirm',
                  onPressed: controller.confirmAndFinish,
                ),
                const SizedBox(height: AppSizes.md),
                TextButton(
                  onPressed: controller.goHome,
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}

class _PartResultCard extends StatelessWidget {
  const _PartResultCard({required this.index, required this.part});

  final int index;
  final ReviewResultModel part;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${part.correctCount}/${part.questions.length} correct',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${(part.accuracy * 100).round()}%',
            style: const TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
