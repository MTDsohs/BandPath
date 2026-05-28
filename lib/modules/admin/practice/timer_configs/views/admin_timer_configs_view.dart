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
import 'package:bandpath/data/models/timer_config_model.dart';
import 'package:bandpath/modules/admin/practice/timer_configs/controllers/admin_timer_configs_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminTimerConfigsView extends GetView<AdminTimerConfigsController> {
  const AdminTimerConfigsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.timerConfigs.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading timer configs...'),
        );
      }
      if (controller.errorMessage.value.isNotEmpty &&
          controller.timerConfigs.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load timer configs',
            message: controller.errorMessage.value,
            onRetry: controller.loadTimerConfigs,
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Timer Configs',
            subtitle:
                'Create reusable Firestore timer presets for timed practice sets.',
            actions: [
              AppButton(
                text: 'New timer',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showTimerDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminTimerConfigs),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Timer action failed',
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
                controller.timerConfigs.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No timer configs',
                        message: 'Create a timer preset for timed sets.',
                        icon: Icons.timer_outlined,
                      ),
                    )
                    : _TimerConfigsTable(
                      items: controller.timerConfigs,
                      onEdit: (item) => _showTimerDialog(context, item: item),
                      onToggle: controller.toggleTimerConfigActive,
                      onArchive: (item) => _confirmArchive(context, item),
                    ),
          ),
        ],
      );
    });
  }

  Future<void> _showTimerDialog(
    BuildContext context, {
    TimerConfigModel? item,
  }) async {
    final nameController = TextEditingController(text: item?.name ?? '');
    var durationMinutes = item?.durationMinutes ?? 20;
    var durationSeconds = item?.durationSeconds ?? 0;
    var mode = item?.mode ?? TimerModes.countdown;
    var isActive = item?.isActive ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setState) => AlertDialog(
                  title: Text(
                    item == null ? 'Create timer config' : 'Edit timer config',
                  ),
                  content: SizedBox(
                    width: 520,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppTextField(label: 'Name', controller: nameController),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown<int>(
                                label: 'Duration minutes',
                                value: durationMinutes,
                                items: List<int>.generate(
                                  181,
                                  (index) => index,
                                ),
                                itemLabel:
                                    (value) =>
                                        value == 0
                                            ? '0 minutes'
                                            : '$value minutes',
                                onChanged:
                                    (value) => setState(
                                      () => durationMinutes = value ?? 0,
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppDropdown<int>(
                                label: 'Seconds',
                                value: durationSeconds,
                                items: List<int>.generate(60, (index) => index),
                                itemLabel:
                                    (value) =>
                                        value == 1
                                            ? '1 second'
                                            : '$value seconds',
                                onChanged:
                                    (value) => setState(
                                      () => durationSeconds = value ?? 0,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppDropdown<String>(
                          label: 'Mode',
                          value: mode,
                          items: TimerModes.values,
                          itemLabel: (value) => value,
                          onChanged:
                              (value) => setState(() => mode = value ?? mode),
                        ),
                        const SizedBox(height: AppSizes.md),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Active'),
                          value: isActive,
                          onChanged:
                              (value) => setState(() => isActive = value),
                        ),
                      ],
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
          ),
    );
    if (saved != true) return;
    final model = TimerConfigModel(
      id: item?.id ?? '',
      name: nameController.text,
      durationMinutes: durationMinutes,
      durationSeconds: durationSeconds,
      mode: mode,
      isActive: isActive,
      status: item?.status ?? ContentStatus.draft,
      createdAt: item?.createdAt,
    );
    if (item == null) {
      await controller.createTimerConfig(model);
    } else {
      await controller.updateTimerConfig(model);
    }
  }

  Future<void> _confirmArchive(
    BuildContext context,
    TimerConfigModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Archive timer config?',
      message:
          'Archived timers become inactive and should not be assigned to new sets.',
      confirmText: 'Archive',
      isDanger: true,
    )) {
      await controller.archiveTimerConfig(item.id);
    }
  }
}

class _TimerConfigsTable extends StatelessWidget {
  const _TimerConfigsTable({
    required this.items,
    required this.onEdit,
    required this.onToggle,
    required this.onArchive,
  });

  final List<TimerConfigModel> items;
  final ValueChanged<TimerConfigModel> onEdit;
  final void Function(String id, bool isActive) onToggle;
  final ValueChanged<TimerConfigModel> onArchive;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 112,
      columns: const [
        AdminSimpleTableColumn(title: 'Name', flex: 3),
        AdminSimpleTableColumn(title: 'Duration'),
        AdminSimpleTableColumn(title: 'Mode'),
        AdminSimpleTableColumn(title: 'Active'),
        AdminSimpleTableColumn(title: 'Status'),
      ],
      rows:
          items.map((item) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.name),
                AdminTableText(
                  '${item.durationMinutes}m ${item.durationSeconds}s',
                ),
                AppChip(text: item.mode, type: AppChipType.info),
                Switch(
                  value: item.isActive,
                  onChanged: (value) => onToggle(item.id, value),
                ),
                AppChip(
                  text: item.status,
                  type:
                      item.status == ContentStatus.archived
                          ? AppChipType.danger
                          : AppChipType.success,
                ),
              ],
              actions: Wrap(
                spacing: AppSizes.xs,
                runSpacing: AppSizes.xs,
                children: [
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => onEdit(item),
                  ),
                  IconButton(
                    tooltip: 'Archive',
                    icon: const Icon(Icons.archive_outlined),
                    onPressed:
                        item.status == ContentStatus.archived
                            ? null
                            : () => onArchive(item),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }
}
