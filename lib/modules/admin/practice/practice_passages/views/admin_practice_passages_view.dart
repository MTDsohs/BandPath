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
import 'package:bandpath/data/models/practice_passage_model.dart';
import 'package:bandpath/modules/admin/practice/practice_passages/controllers/admin_practice_passages_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminPracticePassagesView
    extends GetView<AdminPracticePassagesController> {
  const AdminPracticePassagesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.passages.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading reading passages...'),
        );
      }
      if (controller.errorMessage.value.isNotEmpty &&
          controller.passages.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load reading passages',
            message: controller.errorMessage.value,
            onRetry: controller.loadPassages,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Reading Passages',
            subtitle:
                'Create Firestore-backed reading passages and link them to practice sets.',
            actions: [
              AppButton(
                text: 'New passage',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showPassageDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminPracticePassages),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Reading passage action failed',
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
                controller.filteredPassages.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No reading passages found',
                        message: 'Create a passage or adjust filters.',
                        icon: Icons.article_outlined,
                      ),
                    )
                    : _PassagesTable(
                      items: controller.filteredPassages,
                      practiceSetTitle: controller.practiceSetTitle,
                      onPreview: (item) => _showPreviewDialog(context, item),
                      onEdit: (item) => _showPassageDialog(context, item: item),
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

  Future<void> _showPassageDialog(
    BuildContext context, {
    PracticePassageModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final passageController = TextEditingController(
      text: item?.passageText ?? '',
    );
    final paragraphsController = TextEditingController(
      text: item?.paragraphs.join('\n\n') ?? '',
    );
    final orderController = TextEditingController(
      text: (item?.orderIndex ?? 0).toString(),
    );
    var practiceSetId = item?.practiceSetId ?? '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        final setIds = controller.readingPracticeSets.map((item) => item.id);
        final practiceSetIds = [
          '',
          ...setIds,
          if (practiceSetId.isNotEmpty && !setIds.contains(practiceSetId))
            practiceSetId,
        ];
        return StatefulBuilder(
          builder:
              (context, setState) => AlertDialog(
                title: Text(
                  item == null ? 'Create reading passage' : 'Edit passage',
                ),
                content: SizedBox(
                  width: 920,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Reading set',
                                value: practiceSetId,
                                items: practiceSetIds,
                                itemLabel: controller.practiceSetTitle,
                                onChanged:
                                    (value) => setState(
                                      () => practiceSetId = value ?? '',
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppTextField(
                                label: 'Title',
                                controller: titleController,
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            SizedBox(
                              width: 120,
                              child: AppTextField(
                                label: 'Order',
                                controller: orderController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppTextField(
                          label: 'Passage text',
                          controller: passageController,
                          maxLines: 10,
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppTextField(
                          label: 'Paragraphs (optional, blank line separated)',
                          controller: paragraphsController,
                          maxLines: 8,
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
              ),
        );
      },
    );

    if (saved != true) return;
    final paragraphs =
        paragraphsController.text
            .split(RegExp(r'\n\s*\n'))
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList();
    final model = PracticePassageModel(
      id: item?.id ?? '',
      practiceSetId: practiceSetId,
      title: titleController.text,
      passageText: passageController.text,
      paragraphs: paragraphs,
      status: item?.status ?? ContentStatus.draft,
      validationStatus: item?.validationStatus,
      orderIndex: int.tryParse(orderController.text) ?? 0,
      createdAt: item?.createdAt,
    );
    if (item == null) {
      await controller.createPassage(model);
    } else {
      await controller.updatePassage(model.copyWith(id: item.id));
    }
  }

  Future<void> _showPreviewDialog(
    BuildContext context,
    PracticePassageModel item,
  ) {
    final text =
        item.passageText.trim().isNotEmpty
            ? item.passageText
            : item.paragraphs.join('\n\n');
    return showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(item.title),
            content: SizedBox(
              width: 820,
              child: SingleChildScrollView(child: SelectableText(text)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Future<void> _confirmPublish(
    BuildContext context,
    PracticePassageModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Publish reading passage?',
      message: 'The passage must include passage text or paragraphs.',
      confirmText: 'Publish',
    )) {
      await controller.publishPassage(item.id);
    }
  }

  Future<void> _confirmArchive(
    BuildContext context,
    PracticePassageModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Archive reading passage?',
      message: 'This hides the passage from learner-facing use.',
      confirmText: 'Archive',
      isDanger: true,
    )) {
      await controller.archivePassage(item.id);
    }
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    PracticePassageModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Delete draft passage?',
      message: 'Only draft reading passages can be deleted.',
      confirmText: 'Delete',
      isDanger: true,
    )) {
      await controller.deleteDraftPassage(item.id);
    }
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminPracticePassagesController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.md,
        runSpacing: AppSizes.md,
        children: [
          SizedBox(
            width: 320,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search title, practice set, id, or text',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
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

class _PassagesTable extends StatelessWidget {
  const _PassagesTable({
    required this.items,
    required this.practiceSetTitle,
    required this.onPreview,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<PracticePassageModel> items;
  final String Function(String id) practiceSetTitle;
  final ValueChanged<PracticePassageModel> onPreview;
  final ValueChanged<PracticePassageModel> onEdit;
  final ValueChanged<PracticePassageModel> onPublish;
  final ValueChanged<PracticePassageModel> onArchive;
  final ValueChanged<PracticePassageModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 240,
      columns: const [
        AdminSimpleTableColumn(title: 'Title', flex: 3),
        AdminSimpleTableColumn(title: 'Practice set', flex: 2),
        AdminSimpleTableColumn(title: 'Order'),
        AdminSimpleTableColumn(title: 'Text'),
        AdminSimpleTableColumn(title: 'Status'),
      ],
      rows:
          items.map((item) {
            final hasText =
                item.passageText.trim().isNotEmpty ||
                item.paragraphs.any((paragraph) => paragraph.trim().isNotEmpty);
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.title),
                AdminTableText(practiceSetTitle(item.practiceSetId)),
                AdminTableText(item.orderIndex.toString()),
                AppChip(
                  text: hasText ? 'Ready' : 'Missing text',
                  type: hasText ? AppChipType.success : AppChipType.warning,
                ),
                _StatusChip(status: item.status),
              ],
              actions: Wrap(
                spacing: AppSizes.xs,
                runSpacing: AppSizes.xs,
                children: [
                  IconButton(
                    tooltip: 'Preview',
                    icon: const Icon(Icons.visibility_outlined),
                    onPressed: () => onPreview(item),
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
