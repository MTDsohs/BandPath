import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/constants/skill_types.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/chips/skill_chip.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/task_type_model.dart';
import 'package:bandpath/modules/admin/content/task_types/controllers/admin_task_types_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminTaskTypesView extends GetView<AdminTaskTypesController> {
  const AdminTaskTypesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.items.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading task types...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.items.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load task types',
            message: controller.errorMessage.value,
            onRetry: controller.loadItems,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Task Types',
            subtitle: 'Manage IELTS task types used by the Learn module.',
            actions: [
              AppButton(
                text: 'New task type',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showTaskTypeDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminTaskTypes),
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
                        title: 'No task types found',
                        message: 'Create a task type or adjust filters.',
                        icon: Icons.library_books_outlined,
                      ),
                    )
                    : _TaskTypesTable(
                      items: controller.filteredItems,
                      onEdit:
                          (item) => _showTaskTypeDialog(context, item: item),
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

  Future<void> _showTaskTypeDialog(
    BuildContext context, {
    TaskTypeModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final levelController = TextEditingController(text: item?.level ?? '');
    final descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    var skill = item?.skill ?? SkillTypes.reading;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(item == null ? 'Create task type' : 'Edit task type'),
              content: SizedBox(
                width: 720,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppTextField(label: 'Title', controller: titleController),
                      const SizedBox(height: AppSizes.md),
                      AppDropdown<String>(
                        label: 'Skill',
                        value: skill,
                        items: SkillTypes.values,
                        itemLabel: (value) => value,
                        onChanged: (value) {
                          if (value != null) setState(() => skill = value);
                        },
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(label: 'Level', controller: levelController),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        label: 'Description',
                        controller: descriptionController,
                        maxLines: 3,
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
                    final model = TaskTypeModel(
                      id: item?.id ?? '',
                      title: titleController.text.trim(),
                      skill: skill,
                      level: levelController.text.trim(),
                      description: descriptionController.text.trim(),
                      lessonCount: item?.lessonCount ?? 0,
                      mastery: item?.mastery ?? 0,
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
    levelController.dispose();
    descriptionController.dispose();
    if (saved == true) controller.loadItems();
  }

  Future<void> _confirmPublish(BuildContext context, TaskTypeModel item) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Publish task type?',
      message: 'Publish ${item.title} to learner-facing content.',
      confirmText: 'Publish',
    );
    if (confirmed) await controller.publishItem(item.id);
  }

  Future<void> _confirmArchive(BuildContext context, TaskTypeModel item) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive task type?',
      message: 'Archive ${item.title}. It will no longer be active content.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveItem(item.id);
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    TaskTypeModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete draft task type?',
      message: 'Hard delete draft ${item.title}. This cannot be undone.',
      confirmText: 'Delete draft',
      isDanger: true,
    );
    if (confirmed) await controller.deleteDraftItem(item.id);
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminTaskTypesController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.lg,
        runSpacing: AppSizes.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 360,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search task types',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(
            width: 190,
            child: AppDropdown<String>(
              value: controller.selectedSkill.value,
              items: controller.skillOptions,
              itemLabel: (value) => value.isEmpty ? 'All skills' : value,
              onChanged: controller.updateSkillFilter,
            ),
          ),
          SizedBox(
            width: 190,
            child: AppDropdown<String>(
              value: controller.selectedLevel.value,
              items: controller.levelOptions,
              itemLabel: (value) => value.isEmpty ? 'All levels' : value,
              onChanged: controller.updateLevelFilter,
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

class _TaskTypesTable extends StatelessWidget {
  const _TaskTypesTable({
    required this.items,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<TaskTypeModel> items;
  final ValueChanged<TaskTypeModel> onEdit;
  final ValueChanged<TaskTypeModel> onPublish;
  final ValueChanged<TaskTypeModel> onArchive;
  final ValueChanged<TaskTypeModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 280,
      columns: const [
        AdminSimpleTableColumn(title: 'Title', flex: 3),
        AdminSimpleTableColumn(title: 'Skill'),
        AdminSimpleTableColumn(title: 'Level'),
        AdminSimpleTableColumn(title: 'Lessons'),
        AdminSimpleTableColumn(title: 'Status'),
      ],
      rows:
          items.map((item) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.title),
                SkillChip(skill: item.skill),
                AppChip(text: item.level),
                AdminTableText(item.lessonCount.toString()),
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
