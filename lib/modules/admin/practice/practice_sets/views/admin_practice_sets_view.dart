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
import 'package:bandpath/data/models/practice_set_model.dart';
import 'package:bandpath/modules/admin/practice/practice_sets/controllers/admin_practice_sets_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

List<String> _practiceSetPartOptionsFor(String skill) {
  return skill.trim().toLowerCase() == 'listening'
      ? PracticeSetParts.listening
      : PracticeSetParts.reading;
}

List<String> _practiceSetModeOptionsFor(String setType) {
  return switch (setType) {
    PracticeSetTypes.fullTest => const [PracticeSetModes.exam],
    PracticeSetTypes.miniDrill => const [PracticeSetModes.guided],
    _ => const [PracticeSetModes.guided, PracticeSetModes.timed],
  };
}

String _practiceSetTypeLabel(String value) {
  return switch (value) {
    PracticeSetTypes.miniDrill => 'Learn mini drill',
    PracticeSetTypes.partPractice => 'Part practice',
    PracticeSetTypes.fullTest => 'Full test',
    _ => value,
  };
}

String _practiceSetModeLabel(String value) {
  return switch (value) {
    PracticeSetModes.guided => 'Guided',
    PracticeSetModes.timed => 'Timed',
    PracticeSetModes.exam => 'Exam',
    _ => value,
  };
}

String _practiceSetPartLabel(String value) {
  return switch (value) {
    PracticeSetParts.passage1 => 'Passage 1',
    PracticeSetParts.passage2 => 'Passage 2',
    PracticeSetParts.passage3 => 'Passage 3',
    PracticeSetParts.part1 => 'Part 1',
    PracticeSetParts.part2 => 'Part 2',
    PracticeSetParts.part3 => 'Part 3',
    PracticeSetParts.part4 => 'Part 4',
    _ => value,
  };
}

