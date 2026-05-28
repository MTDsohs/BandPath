import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/lesson_resource_model.dart';
import 'package:bandpath/modules/admin/content/lesson_resources/controllers/admin_lesson_resources_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminLessonResourcesView extends GetView<AdminLessonResourcesController> {
  const AdminLessonResourcesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading resources...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.items.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load resources',
            message: controller.errorMessage.value,
            onRetry: controller.loadItems,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Resources',
            subtitle:
                'Manage task-type strategies, traps, and worked examples.',
            actions: [
              AppButton(
                text: 'New resource',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showResourceDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminLessonResources),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Content action failed',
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
          const SizedBox(height: AppSizes.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.filteredItems.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No resources found',
                        message: 'Create a resource or adjust filters.',
                        icon: Icons.article_outlined,
                      ),
                    )
                    : _ResourcesTable(
                      items: controller.filteredItems,
                      taskTypeTitle: controller.taskTypeTitle,
                      onEdit:
                          (item) => _showResourceDialog(context, item: item),
                      onPublish: (item) => _confirmPublish(context, item),
                      onArchive: (item) => _confirmArchive(context, item),
                      onDeleteDraft:
                          (item) => _confirmDeleteDraft(context, item),
                    ),
          ),
        ],
      );
    });
  }

  Future<void> _showResourceDialog(
    BuildContext context, {
    LessonResourceModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final contentController = TextEditingController(text: item?.content ?? '');
    final exampleQuestionController = TextEditingController(
      text:
          item?.exampleQuestion.trim().isNotEmpty == true
              ? item!.exampleQuestion
              : item?.type == LessonResourceType.workedExample
              ? item?.title ?? ''
              : '',
    );
    final explanationController = TextEditingController(
      text: item?.explanation ?? '',
    );
    final correctAnswerController = TextEditingController(
      text: item?.correctAnswer ?? '',
    );
    final orderController = TextEditingController(
      text: (item?.orderIndex ?? 0).toString(),
    );
    var taskTypeId =
        item?.taskTypeId ??
        (controller.taskTypes.isEmpty ? '' : controller.taskTypes.first.id);
    var type = item?.type ?? LessonResourceType.strategy;
    var isSaving = false;
    var saveError = '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final isWorkedExample = type == LessonResourceType.workedExample;
            return AlertDialog(
              title: Text(item == null ? 'Create resource' : 'Edit resource'),
              content: SizedBox(
                width: 820,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Task type',
                              value: taskTypeId,
                              items: [
                                '',
                                ...controller.taskTypes.map((item) => item.id),
                              ],
                              itemLabel:
                                  (value) =>
                                      value.isEmpty
                                          ? 'Select task type'
                                          : controller.taskTypeTitle(value),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => taskTypeId = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Type',
                              value: type,
                              items: LessonResourceType.values,
                              itemLabel: (value) => value,
                              onChanged: (value) {
                                if (value != null) setState(() => type = value);
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.lg),
                          Expanded(
                            child: AppTextField(
                              label: 'Order index',
                              controller: orderController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        label: isWorkedExample ? 'Resource title' : 'Title',
                        controller: titleController,
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        label:
                            isWorkedExample ? 'Passage / content' : 'Content',
                        controller: contentController,
                        maxLines: 4,
                      ),
                      if (isWorkedExample) ...[
                        const SizedBox(height: AppSizes.md),
                        AppTextField(
                          label: 'Question',
                          controller: exampleQuestionController,
                          maxLines: 2,
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppTextField(
                          label: 'Correct answer',
                          controller: correctAnswerController,
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppTextField(
                          label: 'Explanation',
                          controller: explanationController,
                          maxLines: 3,
                        ),
                      ],
                      if (saveError.isNotEmpty) ...[
                        const SizedBox(height: AppSizes.md),
                        WarningCallout(
                          title: 'Could not save resource',
                          message: saveError,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSaving ? null : () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                AppButton(
                  text: isSaving ? 'Saving...' : 'Save',
                  isFullWidth: false,
                  isLoading: isSaving,
                  onPressed:
                      isSaving
                          ? null
                          : () async {
                            setState(() {
                              isSaving = true;
                              saveError = '';
                            });
                            final model = LessonResourceModel(
                              id: item?.id ?? '',
                              lessonId: item?.lessonId ?? '',
                              taskTypeId: taskTypeId,
                              type: type,
                              title: titleController.text.trim(),
                              content: contentController.text.trim(),
                              exampleQuestion:
                                  isWorkedExample
                                      ? exampleQuestionController.text.trim()
                                      : '',
                              explanation:
                                  isWorkedExample
                                      ? explanationController.text.trim()
                                      : '',
                              correctAnswer:
                                  isWorkedExample
                                      ? correctAnswerController.text.trim()
                                      : '',
                              orderIndex:
                                  int.tryParse(orderController.text.trim()) ??
                                  0,
                              status: item?.status ?? ContentStatus.draft,
                              validationStatus: item?.validationStatus,
                              createdAt: item?.createdAt,
                            );
                            try {
                              if (item == null) {
                                await controller.createItemWithoutReload(model);
                              } else {
                                await controller.updateItemWithoutReload(model);
                              }
                              if (context.mounted) {
                                Navigator.of(context).pop(true);
                              }
                            } catch (error) {
                              if (!context.mounted) return;
                              setState(() {
                                isSaving = false;
                                saveError = error.toString();
                              });
                            }
                          },
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    contentController.dispose();
    exampleQuestionController.dispose();
    explanationController.dispose();
    correctAnswerController.dispose();
    orderController.dispose();
    if (saved == true) {
      await controller.loadItems();
      controller.actionMessage.value =
          item == null ? 'Resource created.' : 'Resource updated.';
    }
  }

  Future<void> _confirmPublish(
    BuildContext context,
    LessonResourceModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Publish resource?',
      message: 'Publish ${item.title} to learner-facing content.',
      confirmText: 'Publish',
    );
    if (confirmed) await controller.publishItem(item.id);
  }

  Future<void> _confirmArchive(
    BuildContext context,
    LessonResourceModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive resource?',
      message: 'Archive ${item.title}.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveItem(item.id);
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    LessonResourceModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete draft resource?',
      message: 'Hard delete draft ${item.title}. This cannot be undone.',
      confirmText: 'Delete draft',
      isDanger: true,
    );
    if (confirmed) await controller.deleteDraftItem(item.id);
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminLessonResourcesController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.lg,
        runSpacing: AppSizes.md,
        children: [
          SizedBox(
            width: 300,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search resources',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(
            width: 230,
            child: AppDropdown<String>(
              value: controller.selectedTaskTypeId.value,
              items: ['', ...controller.taskTypes.map((item) => item.id)],
              itemLabel:
                  (value) =>
                      value.isEmpty
                          ? 'All task types'
                          : controller.taskTypeTitle(value),
              onChanged: controller.updateTaskTypeFilter,
            ),
          ),
          SizedBox(
            width: 190,
            child: AppDropdown<String>(
              value: controller.selectedType.value,
              items: controller.typeOptions,
              itemLabel: (value) => value.isEmpty ? 'All types' : value,
              onChanged: controller.updateTypeFilter,
            ),
          ),
          SizedBox(
            width: 190,
            child: AppDropdown<String>(
              value: controller.selectedStatus.value,
              items: controller.statusOptions,
              itemLabel: (value) => value.isEmpty ? 'All statuses' : value,
              onChanged: controller.updateStatusFilter,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResourcesTable extends StatelessWidget {
  const _ResourcesTable({
    required this.items,
    required this.taskTypeTitle,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<LessonResourceModel> items;
  final String Function(String id) taskTypeTitle;
  final ValueChanged<LessonResourceModel> onEdit;
  final ValueChanged<LessonResourceModel> onPublish;
  final ValueChanged<LessonResourceModel> onArchive;
  final ValueChanged<LessonResourceModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 280,
      columns: const [
        AdminSimpleTableColumn(title: 'Title', flex: 3),
        AdminSimpleTableColumn(title: 'Type'),
        AdminSimpleTableColumn(title: 'Task type', flex: 2),
        AdminSimpleTableColumn(title: 'Order'),
        AdminSimpleTableColumn(title: 'Status'),
      ],
      rows:
          items.map((item) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.title),
                AppChip(text: item.type, type: AppChipType.info),
                AdminTableText(taskTypeTitle(item.taskTypeId)),
                AdminTableText(item.orderIndex.toString()),
                _StatusChip(status: item.status),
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
                    onPressed: () => onEdit(item),
                  ),
                  AppButton(
                    text: 'Publish',
                    type: AppButtonType.outline,
                    isFullWidth: false,
                    height: 36,
                    onPressed: () => onPublish(item),
                  ),
                  AppButton(
                    text: 'Archive',
                    type: AppButtonType.danger,
                    isFullWidth: false,
                    height: 36,
                    onPressed: () => onArchive(item),
                  ),
                  if (item.status == ContentStatus.draft)
                    AppButton(
                      text: 'Delete',
                      type: AppButtonType.ghost,
                      isFullWidth: false,
                      height: 36,
                      onPressed: () => onDeleteDraft(item),
                    ),
                ],
              ),
            );
          }).toList(),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final type = switch (status) {
      ContentStatus.published => AppChipType.success,
      ContentStatus.archived => AppChipType.danger,
      ContentStatus.inReview || ContentStatus.ready => AppChipType.warning,
      _ => AppChipType.neutral,
    };
    return AppChip(text: status, type: type);
  }
}
