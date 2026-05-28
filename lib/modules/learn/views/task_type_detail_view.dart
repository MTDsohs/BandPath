import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/progress/mastery_bar.dart';
import '../../../core/widgets/states/app_loading.dart';
import '../../../core/widgets/states/empty_state.dart';
import '../controllers/task_type_detail_controller.dart';
import '../widgets/section_accordion.dart';

class TaskTypeDetailView extends GetView<TaskTypeDetailController> {
  const TaskTypeDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final detail = controller.detail.value;
      if (controller.isLoading.value) {
        return const Scaffold(
          body: AppLoading(message: 'Loading task type...'),
        );
      }
      if (detail == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(
            title: 'Task type not found',
            message:
                'No published Firestore content is available for this task type.',
          ),
        );
      }

      final task = detail.task;
      final levelColor = _levelColor(task.level);
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Get.back(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                task.skill,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    detail.overview,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      const Icon(
                        Icons.menu_book_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${task.lessonCount} lessons',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: AppSizes.lg),
                      const Icon(
                        Icons.adjust,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.level,
                        style: TextStyle(
                          color: levelColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),
                  MasteryBar(value: task.mastery, label: 'Your mastery'),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            SectionAccordion(
              title: 'Strategy',
              isExpanded: controller.isStrategyExpanded,
              onToggle: controller.toggleStrategy,
              child:
                  detail.strategySteps.isEmpty
                      ? const _EmptySection(
                        message: 'No strategy resources published yet.',
                      )
                      : Column(
                        children:
                            detail.strategySteps
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSizes.md,
                                    ),
                                    child: _StepItem(
                                      number: item.number,
                                      title: item.title,
                                      description: item.description,
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
            ),
            const Divider(height: 1, color: AppColors.border),
            SectionAccordion(
              title: 'Common traps',
              isExpanded: controller.isTrapsExpanded,
              onToggle: controller.toggleTraps,
              child:
                  detail.commonTraps.isEmpty
                      ? const _EmptySection(
                        message: 'No trap resources published yet.',
                      )
                      : Column(
                        children:
                            detail.commonTraps
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSizes.md,
                                    ),
                                    child: _TrapItem(
                                      title: item.title,
                                      description: item.description,
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
            ),
            const Divider(height: 1, color: AppColors.border),
            SectionAccordion(
              title: 'Worked example',
              isExpanded: controller.isExampleExpanded,
              onToggle: controller.toggleExample,
              child:
                  detail.workedExample.passage.isEmpty &&
                          detail.workedExample.question.isEmpty
                      ? const _EmptySection(
                        message: 'No worked example published yet.',
                      )
                      : _WorkedExampleCard(
                        passage: detail.workedExample.passage,
                        question: detail.workedExample.question,
                        answer: detail.workedExample.answer,
                        explanation: detail.workedExample.explanation,
                      ),
            ),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppSizes.lg),
            const Text(
              'Lessons',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            if (detail.lessons.isEmpty)
              const _EmptySection(message: 'No lessons published yet.')
            else
              ...detail.lessons.map(
                (lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.md),
                  child: AppCard(
                    onTap:
                        () => Get.toNamed(
                          AppRoutes.exercise,
                          arguments: {
                            'taskTypeId': task.id,
                            'lessonId': lesson.id,
                            'exerciseId': lesson.exerciseId,
                          },
                        ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.lg,
                      vertical: AppSizes.md,
                    ),
                    child: Row(
                      children: [
                        _LessonStatusDot(
                          completed: lesson.completed,
                          inProgress: lesson.progress > 0 && !lesson.completed,
                        ),
                        const SizedBox(width: AppSizes.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          lesson.durationLabel,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSizes.xl),
          ],
        ),
      );
    });
  }

  Color _levelColor(String level) {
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
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      backgroundColor: AppColors.surfaceSoft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.border,
            child: Text(
              number,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      backgroundColor: AppColors.surfaceSoft,
      child: Text(
        message,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}

class _TrapItem extends StatelessWidget {
  const _TrapItem({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSizes.md),
      backgroundColor: AppColors.warning.withValues(alpha: 0.1),
      borderColor: AppColors.warning.withValues(alpha: 0.2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkedExampleCard extends StatelessWidget {
  const _WorkedExampleCard({
    required this.passage,
    required this.question,
    required this.answer,
    required this.explanation,
  });

  final String passage;
  final String question;
  final String answer;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PASSAGE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(passage, style: const TextStyle(fontStyle: FontStyle.italic)),
          const SizedBox(height: AppSizes.lg),
          const Text(
            'QUESTION',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(question),
          const SizedBox(height: AppSizes.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.secondary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Text(
              'Correct answer: $answer',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            explanation,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _LessonStatusDot extends StatelessWidget {
  const _LessonStatusDot({required this.completed, required this.inProgress});

  final bool completed;
  final bool inProgress;

  @override
  Widget build(BuildContext context) {
    final color =
        completed
            ? AppColors.success
            : inProgress
            ? AppColors.warning
            : AppColors.surface;
    final border = completed || inProgress ? color : AppColors.textMuted;

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
    );
  }
}
