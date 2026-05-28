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
import '../widgets/review_widgets.dart';

class ReviewDetailView extends GetView<ReviewController> {
  const ReviewDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(body: AppLoading(message: 'Loading review...'));
      }

      if (controller.questions.isEmpty) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Get.back(),
            ),
            backgroundColor: AppColors.background,
            elevation: 0,
          ),
          body: const EmptyState(
            title: 'No review detail',
            message: 'No answers are available for this session.',
          ),
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.autoGenerateMissingAiReviews();
      });

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Get.back(),
          ),
          title: Obx(
            () => Column(
              children: [
                const Text(
                  'Review',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  controller.hasMultipleParts
                      ? 'Part ${controller.currentPartIndex.value + 1}/${controller.partResults.length} · Question ${controller.currentReviewIndex.value + 1} of ${controller.questions.length}'
                      : 'Question ${controller.currentReviewIndex.value + 1} of ${controller.questions.length}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // 1. Question selector row
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
              child: const ReviewNumberSelector(),
            ),
            if (controller.hasMultipleParts)
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  0,
                  AppSizes.lg,
                  AppSizes.md,
                ),
                child: const _ReviewPartSelector(),
              ),
            if (controller.isAutoGeneratingAiReviews.value)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.sm,
                  AppSizes.lg,
                  0,
                ),
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.08),
                  border: Border.all(
                    color: AppColors.secondary.withValues(alpha: 0.2),
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: AppSizes.sm),
                    Expanded(
                      child: Text(
                        'Generating Llama AI reviews for wrong answers...',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // 2. TabBar (Passage / Your Answers)
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.lg,
                vertical: AppSizes.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Row(
                  children: [
                    Expanded(child: _buildTabBtn(0, 'Passage')),
                    Expanded(child: _buildTabBtn(1, 'Your Answers')),
                  ],
                ),
              ),
            ),

            // 3. Nội dung chính
            Expanded(
              child: Obx(() {
                if (controller.reviewTabIndex.value == 0) {
                  return _buildPassageTab();
                } else {
                  return _buildAnswerTab();
                }
              }),
            ),
            if (controller.hasMultipleParts)
              Container(
                padding: const EdgeInsets.all(AppSizes.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: AppButton(
                  text:
                      controller.currentPartIndex.value <
                              controller.partResults.length - 1
                          ? 'Next Part'
                          : 'Finish Review',
                  onPressed: controller.nextReviewPartOrFinish,
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildTabBtn(int index, String title) {
    return Obx(() {
      final isSelected = controller.reviewTabIndex.value == index;
      return GestureDetector(
        onTap: () => controller.reviewTabIndex.value = index,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                      ),
                    ]
                    : [],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color:
                    isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    });
  }

  // --- Tab 1: Bài đọc ---
  Widget _buildPassageTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.passageTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              controller.passageContent,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Tab 2: Chữa bài chi tiết ---
  Widget _buildAnswerTab() {
    if (controller.questions.isEmpty) {
      return const Center(child: Text('No review data available.'));
    }

    final q = controller.questions[controller.currentReviewIndex.value];
    final userAns = q.userAnswer ?? controller.userAnswers[q.id];
    final isCorrect = q.isCorrect;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        children: [
          // Question
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Q${q.id}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  q.text,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // So sánh đáp án
          Row(
            children: [
              Expanded(
                child: _buildAnswerBox(
                  'Your answer',
                  userAns ?? 'No answer',
                  isCorrect ? AppColors.success : AppColors.danger,
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: _buildAnswerBox(
                  'Correct answer',
                  q.correctAnswer,
                  AppColors.success,
                ),
              ),
            ],
          ),

          // Khối AI Insight (Chỉ hiện khi làm sai hoặc bỏ trống)
          if (!isCorrect) ...[
            const SizedBox(height: AppSizes.lg),
            _buildAiReviewSection(q),
          ],
        ],
      ),
    );
  }

  Widget _buildAiReviewSection(ReviewQuestionResultModel q) {
    final isGenerating = controller.generatingAnswerIds.contains(q.answerId);
    if (isGenerating || q.aiReviewStatus == 'loading') {
      return const AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AiReviewHeader(status: 'Generating with Llama 3.3 70B'),
            SizedBox(height: AppSizes.md),
            AppLoading(message: 'Generating AI insight...'),
          ],
        ),
      );
    }

    if (q.aiReviewStatus == 'completed' && q.aiReview?.hasContent == true) {
      final review = q.aiReview!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCard(child: _AiReviewHeader(status: 'Completed')),
          const SizedBox(height: AppSizes.md),
          if (review.summary.trim().isNotEmpty) ...[
            ReviewAIInsightBox(title: 'AI SUMMARY', desc: review.summary),
            const SizedBox(height: AppSizes.md),
          ],
          if (review.errorLabels.isNotEmpty) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ERROR LABELS',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Wrap(
                    spacing: AppSizes.xs,
                    runSpacing: AppSizes.xs,
                    children:
                        review.errorLabels
                            .map(
                              (label) => Chip(
                                label: Text(
                                  label.name.isEmpty ? label.id : label.name,
                                ),
                                backgroundColor: AppColors.surfaceSoft,
                                side: const BorderSide(color: AppColors.border),
                              ),
                            )
                            .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
          ReviewAIInsightBox(
            title: 'WHY THIS WAS WRONG',
            desc:
                review.whyWrong.trim().isNotEmpty
                    ? review.whyWrong
                    : q.whyWrong,
          ),
          const SizedBox(height: AppSizes.md),
          if (review.clueMapping.hasContent)
            ReviewAIInsightBox(
              title: 'CLUE MAPPING',
              phrase: review.clueMapping.questionPhrase,
              evidence: review.clueMapping.passageEvidence,
              desc: review.clueMapping.explanation,
            )
          else if (q.cluePhrase.isNotEmpty || q.clueEvidence.isNotEmpty)
            ReviewAIInsightBox(
              title: 'CLUE MAPPING',
              phrase: q.cluePhrase,
              evidence: q.clueEvidence,
            ),
          if (review.nextPracticeSuggestion.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.md),
            ReviewAIInsightBox(
              title: 'NEXT PRACTICE',
              desc: review.nextPracticeSuggestion,
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (q.aiReviewStatus == 'failed') ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _AiReviewHeader(status: 'Failed'),
                const SizedBox(height: AppSizes.md),
                const Text(
                  'AI insight failed',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  q.aiReviewError?.trim().isNotEmpty == true
                      ? q.aiReviewError!
                      : 'Please try again.',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.md),
                AppButton(
                  text: 'Retry',
                  type: AppButtonType.outline,
                  icon: Icons.refresh,
                  onPressed: controller.generateAiReviewForCurrentAnswer,
                ),
              ],
            ),
          ),
          if (q.whyWrong.trim().isNotEmpty) ...[
            const SizedBox(height: AppSizes.md),
            ReviewAIInsightBox(title: 'FALLBACK EXPLANATION', desc: q.whyWrong),
          ],
          if (q.cluePhrase.isNotEmpty || q.clueEvidence.isNotEmpty) ...[
            const SizedBox(height: AppSizes.md),
            ReviewAIInsightBox(
              title: 'FALLBACK CLUE MAPPING',
              phrase: q.cluePhrase,
              evidence: q.clueEvidence,
            ),
          ],
        ] else ...[
          const AppCard(child: _AiReviewHeader(status: 'Not generated yet')),
          const SizedBox(height: AppSizes.md),
          AppButton(
            text: 'Generate AI Insight',
            type: AppButtonType.outline,
            icon: Icons.auto_awesome,
            onPressed: controller.generateAiReviewForCurrentAnswer,
          ),
        ],
      ],
    );
  }

  Widget _buildAnswerBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                color == AppColors.success
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AiReviewHeader extends StatelessWidget {
  const _AiReviewHeader({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          ),
          child: const Icon(
            Icons.auto_awesome,
            color: AppColors.secondary,
            size: 18,
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LLAMA AI REVIEW',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Model: Llama 3.3 70B Versatile',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
        Chip(
          label: Text(status),
          backgroundColor: AppColors.surfaceSoft,
          side: const BorderSide(color: AppColors.border),
        ),
      ],
    );
  }
}

class _ReviewPartSelector extends GetView<ReviewController> {
  const _ReviewPartSelector();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        children: List.generate(controller.partResults.length, (index) {
          final isSelected = index == controller.currentPartIndex.value;
          return Expanded(
            child: InkWell(
              onTap: () => controller.selectReviewPart(index),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: Container(
                margin: EdgeInsets.only(
                  right:
                      index == controller.partResults.length - 1
                          ? 0
                          : AppSizes.xs,
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color:
                      isSelected
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Part ${index + 1}',
                    style: TextStyle(
                      color:
                          isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
