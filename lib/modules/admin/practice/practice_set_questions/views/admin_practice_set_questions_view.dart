import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/practice_set_question_link_model.dart';
import 'package:bandpath/data/models/question_model.dart';
import 'package:bandpath/modules/admin/practice/practice_set_questions/controllers/admin_practice_set_questions_controller.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminPracticeSetQuestionsView
    extends GetView<AdminPracticeSetQuestionsController> {
  const AdminPracticeSetQuestionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.practiceSet.value == null) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading question mapping...'),
        );
      }
      if (controller.errorMessage.value.isNotEmpty &&
          controller.practiceSet.value == null) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load question mapping',
            message: controller.errorMessage.value,
            onRetry: controller.loadMapping,
          ),
        );
      }

      final set = controller.practiceSet.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Question Mapping',
            subtitle:
                set == null
                    ? 'Attach questions to practice set.'
                    : '${set.title} - ${set.skill} - ${set.questionCount} questions',
            actions: [
              AppButton(
                text: 'Back to practice sets',
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 42,
                onPressed:
                    () => Get.find<AdminShellController>().setPage(
                      AppRoutes.adminPracticeSets,
                    ),
              ),
            ],
          ),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Mapping action failed',
              message: controller.errorMessage.value,
            ),
          ],
          if (controller.actionMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            InfoCallout(
              title: 'Saved',
              message: controller.actionMessage.value,
              icon: Icons.check_circle_outline,
            ),
          ],
          const SizedBox(height: AppSizes.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 1000;
              final mapped = _MappedQuestionsCard(controller: controller);
              final available = _AvailableQuestionsCard(controller: controller);
              if (!isWide) {
                return Column(
                  children: [
                    mapped,
                    const SizedBox(height: AppSizes.lg),
                    available,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: mapped),
                  const SizedBox(width: AppSizes.lg),
                  Expanded(flex: 2, child: available),
                ],
              );
            },
          ),
        ],
      );
    });
  }
}

class _MappedQuestionsCard extends StatelessWidget {
  const _MappedQuestionsCard({required this.controller});

  final AdminPracticeSetQuestionsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSizes.lg),
            child: Text(
              'Mapped questions',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ),
          if (controller.links.isEmpty)
            const SizedBox(
              height: 260,
              child: EmptyState(
                title: 'No mapped questions',
                message: 'Add questions from the bank on the right.',
                icon: Icons.playlist_add_outlined,
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: controller.reorderQuestion,
              itemCount: controller.links.length,
              itemBuilder: (context, index) {
                final link = controller.links[index];
                final question = controller.questionForLink(link);
                return _MappedQuestionTile(
                  key: ValueKey(link.id),
                  index: index,
                  link: link,
                  question: question,
                  onRemove: () => _confirmRemove(context, link),
                );
              },
            ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    PracticeSetQuestionLinkModel link,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Remove question?',
      message: 'This updates the order and question count.',
      confirmText: 'Remove',
      isDanger: true,
    )) {
      await controller.removeQuestion(link.id);
    }
  }
}

class _MappedQuestionTile extends StatelessWidget {
  const _MappedQuestionTile({
    super.key,
    required this.index,
    required this.link,
    required this.question,
    required this.onRemove,
  });

  final int index;
  final PracticeSetQuestionLinkModel link;
  final QuestionModel? question;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = question?.text ?? link.questionText;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: ListTile(
        leading: CircleAvatar(child: Text('${index + 1}')),
        title: Text(
          text.isEmpty ? link.questionId : text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Wrap(
          spacing: AppSizes.sm,
          children: [
            AppChip(
              text: question?.skill ?? link.skill,
              type: AppChipType.info,
            ),
            AppChip(text: question?.questionType ?? 'question'),
            Text(
              link.questionId,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
        trailing: Wrap(
          spacing: AppSizes.xs,
          children: [
            const Icon(Icons.drag_handle),
            IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _AvailableQuestionsCard extends StatelessWidget {
  const _AvailableQuestionsCard({required this.controller});

  final AdminPracticeSetQuestionsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Question bank',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          const SizedBox(height: AppSizes.md),
          AppTextField(
            controller: controller.searchController,
            hint: 'Search available questions',
            prefixIcon: Icons.search,
            onChanged: controller.updateSearch,
          ),
          const SizedBox(height: AppSizes.lg),
          if (controller.availableQuestions.isEmpty)
            const SizedBox(
              height: 220,
              child: EmptyState(
                title: 'No questions available',
                message:
                    'Published/ready questions matching this set will appear here.',
                icon: Icons.quiz_outlined,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.availableQuestions.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final question = controller.availableQuestions[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    question.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Wrap(
                    spacing: AppSizes.sm,
                    children: [
                      AppChip(text: question.skill, type: AppChipType.info),
                      AppChip(text: question.questionType),
                      AppChip(text: question.status, type: AppChipType.success),
                    ],
                  ),
                  trailing: AppButton(
                    text: 'Add',
                    icon: Icons.add,
                    height: 36,
                    isFullWidth: false,
                    onPressed: () => controller.addQuestion(question),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