class AdminPracticeSetsView extends GetView<AdminPracticeSetsController> {
  const AdminPracticeSetsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.practiceSets.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading practice sets...'),
        );
      }
      if (controller.errorMessage.value.isNotEmpty &&
          controller.practiceSets.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load practice sets',
            message: controller.errorMessage.value,
            onRetry: controller.loadPracticeSets,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Practice Sets',
            subtitle:
                'Create Firestore-backed practice sets, assign timers and publish for learners.',
            actions: [
              AppButton(
                text: 'New practice set',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showPracticeSetDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminPracticeSets),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Practice set action failed',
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
                controller.filteredPracticeSets.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No practice sets found',
                        message: 'Create a set or adjust filters.',
                        icon: Icons.assignment_outlined,
                      ),
                    )
                    : _PracticeSetsTable(
                      items: controller.filteredPracticeSets,
                      taskTypeTitle: controller.taskTypeTitle,
                      timerConfigName: controller.timerConfigName,
                      onQuestions:
                          (item) =>
                              Get.find<AdminShellController>().setDetailPage(
                                AppRoutes.adminPracticeSetQuestions,
                                id: item.id,
                              ),
                      onEdit:
                          (item) => _showPracticeSetDialog(context, item: item),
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

  Future<void> _showPracticeSetDialog(
    BuildContext context, {
    PracticeSetModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    var skill = item?.skill ?? 'Reading';
    var setType = item?.setType ?? PracticeSetTypes.partPractice;
    var taskTypeId = item?.taskTypeId ?? '';
    var part = item?.part ?? '';
    var modeDefault = item?.modeDefault ?? PracticeSetModes.guided;
    var timerConfigId = item?.timerConfigId ?? '';
    var status = item?.status ?? ContentStatus.draft;
    var customDurationMinutes = (item?.durationSeconds ?? 0) ~/ 60;

    final saved = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              final taskTypeIds = [
                '',
                ...controller.taskTypesForSkill(skill).map((task) => task.id),
              ];
              final timerIds = [
                '',
                ...controller.timerConfigs
                    .where((timer) => timer.isActive)
                    .map((timer) => timer.id),
              ];
              if (!taskTypeIds.contains(taskTypeId)) taskTypeId = '';
              if (!timerIds.contains(timerConfigId)) timerConfigId = '';
              final partOptions = _practiceSetPartOptionsFor(skill);
              final modeOptions = _practiceSetModeOptionsFor(setType);
              if (setType == PracticeSetTypes.fullTest) {
                modeDefault = PracticeSetModes.exam;
                taskTypeId = '';

                if (!partOptions.contains(part)) {
                  part = partOptions.isEmpty ? '' : partOptions.first;
                }
              } else if (setType == PracticeSetTypes.miniDrill) {
                part = '';
                modeDefault = PracticeSetModes.guided;
              } else {
                if (!partOptions.contains(part)) {
                  part = partOptions.isEmpty ? '' : partOptions.first;
                }
                if (!modeOptions.contains(modeDefault)) {
                  modeDefault = PracticeSetModes.guided;
                }
              }
              return AlertDialog(
                title: Text(
                  item == null ? 'Create practice set' : 'Edit practice set',
                ),
                content: SizedBox(
                  width: 760,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'Title',
                                controller: titleController,
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Skill',
                                value: skill,
                                items: const ['Reading', 'Listening'],
                                itemLabel: (value) => value,
                                onChanged:
                                    (value) => setState(() {
                                      skill = value ?? skill;
                                      taskTypeId = '';
                                    }),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Set type',
                                value: setType,
                                items: PracticeSetTypes.values,
                                itemLabel: _practiceSetTypeLabel,
                                onChanged:
                                    (value) => setState(
                                      () => setType = value ?? setType,
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Task type',
                                value: taskTypeId,
                                items: taskTypeIds,
                                itemLabel:
                                    (value) =>
                                        value.isEmpty
                                            ? 'Any task type'
                                            : controller.taskTypeTitle(value),
                                onChanged:
                                    (value) => setState(
                                      () => taskTypeId = value ?? '',
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          children: [
                            Expanded(
                              child:
                                  setType == PracticeSetTypes.partPractice ||
                                          setType == PracticeSetTypes.fullTest
                                      ? AppDropdown<String>(
                                        label:
                                            setType == PracticeSetTypes.fullTest
                                                ? 'Exam part'
                                                : 'Part',
                                        value: part,
                                        items: partOptions,
                                        itemLabel: _practiceSetPartLabel,
                                        onChanged:
                                            (value) => setState(
                                              () => part = value ?? part,
                                            ),
                                      )
                                      : const _StaticField(
                                        label: 'Part',
                                        value: 'No part for mini drill',
                                      ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Default mode',
                                value: modeDefault,
                                items: modeOptions,
                                itemLabel: _practiceSetModeLabel,
                                onChanged:
                                    (value) => setState(
                                      () => modeDefault = value ?? modeDefault,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Timer config',
                                value: timerConfigId,
                                items: timerIds,
                                itemLabel:
                                    (value) =>
                                        value.isEmpty
                                            ? 'No timer config'
                                            : controller.timerConfigName(value),
                                onChanged:
                                    (value) => setState(
                                      () => timerConfigId = value ?? '',
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Status',
                                value: status,
                                items: ContentStatus.values,
                                itemLabel: (value) => value,
                                onChanged:
                                    (value) => setState(
                                      () => status = value ?? status,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppDropdown<int>(
                          label: 'Custom duration',
                          value: customDurationMinutes,
                          items: const [
                            0,
                            5,
                            10,
                            15,
                            20,
                            25,
                            30,
                            35,
                            40,
                            45,
                            50,
                            55,
                            60,
                            75,
                            90,
                            105,
                            120,
                            150,
                            180,
                          ],
                          itemLabel:
                              (value) =>
                                  value == 0
                                      ? 'No custom duration'
                                      : '$value minutes',
                          onChanged:
                              (value) => setState(
                                () => customDurationMinutes = value ?? 0,
                              ),
                        ),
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
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ],
              );
            },
          ),
    );

    if (saved != true) return;
    final model = PracticeSetModel(
      id: item?.id ?? '',
      title: titleController.text,
      skill: skill,
      setType: setType,
      taskTypeId: taskTypeId,
      part: part,
      description: descriptionController.text,
      status: status,
      modeDefault: modeDefault,
      timerConfigId: timerConfigId,
      durationSeconds: customDurationMinutes * 60,
      questionCount: item?.questionCount ?? 0,
      createdAt: item?.createdAt,
    );
    if (item == null) {
      await controller.createPracticeSet(model);
    } else {
      await controller.updatePracticeSet(model);
    }
  }

  Future<void> _confirmPublish(
    BuildContext context,
    PracticeSetModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Publish practice set?',
      message: 'Learners can use this set after publishing.',
      confirmText: 'Publish',
    )) {
      await controller.publishPracticeSet(item.id);
    }
  }

  Future<void> _confirmArchive(
    BuildContext context,
    PracticeSetModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Archive practice set?',
      message: 'This hides the set from learners.',
      confirmText: 'Archive',
      isDanger: true,
    )) {
      await controller.archivePracticeSet(item.id);
    }
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    PracticeSetModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Delete draft?',
      message: 'This removes the draft and mapped links.',
      confirmText: 'Delete',
      isDanger: true,
    )) {
      await controller.deleteDraftPracticeSet(item.id);
    }
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminPracticeSetsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.md,
        runSpacing: AppSizes.md,
        children: [
          SizedBox(
            width: 280,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search title or id',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              value: controller.selectedSkill.value,
              items: controller.skillOptions,
              itemLabel: (value) => value.isEmpty ? 'All skills' : value,
              onChanged: controller.updateSkillFilter,
            ),
          ),
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              value: controller.selectedSetType.value,
              items: controller.setTypeOptions,
              itemLabel:
                  (value) =>
                      value.isEmpty
                          ? 'All set types'
                          : _practiceSetTypeLabel(value),
              onChanged: controller.updateSetTypeFilter,
            ),
          ),
          SizedBox(
            width: 200,
            child: AppDropdown<String>(
              value: controller.selectedTaskTypeId.value,
              items: ['', ...controller.taskTypes.map((task) => task.id)],
              itemLabel:
                  (value) =>
                      value.isEmpty
                          ? 'All task types'
                          : controller.taskTypeTitle(value),
              onChanged: controller.updateTaskTypeFilter,
            ),
          ),
          SizedBox(
            width: 180,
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

class _StaticField extends StatelessWidget {
  const _StaticField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Text(value, overflow: TextOverflow.ellipsis),
    );
  }
}

