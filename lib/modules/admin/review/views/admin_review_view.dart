import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/data/models/error_label_model.dart';
import 'package:bandpath/data/models/error_lesson_mapping_model.dart';
import 'package:bandpath/data/models/review_template_model.dart';
import 'package:bandpath/modules/admin/review/controllers/admin_review_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminReviewView extends GetView<AdminReviewController> {
  const AdminReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value &&
          controller.errorLabels.isEmpty &&
          controller.reviewTemplates.isEmpty &&
          controller.mappings.isEmpty) {
        return const AppCard(
          child: SizedBox(
            height: 280,
            child: Center(child: Text('Loading review data...')),
          ),
        );
      }

      return DefaultTabController(
        length: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Review & Error Analysis',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: AppSizes.xs),
            const Text(
              'Manage error labels, review templates, and lesson mappings.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.lg),
            if (controller.errorMessage.value.isNotEmpty) ...[
              AppCard(
                child: Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
              const SizedBox(height: AppSizes.md),
            ],
            if (controller.actionMessage.value.isNotEmpty) ...[
              AppCard(
                child: Text(
                  controller.actionMessage.value,
                  style: const TextStyle(color: AppColors.success),
                ),
              ),
              const SizedBox(height: AppSizes.md),
            ],
            const AppCard(
              padding: EdgeInsets.zero,
              child: TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: [
                  Tab(text: 'Error Labels'),
                  Tab(text: 'Review Templates'),
                  Tab(text: 'Lesson Mappings'),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            SizedBox(
              height: 760,
              child: TabBarView(
                children: [
                  _buildErrorLabelsTab(context),
                  _buildReviewTemplatesTab(context),
                  _buildMappingsTab(context),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildErrorLabelsTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Labels used to classify learner mistakes.'),
            ),
            AppButton(
              text: 'New label',
              icon: Icons.add,
              isFullWidth: false,
              height: 42,
              onPressed: () => _showErrorLabelDialog(context),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.errorLabels.isEmpty
                    ? const SizedBox(
                      height: 240,
                      child: Center(child: Text('No error labels found.')),
                    )
                    : AdminSimpleTable(
                      actionsWidth: 280,
                      columns: const [
                        AdminSimpleTableColumn(title: 'Name', flex: 3),
                        AdminSimpleTableColumn(title: 'Skill'),
                        AdminSimpleTableColumn(title: 'Question type', flex: 2),
                        AdminSimpleTableColumn(title: 'Severity'),
                        AdminSimpleTableColumn(title: 'Active'),
                        AdminSimpleTableColumn(title: 'Status'),
                      ],
                      rows:
                          controller.errorLabels.map((item) {
                            return AdminSimpleTableRow(
                              cells: [
                                AdminTableText(item.name),
                                AdminTableText(_emptyLabel(item.skill)),
                                AdminTableText(_emptyLabel(item.questionType)),
                                AdminTableText(_emptyLabel(item.severity)),
                                AdminTableText(item.isActive ? 'Yes' : 'No'),
                                AdminTableText(item.status),
                              ],
                              actions: Wrap(
                                spacing: AppSizes.sm,
                                runSpacing: AppSizes.sm,
                                children: [
                                  AppButton(
                                    text: 'Edit',
                                    type: AppButtonType.ghost,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => _showErrorLabelDialog(
                                          context,
                                          item: item,
                                        ),
                                  ),
                                  AppButton(
                                    text:
                                        item.isActive
                                            ? 'Deactivate'
                                            : 'Activate',
                                    type: AppButtonType.outline,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => controller.toggleErrorLabelActive(
                                          item.id,
                                          !item.isActive,
                                        ),
                                  ),
                                  AppButton(
                                    text: 'Archive',
                                    type: AppButtonType.danger,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => _confirmArchiveErrorLabel(
                                          context,
                                          item,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewTemplatesTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 180,
                    child: AppDropdown<String>(
                      value: controller.selectedSkill.value,
                      items: controller.skillOptions,
                      itemLabel:
                          (value) => value.isEmpty ? 'All skills' : value,
                      onChanged: controller.updateSkillFilter,
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  SizedBox(
                    width: 220,
                    child: AppDropdown<String>(
                      value: controller.selectedQuestionType.value,
                      items: controller.questionTypeOptions,
                      itemLabel:
                          (value) =>
                              value.isEmpty ? 'All question types' : value,
                      onChanged: controller.updateQuestionTypeFilter,
                    ),
                  ),
                ],
              ),
            ),
            AppButton(
              text: 'New template',
              icon: Icons.add,
              isFullWidth: false,
              height: 42,
              onPressed: () => _showReviewTemplateDialog(context),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.filteredTemplates.isEmpty
                    ? const SizedBox(
                      height: 240,
                      child: Center(child: Text('No review templates found.')),
                    )
                    : AdminSimpleTable(
                      actionsWidth: 180,
                      columns: const [
                        AdminSimpleTableColumn(title: 'Title', flex: 3),
                        AdminSimpleTableColumn(title: 'Skill'),
                        AdminSimpleTableColumn(title: 'Question type', flex: 2),
                        AdminSimpleTableColumn(title: 'Prompt', flex: 4),
                        AdminSimpleTableColumn(title: 'Status'),
                      ],
                      rows:
                          controller.filteredTemplates.map((item) {
                            return AdminSimpleTableRow(
                              cells: [
                                AdminTableText(item.title),
                                AdminTableText(_emptyLabel(item.skill)),
                                AdminTableText(_emptyLabel(item.questionType)),
                                AdminTableText(
                                  _emptyLabel(item.prompt),
                                  maxLines: 2,
                                ),
                                AdminTableText(item.status),
                              ],
                              actions: Wrap(
                                spacing: AppSizes.sm,
                                runSpacing: AppSizes.sm,
                                children: [
                                  AppButton(
                                    text: 'Edit',
                                    type: AppButtonType.ghost,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => _showReviewTemplateDialog(
                                          context,
                                          item: item,
                                        ),
                                  ),
                                  AppButton(
                                    text: 'Archive',
                                    type: AppButtonType.danger,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => _confirmArchiveTemplate(
                                          context,
                                          item,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),
          ),
        ),
      ],
    );
  }

  Widget _buildMappingsTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Map each error label to a remediation lesson.'),
            ),
            AppButton(
              text: 'New mapping',
              icon: Icons.add,
              isFullWidth: false,
              height: 42,
              onPressed: () => _showMappingDialog(context),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.mappings.isEmpty
                    ? const SizedBox(
                      height: 240,
                      child: Center(child: Text('No lesson mappings found.')),
                    )
                    : AdminSimpleTable(
                      actionsWidth: 280,
                      columns: const [
                        AdminSimpleTableColumn(title: 'Error label', flex: 3),
                        AdminSimpleTableColumn(title: 'Lesson', flex: 3),
                        AdminSimpleTableColumn(title: 'Priority'),
                        AdminSimpleTableColumn(title: 'Active'),
                        AdminSimpleTableColumn(title: 'Status'),
                      ],
                      rows:
                          controller.mappings.map((item) {
                            return AdminSimpleTableRow(
                              cells: [
                                AdminTableText(
                                  controller.errorLabelName(item.errorLabelId),
                                ),
                                AdminTableText(
                                  controller.lessonTitle(item.lessonId),
                                ),
                                AdminTableText(item.priority.toString()),
                                AdminTableText(item.isActive ? 'Yes' : 'No'),
                                AdminTableText(item.status),
                              ],
                              actions: Wrap(
                                spacing: AppSizes.sm,
                                runSpacing: AppSizes.sm,
                                children: [
                                  AppButton(
                                    text: 'Edit',
                                    type: AppButtonType.ghost,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => _showMappingDialog(
                                          context,
                                          item: item,
                                        ),
                                  ),
                                  AppButton(
                                    text:
                                        item.isActive
                                            ? 'Deactivate'
                                            : 'Activate',
                                    type: AppButtonType.outline,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => controller.toggleMappingActive(
                                          item.id,
                                          !item.isActive,
                                        ),
                                  ),
                                  AppButton(
                                    text: 'Archive',
                                    type: AppButtonType.danger,
                                    isFullWidth: false,
                                    height: 36,
                                    onPressed:
                                        () => _confirmArchiveMapping(
                                          context,
                                          item,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),
          ),
        ),
      ],
    );
  }

  Future<void> _showErrorLabelDialog(
    BuildContext context, {
    ErrorLabelModel? item,
  }) async {
    final nameController = TextEditingController(text: item?.name ?? '');
    final descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    final skillController = TextEditingController(text: item?.skill ?? '');
    final questionTypeController = TextEditingController(
      text: item?.questionType ?? '',
    );
    final severityController = TextEditingController(
      text: item?.severity ?? '',
    );
    var isActive = item?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(item == null ? 'Create error label' : 'Edit label'),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(label: 'Name', controller: nameController),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        label: 'Description',
                        controller: descriptionController,
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Skill',
                              controller: skillController,
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          Expanded(
                            child: AppTextField(
                              label: 'Question type',
                              controller: questionTypeController,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Severity',
                              controller: severityController,
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          Expanded(
                            child: AppDropdown<bool>(
                              label: 'Active',
                              value: isActive,
                              items: const [true, false],
                              itemLabel: (value) => value ? 'Yes' : 'No',
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => isActive = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                AppButton(
                  text: 'Save',
                  isFullWidth: false,
                  onPressed: () async {
                    final model = ErrorLabelModel(
                      id: item?.id ?? '',
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      skill: skillController.text.trim(),
                      questionType: questionTypeController.text.trim(),
                      severity: severityController.text.trim(),
                      isActive: isActive,
                      status: item?.status ?? ContentStatus.published,
                      createdAt: item?.createdAt,
                    );
                    if (item == null) {
                      await controller.createErrorLabel(model);
                    } else {
                      await controller.updateErrorLabel(model);
                    }
                    if (context.mounted) Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    skillController.dispose();
    questionTypeController.dispose();
    severityController.dispose();
  }

  Future<void> _showReviewTemplateDialog(
    BuildContext context, {
    ReviewTemplateModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final skillController = TextEditingController(text: item?.skill ?? '');
    final questionTypeController = TextEditingController(
      text: item?.questionType ?? '',
    );
    final promptController = TextEditingController(text: item?.prompt ?? '');
    final rubricController = TextEditingController(text: item?.rubric ?? '');
    final feedbackController = TextEditingController(
      text: item?.feedbackFormat ?? '',
    );

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            item == null ? 'Create review template' : 'Edit template',
          ),
          content: SizedBox(
            width: 680,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppTextField(label: 'Title', controller: titleController),
                  const SizedBox(height: AppSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Skill',
                          controller: skillController,
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: AppTextField(
                          label: 'Question type',
                          controller: questionTypeController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    label: 'Prompt',
                    controller: promptController,
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    label: 'Rubric',
                    controller: rubricController,
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppSizes.md),
                  AppTextField(
                    label: 'Feedback format',
                    controller: feedbackController,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            AppButton(
              text: 'Save',
              isFullWidth: false,
              onPressed: () async {
                final model = ReviewTemplateModel(
                  id: item?.id ?? '',
                  title: titleController.text.trim(),
                  skill: skillController.text.trim(),
                  questionType: questionTypeController.text.trim(),
                  prompt: promptController.text.trim(),
                  rubric: rubricController.text.trim(),
                  feedbackFormat: feedbackController.text.trim(),
                  status: item?.status ?? ContentStatus.published,
                  createdAt: item?.createdAt,
                );
                if (item == null) {
                  await controller.createReviewTemplate(model);
                } else {
                  await controller.updateReviewTemplate(model);
                }
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );

    titleController.dispose();
    skillController.dispose();
    questionTypeController.dispose();
    promptController.dispose();
    rubricController.dispose();
    feedbackController.dispose();
  }

  Future<void> _showMappingDialog(
    BuildContext context, {
    ErrorLessonMappingModel? item,
  }) async {
    final priorityController = TextEditingController(
      text: (item?.priority ?? 0).toString(),
    );
    final reasonController = TextEditingController(text: item?.reason ?? '');
    var errorLabelId =
        item?.errorLabelId ??
        (controller.errorLabels.isEmpty ? '' : controller.errorLabels.first.id);
    var lessonId =
        item?.lessonId ??
        (controller.lessons.isEmpty ? '' : controller.lessons.first.id);
    var isActive = item?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(item == null ? 'Create mapping' : 'Edit mapping'),
              content: SizedBox(
                width: 640,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppDropdown<String>(
                        label: 'Error label',
                        value: errorLabelId,
                        items: [
                          '',
                          ...controller.errorLabels.map((item) => item.id),
                        ],
                        itemLabel:
                            (value) =>
                                value.isEmpty
                                    ? 'Select error label'
                                    : controller.errorLabelName(value),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => errorLabelId = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppDropdown<String>(
                        label: 'Lesson',
                        value: lessonId,
                        items: [
                          '',
                          ...controller.lessons.map((item) => item.id),
                        ],
                        itemLabel:
                            (value) =>
                                value.isEmpty
                                    ? 'Select lesson'
                                    : controller.lessonTitle(value),
                        onChanged: (value) {
                          if (value != null) setState(() => lessonId = value);
                        },
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Priority',
                              controller: priorityController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: AppSizes.md),
                          Expanded(
                            child: AppDropdown<bool>(
                              label: 'Active',
                              value: isActive,
                              items: const [true, false],
                              itemLabel: (value) => value ? 'Yes' : 'No',
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => isActive = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        label: 'Reason',
                        controller: reasonController,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                AppButton(
                  text: 'Save',
                  isFullWidth: false,
                  onPressed:
                      errorLabelId.isEmpty || lessonId.isEmpty
                          ? null
                          : () async {
                            final model = ErrorLessonMappingModel(
                              id: item?.id ?? '',
                              errorLabelId: errorLabelId,
                              lessonId: lessonId,
                              priority:
                                  int.tryParse(
                                    priorityController.text.trim(),
                                  ) ??
                                  0,
                              reason: reasonController.text.trim(),
                              isActive: isActive,
                              status: item?.status ?? ContentStatus.published,
                              createdAt: item?.createdAt,
                            );
                            if (item == null) {
                              await controller.createMapping(model);
                            } else {
                              await controller.updateMapping(model);
                            }
                            if (context.mounted) Navigator.of(context).pop();
                          },
                ),
              ],
            );
          },
        );
      },
    );

    priorityController.dispose();
    reasonController.dispose();
  }

  Future<void> _confirmArchiveErrorLabel(
    BuildContext context,
    ErrorLabelModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive error label?',
      message:
          'Archive ${item.name}. Existing learner data will not be deleted.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveErrorLabel(item.id);
  }

  Future<void> _confirmArchiveTemplate(
    BuildContext context,
    ReviewTemplateModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive template?',
      message: 'Archive ${item.title}.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveReviewTemplate(item.id);
  }

  Future<void> _confirmArchiveMapping(
    BuildContext context,
    ErrorLessonMappingModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive mapping?',
      message:
          'Archive mapping from ${controller.errorLabelName(item.errorLabelId)} to ${controller.lessonTitle(item.lessonId)}.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveMapping(item.id);
  }

  String _emptyLabel(String value) => value.trim().isEmpty ? 'N/A' : value;
}
