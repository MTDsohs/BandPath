import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/data/models/publishing_record_model.dart';
import 'package:bandpath/data/models/qa_issue_model.dart';
import 'package:bandpath/modules/admin/system/controllers/admin_system_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminSystemView extends GetView<AdminSystemController> {
  const AdminSystemView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value &&
          controller.publishingRecords.isEmpty &&
          controller.qaIssues.isEmpty &&
          controller.activityLogs.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading system data...'),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminPageHeader(
            title: 'Admin System',
            subtitle: 'Control publishing, validation issues, and audit logs.',
          ),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'System action failed',
              message: controller.errorMessage.value,
            ),
          ],
          if (controller.actionMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            InfoCallout(
              title: 'Done',
              message: controller.actionMessage.value,
              icon: Icons.check_circle_outline,
            ),
          ],
          const SizedBox(height: AppSizes.lg),
          _buildPublishingSection(context),
          const SizedBox(height: AppSizes.xl),
          _buildQaIssuesSection(context),
          const SizedBox(height: AppSizes.xl),
          _buildActivityLogsSection(context),
        ],
      );
    });
  }

  Widget _buildPublishingSection(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Publishing Records',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.sm),
          const Text(
            'Publish or archive supported content entities and review recent publishing history.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.lg),
          Wrap(
            spacing: AppSizes.md,
            runSpacing: AppSizes.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 200,
                child: AppDropdown<String>(
                  label: 'Publish entity type',
                  value: controller.selectedPublishEntityType.value,
                  items: controller.publishEntityTypeOptions,
                  itemLabel: _label,
                  onChanged: controller.updatePublishEntityType,
                ),
              ),
              SizedBox(
                width: 260,
                child: AppTextField(
                  label: 'Entity id',
                  controller: controller.publishEntityIdController,
                ),
              ),
              SizedBox(
                width: 180,
                child: AppDropdown<String>(
                  label: 'Target status',
                  value: controller.selectedPublishTargetStatus.value,
                  items: controller.targetStatusOptions,
                  itemLabel: _label,
                  onChanged: controller.updatePublishTargetStatus,
                ),
              ),
              AppButton(
                text: 'Publish',
                isFullWidth: false,
                height: 48,
                onPressed: () => _confirmPublish(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          Wrap(
            spacing: AppSizes.md,
            runSpacing: AppSizes.md,
            children: [
              SizedBox(
                width: 220,
                child: AppDropdown<String>(
                  label: 'Filter entity type',
                  value: controller.publishingEntityTypeFilter.value,
                  items: controller.entityTypeOptions,
                  itemLabel:
                      (value) =>
                          value.isEmpty ? 'All entity types' : _label(value),
                  onChanged: controller.updatePublishingEntityTypeFilter,
                ),
              ),
              SizedBox(
                width: 180,
                child: AppDropdown<String>(
                  label: 'Filter action',
                  value: controller.publishingActionFilter.value,
                  items: controller.actionOptions,
                  itemLabel:
                      (value) => value.isEmpty ? 'All actions' : _label(value),
                  onChanged: controller.updatePublishingActionFilter,
                ),
              ),
              AppButton(
                text: 'Refresh',
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 48,
                onPressed: controller.loadPublishingRecords,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          controller.publishingRecords.isEmpty
              ? const SizedBox(
                height: 220,
                child: EmptyState(
                  title: 'No publishing records',
                  message: 'Publish or archive an entity to create records.',
                  icon: Icons.publish_outlined,
                ),
              )
              : AdminSimpleTable(
                actionsWidth: 180,
                columns: const [
                  AdminSimpleTableColumn(title: 'Entity', flex: 3),
                  AdminSimpleTableColumn(title: 'Action'),
                  AdminSimpleTableColumn(title: 'Target'),
                  AdminSimpleTableColumn(title: 'Validation'),
                  AdminSimpleTableColumn(title: 'Actor', flex: 2),
                  AdminSimpleTableColumn(title: 'Created'),
                ],
                rows:
                    controller.publishingRecords.map((item) {
                      return AdminSimpleTableRow(
                        cells: [
                          AdminTableText('${item.entityType}/${item.entityId}'),
                          AdminTableText(_label(item.action)),
                          AdminTableText(_label(item.targetStatus)),
                          AdminTableText(_empty(item.validationStatus)),
                          AdminTableText(_empty(item.actorEmail)),
                          AdminTableText(_date(item.createdAt)),
                        ],
                        actions: Wrap(
                          spacing: AppSizes.sm,
                          runSpacing: AppSizes.sm,
                          children: [
                            AppButton(
                              text: 'Open',
                              type: AppButtonType.ghost,
                              isFullWidth: false,
                              height: 36,
                              onPressed:
                                  () => controller.openEntity(
                                    item.entityType,
                                    item.entityId,
                                  ),
                            ),
                            AppButton(
                              text: 'Archive',
                              type: AppButtonType.danger,
                              isFullWidth: false,
                              height: 36,
                              onPressed:
                                  () => _confirmArchiveEntity(context, item),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
              ),
        ],
      ),
    );
  }

  Widget _buildQaIssuesSection(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('QA Issues', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.sm),
          const Text(
            'Review validation issues and mark them resolved or ignored.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.lg),
          Wrap(
            spacing: AppSizes.md,
            runSpacing: AppSizes.md,
            children: [
              SizedBox(
                width: 180,
                child: AppDropdown<String>(
                  label: 'Status',
                  value: controller.qaStatusFilter.value,
                  items: controller.qaStatusOptions,
                  itemLabel:
                      (value) => value.isEmpty ? 'All statuses' : _label(value),
                  onChanged: controller.updateQaStatusFilter,
                ),
              ),
              SizedBox(
                width: 180,
                child: AppDropdown<String>(
                  label: 'Severity',
                  value: controller.qaSeverityFilter.value,
                  items: controller.qaSeverityOptions,
                  itemLabel:
                      (value) =>
                          value.isEmpty ? 'All severities' : _label(value),
                  onChanged: controller.updateQaSeverityFilter,
                ),
              ),
              AppButton(
                text: 'Refresh',
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 48,
                onPressed: controller.loadQaIssues,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          controller.qaIssues.isEmpty
              ? const SizedBox(
                height: 220,
                child: EmptyState(
                  title: 'No QA issues',
                  message: 'Validation issues will appear here.',
                  icon: Icons.rule_folder_outlined,
                ),
              )
              : AdminSimpleTable(
                actionsWidth: 260,
                columns: const [
                  AdminSimpleTableColumn(title: 'Issue', flex: 3),
                  AdminSimpleTableColumn(title: 'Entity', flex: 3),
                  AdminSimpleTableColumn(title: 'Status'),
                  AdminSimpleTableColumn(title: 'Severity'),
                  AdminSimpleTableColumn(title: 'Created'),
                ],
                rows:
                    controller.qaIssues.map((item) {
                      return AdminSimpleTableRow(
                        cells: [
                          AdminTableText(item.title),
                          AdminTableText('${item.entityType}/${item.entityId}'),
                          AdminTableText(_label(item.status)),
                          AdminTableText(_label(item.severity)),
                          AdminTableText(_date(item.createdAt)),
                        ],
                        actions: Wrap(
                          spacing: AppSizes.sm,
                          runSpacing: AppSizes.sm,
                          children: [
                            AppButton(
                              text: 'Open',
                              type: AppButtonType.ghost,
                              isFullWidth: false,
                              height: 36,
                              onPressed:
                                  () => controller.openEntity(
                                    item.entityType,
                                    item.entityId,
                                  ),
                            ),
                            AppButton(
                              text: 'Resolve',
                              type: AppButtonType.outline,
                              isFullWidth: false,
                              height: 36,
                              onPressed:
                                  item.status == QaIssueStatus.open
                                      ? () => controller.resolveQaIssue(item.id)
                                      : null,
                            ),
                            AppButton(
                              text: 'Ignore',
                              type: AppButtonType.outline,
                              isFullWidth: false,
                              height: 36,
                              onPressed:
                                  item.status == QaIssueStatus.open
                                      ? () => controller.ignoreQaIssue(item.id)
                                      : null,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
              ),
        ],
      ),
    );
  }

  Widget _buildActivityLogsSection(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activity Logs', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.sm),
          const Text(
            'Audit trail for admin publishing and QA activity.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.lg),
          AppButton(
            text: 'Refresh logs',
            type: AppButtonType.outline,
            isFullWidth: false,
            height: 42,
            onPressed: controller.loadActivityLogs,
          ),
          const SizedBox(height: AppSizes.lg),
          controller.activityLogs.isEmpty
              ? const SizedBox(
                height: 220,
                child: EmptyState(
                  title: 'No activity logs',
                  message: 'Admin activity will appear here.',
                  icon: Icons.history_outlined,
                ),
              )
              : AdminSimpleTable(
                actionsWidth: 0,
                columns: const [
                  AdminSimpleTableColumn(title: 'Actor', flex: 2),
                  AdminSimpleTableColumn(title: 'Action'),
                  AdminSimpleTableColumn(title: 'Entity type'),
                  AdminSimpleTableColumn(title: 'Entity id', flex: 3),
                  AdminSimpleTableColumn(title: 'Created'),
                ],
                rows:
                    controller.activityLogs.map((item) {
                      return AdminSimpleTableRow(
                        cells: [
                          AdminTableText(_empty(item.actorEmail)),
                          AdminTableText(_label(item.action)),
                          AdminTableText(_label(item.entityType)),
                          AdminTableText(item.entityId),
                          AdminTableText(_date(item.createdAt)),
                        ],
                      );
                    }).toList(),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmPublish(BuildContext context) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Publish entity?',
      message:
          'This validates and updates the entity status to ${controller.selectedPublishTargetStatus.value}.',
      confirmText: 'Publish',
    );
    if (confirmed) await controller.publishSelectedEntity();
  }

  Future<void> _confirmArchiveEntity(
    BuildContext context,
    PublishingRecordModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive entity?',
      message: 'Archive ${item.entityType}/${item.entityId}?',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) {
      await controller.archiveEntity(item.entityType, item.entityId);
    }
  }

  String _label(String value) {
    if (value.isEmpty) return '-';
    return value.replaceAll('_', ' ');
  }

  String _empty(String value) => value.trim().isEmpty ? '-' : value;

  String _date(DateTime? value) {
    if (value == null) return '-';
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }
}
