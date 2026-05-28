import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../data/models/exercise_model.dart';
import '../controllers/exercise_controller.dart';

// --- WIDGET 1: QUESTION GRID ---
class ExerciseQuestionGrid extends GetView<ExerciseController> {
  const ExerciseQuestionGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: controller.toggleGrid,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
            child: Obx(
              () => Text(
                controller.isQuestionGridVisible.value
                    ? 'Hide questions'
                    : 'Show all questions',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
        Obx(
          () => AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child:
                controller.isQuestionGridVisible.value
                    ? Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          controller.questions
                              .map((q) => _buildGridItem(q.id))
                              .toList(),
                    )
                    : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _buildGridItem(int id) {
    return Obx(() {
      bool isAnswered = controller.answers.containsKey(id);
      bool isFlagged = controller.flags[id] ?? false;

      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color:
              isAnswered
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.surface,
          border: Border.all(
            color: isAnswered ? AppColors.success : AppColors.border,
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$id',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isAnswered ? AppColors.success : AppColors.textPrimary,
              ),
            ),
            if (isFlagged)
              const Positioned(
                top: 2,
                right: 2,
                child: Icon(Icons.flag, size: 10, color: AppColors.warning),
              ),
          ],
        ),
      );
    });
  }
}

// --- WIDGET 2: THANH CHUYỂN TAB ---
class ExerciseTabBar extends GetView<ExerciseController> {
  const ExerciseTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabButton(0, 'Passage')),
          Expanded(child: _buildTabButton(1, 'Questions')),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String title) {
    return Obx(() {
      bool isSelected = controller.selectedTabIndex.value == index;
      return InkWell(
        onTap: () => controller.setTab(index),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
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
}

// --- WIDGET 3: FULL QUESTION LIST ---
class ExerciseQuestionList extends GetView<ExerciseController> {
  const ExerciseQuestionList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: controller.questions.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSizes.lg),
      itemBuilder: (context, index) {
        final q = controller.questions[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question ${q.id}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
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
                  IconButton(
                    onPressed: () => controller.toggleFlag(q.id),
                    icon: Obx(
                      () => Icon(
                        (controller.flags[q.id] ?? false)
                            ? Icons.flag
                            : Icons.flag_outlined,
                        color:
                            (controller.flags[q.id] ?? false)
                                ? AppColors.warning
                                : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              if (q.isShortAnswer)
                _ShortAnswerInput(
                  question: q,
                  initialAnswer: controller.answers[q.id] ?? '',
                  onChanged: (value) => controller.enterTextAnswer(q.id, value),
                )
              else if (q.isUnsupportedLearnerType)
                _UnsupportedQuestionType(questionType: q.questionType)
              else
                ...q.options.map(
                  (option) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.sm),
                    child: _buildOptionBtn(q.id, option),
                  ),
                ),
              const SizedBox(height: AppSizes.md),
              Obx(() {
                final isHintVisible = controller.isHintVisible(q);
                final hintText =
                    q.hint.trim().isEmpty
                        ? 'No hint available for this question.'
                        : q.hint.trim();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => controller.toggleHint(q),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.md,
                          vertical: AppSizes.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusMd,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isHintVisible
                                  ? Icons.expand_less
                                  : Icons.lightbulb_outline,
                              size: 16,
                              color: AppColors.info,
                            ),
                            const SizedBox(width: AppSizes.xs),
                            Text(
                              isHintVisible ? 'Hide hint' : 'Show hint',
                              style: const TextStyle(
                                color: AppColors.info,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 180),
                      child:
                          isHintVisible
                              ? Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSizes.sm,
                                ),
                                child: _HintPanel(text: hintText),
                              )
                              : const SizedBox.shrink(),
                    ),
                  ],
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOptionBtn(int qId, String optionText) {
    return Obx(() {
      bool isSelected = controller.answers[qId] == optionText;
      return InkWell(
        onTap: () => controller.selectAnswer(qId, optionText),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: AppSizes.lg,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.surface,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Text(
            optionText,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      );
    });
  }
}

class _ShortAnswerInput extends StatefulWidget {
  const _ShortAnswerInput({
    required this.question,
    required this.initialAnswer,
    required this.onChanged,
  });

  final ExerciseQuestionModel question;
  final String initialAnswer;
  final ValueChanged<String> onChanged;

  @override
  State<_ShortAnswerInput> createState() => _ShortAnswerInputState();
}

class _ShortAnswerInputState extends State<_ShortAnswerInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAnswer);
  }

  @override
  void didUpdateWidget(covariant _ShortAnswerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialAnswer != widget.initialAnswer &&
        _controller.text != widget.initialAnswer) {
      _controller.text = widget.initialAnswer;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final instruction = widget.question.wordLimitInstruction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (instruction.isNotEmpty) ...[
          Text(
            instruction,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
        ],
        TextField(
          controller: _controller,
          onChanged: widget.onChanged,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            hintText: 'Type your answer',
            prefixIcon: Icon(Icons.edit_outlined),
          ),
        ),
      ],
    );
  }
}

class _UnsupportedQuestionType extends StatelessWidget {
  const _UnsupportedQuestionType({required this.questionType});

  final String questionType;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.22)),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Text(
              'This question type is not supported in the learner app yet: $questionType.',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _HintPanel extends StatelessWidget {
  const _HintPanel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.18)),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lightbulb_outline, size: 16, color: AppColors.info),
              SizedBox(width: AppSizes.xs),
              Text(
                'Hint',
                style: TextStyle(
                  color: AppColors.info,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