class _PracticeSetsTable extends StatelessWidget {
  const _PracticeSetsTable({
    required this.items,
    required this.taskTypeTitle,
    required this.timerConfigName,
    required this.onQuestions,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<PracticeSetModel> items;
  final String Function(String id) taskTypeTitle;
  final String Function(String id) timerConfigName;
  final ValueChanged<PracticeSetModel> onQuestions;
  final ValueChanged<PracticeSetModel> onEdit;
  final ValueChanged<PracticeSetModel> onPublish;
  final ValueChanged<PracticeSetModel> onArchive;
  final ValueChanged<PracticeSetModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 240,
      columns: const [
        AdminSimpleTableColumn(title: 'Title', flex: 3),
        AdminSimpleTableColumn(title: 'Skill'),
        AdminSimpleTableColumn(title: 'Set type'),
        AdminSimpleTableColumn(title: 'Part'),
        AdminSimpleTableColumn(title: 'Task type', flex: 2),
        AdminSimpleTableColumn(title: 'Mode'),
        AdminSimpleTableColumn(title: 'Timer', flex: 2),
        AdminSimpleTableColumn(title: 'Questions'),
        AdminSimpleTableColumn(title: 'Status'),
      ],
      rows:
          items.map((item) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.title),
                AppChip(text: item.skill, type: AppChipType.info),
                AdminTableText(_practiceSetTypeLabel(item.setType)),
                AdminTableText(
                  item.part.isEmpty ? 'None' : _practiceSetPartLabel(item.part),
                ),
                AdminTableText(taskTypeTitle(item.taskTypeId)),
                AppChip(text: _practiceSetModeLabel(item.modeDefault)),
                AdminTableText(
                  item.timerConfigId.isEmpty
                      ? '${item.durationSeconds ~/ 60} min'
                      : timerConfigName(item.timerConfigId),
                ),
                AdminTableText(item.questionCount.toString()),
                _StatusChip(status: item.status),
              ],
              actions: Wrap(
                spacing: AppSizes.xs,
                runSpacing: AppSizes.xs,
                children: [
                  IconButton(
                    tooltip: 'Questions',
                    icon: const Icon(Icons.playlist_add_check),
                    onPressed: () => onQuestions(item),
                  ),
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => onEdit(item),
                  ),
                  IconButton(
                    tooltip: 'Publish',
                    icon: const Icon(Icons.publish_outlined),
                    onPressed:
                        item.status == ContentStatus.published
                            ? null
                            : () => onPublish(item),
                  ),
                  IconButton(
                    tooltip: 'Archive',
                    icon: const Icon(Icons.archive_outlined),
                    onPressed: () => onArchive(item),
                  ),
                  if (item.status == ContentStatus.draft)
                    IconButton(
                      tooltip: 'Delete draft',
                      icon: const Icon(Icons.delete_outline),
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
      ContentStatus.ready => AppChipType.info,
      _ => AppChipType.warning,
    };
    return AppChip(text: status, type: type);
  }
}
