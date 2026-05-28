import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
import 'package:bandpath/data/models/lesson_model.dart';
import 'package:bandpath/modules/admin/content/lessons/controllers/admin_lessons_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminLessonsView extends GetView<AdminLessonsController> {
  const AdminLessonsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading lessons...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.items.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load lessons',
            message: controller.errorMessage.value,
            onRetry: controller.loadItems,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Lessons',
            subtitle: 'Create and publish Learn module lessons.',
            actions: [
              AppButton(
                text: 'New lesson',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showLessonDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminLessons),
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
                        title: 'No lessons found',
                        message: 'Create a lesson or adjust filters.',
                        icon: Icons.menu_book_outlined,
                      ),
                    )
                    : _LessonsTable(
                      items: controller.filteredItems,
                      taskTypeTitle: controller.taskTypeTitle,
                      miniDrillTitle: controller.miniDrillTitle,
                      onEdit: (item) => _showLessonDialog(context, item: item),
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

  Future<void> _showLessonDialog(
    BuildContext context, {
    LessonModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final objectiveController = TextEditingController(
      text: item?.objective ?? '',
    );
    final durationController = TextEditingController(
      text: item?.durationMinutes?.toString() ?? '',
    );
    final orderController = TextEditingController(
      text: (item?.orderIndex ?? 0).toString(),
    );
    var taskTypeId =
        item?.taskTypeId ??
        (controller.taskTypes.isEmpty ? '' : controller.taskTypes.first.id);
    var exerciseId = item?.exerciseId ?? '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            final miniDrillOptions = controller.miniDrillsForTaskType(
              taskTypeId,
            );
            final miniDrillIds = miniDrillOptions.map((item) => item.id);
            if (exerciseId.isNotEmpty && !miniDrillIds.contains(exerciseId)) {
              exerciseId = '';
            }
            return AlertDialog(
              title: Text(item == null ? 'Create lesson' : 'Edit lesson'),
              content: SizedBox(
                width: 760,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppDropdown<String>(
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
                            setState(() {
                              taskTypeId = value;
                              exerciseId = '';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppDropdown<String>(
                        label: 'Linked Learn mini drill',
                        value: exerciseId,
                        items: ['', ...miniDrillIds],
                        itemLabel: controller.miniDrillTitle,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => exerciseId = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(label: 'Title', controller: titleController),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        label: 'Objective',
                        controller: objectiveController,
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Duration minutes',
                              controller: durationController,
                              keyboardType: TextInputType.number,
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
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                AppButton(
                  text: 'Save',
                  isFullWidth: false,
                  onPressed: () async {
                    final duration = int.tryParse(
                      durationController.text.trim(),
                    );
                    final orderIndex =
                        int.tryParse(orderController.text.trim()) ?? 0;
                    final model = LessonModel(
                      id: item?.id ?? '',
                      taskTypeId: taskTypeId,
                      exerciseId: exerciseId.trim().isEmpty ? null : exerciseId,
                      title: titleController.text.trim(),
                      durationLabel: duration == null ? '' : '$duration min',
                      objective: objectiveController.text.trim(),
                      durationMinutes: duration,
                      orderIndex: orderIndex,
                      status: item?.status ?? ContentStatus.draft,
                      validationStatus: item?.validationStatus,
                      createdAt: item?.createdAt,
                    );
                    if (item == null) {
                      await controller.createItem(model);
                    } else {
                      await controller.updateItem(model);
                    }
                    if (context.mounted) Navigator.of(context).pop(true);
                  },
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    objectiveController.dispose();
    durationController.dispose();
    orderController.dispose();
    if (saved == true) controller.loadItems();
  }

  Future<void> _confirmPublish(BuildContext context, LessonModel item) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Publish lesson?',
      message: 'Publish ${item.title} to learner-facing content.',
      confirmText: 'Publish',
    );
    if (confirmed) await controller.publishItem(item.id);
  }

  Future<void> _confirmArchive(BuildContext context, LessonModel item) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive lesson?',
      message: 'Archive ${item.title}.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveItem(item.id);
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    LessonModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete draft lesson?',
      message: 'Hard delete draft ${item.title}. This cannot be undone.',
      confirmText: 'Delete draft',
      isDanger: true,
    );
    if (confirmed) await controller.deleteDraftItem(item.id);
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminLessonsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.lg,
        runSpacing: AppSizes.md,
        children: [
          SizedBox(
            width: 320,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search lessons',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(
            width: 240,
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
              value: controller.selectedStatus.value,
              items: controller.statusOptions,
              itemLabel: (value) => value.isEmpty ? 'All statuses' : value,
              onChanged: controller.updateStatusFilter,
            ),
          ),
          SizedBox(
            width: 210,
            child: AppDropdown<String>(
              value: controller.selectedValidationStatus.value,
              items: controller.validationStatusOptions,
              itemLabel: (value) => value.isEmpty ? 'All validation' : value,
              onChanged: controller.updateValidationStatusFilter,
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonsTable extends StatelessWidget {
  const _LessonsTable({
    required this.items,
    required this.taskTypeTitle,
    required this.miniDrillTitle,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<LessonModel> items;
  final String Function(String id) taskTypeTitle;
  final String Function(String id) miniDrillTitle;
  final ValueChanged<LessonModel> onEdit;
  final ValueChanged<LessonModel> onPublish;
  final ValueChanged<LessonModel> onArchive;
  final ValueChanged<LessonModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 280,
      columns: const [
        AdminSimpleTableColumn(title: 'Title', flex: 3),
        AdminSimpleTableColumn(title: 'Task type', flex: 2),
        AdminSimpleTableColumn(title: 'Mini drill', flex: 2),
        AdminSimpleTableColumn(title: 'Duration'),
        AdminSimpleTableColumn(title: 'Order'),
        AdminSimpleTableColumn(title: 'Status'),
        AdminSimpleTableColumn(title: 'Validation'),
      ],
      rows:
          items.map((item) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.title),
                AdminTableText(taskTypeTitle(item.taskTypeId)),
                AdminTableText(miniDrillTitle(item.exerciseId ?? '')),
                AdminTableText(item.durationMinutes?.toString() ?? 'N/A'),
                AdminTableText(item.orderIndex.toString()),
                _StatusChip(status: item.status),
                AdminTableText(item.validationStatus ?? 'N/A'),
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
