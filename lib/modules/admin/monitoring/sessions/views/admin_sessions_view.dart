import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/session_model.dart';
import 'package:bandpath/modules/admin/monitoring/sessions/controllers/admin_sessions_controller.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminSessionsView extends GetView<AdminSessionsController> {
  const AdminSessionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.sessions.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading sessions...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.sessions.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load sessions',
            message: controller.errorMessage.value,
            onRetry: controller.loadSessions,
          ),
        );
      }

      final sessions = controller.filteredSessions;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Sessions Monitoring',
            subtitle:
                'Inspect real Firestore practice and exam sessions with admin filters.',
            actions: [
              AppButton(
                text: 'Refresh',
                icon: Icons.refresh,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 42,
                onPressed: controller.loadSessions,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
          const SizedBox(height: AppSizes.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child:
                sessions.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No sessions found',
                        message:
                            'Try clearing filters or checking another user_id.',
                        icon: Icons.monitor_heart_outlined,
                      ),
                    )
                    : _SessionsTable(sessions: sessions),
          ),
        ],
      );
    });
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminSessionsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final itemWidth =
              width >= 1000 ? (width - AppSizes.lg * 4) / 5 : 260.0;
          return Wrap(
            spacing: AppSizes.lg,
            runSpacing: AppSizes.md,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: itemWidth,
                child: AppTextField(
                  controller: controller.userIdController,
                  label: 'user_id',
                  hint: 'Filter by user_id',
                  prefixIcon: Icons.person_search_outlined,
                  onChanged: controller.updateUserIdFilter,
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: AppDropdown<String>(
                  label: 'Skill',
                  value: controller.selectedSkill.value,
                  items: controller.skillOptions,
                  itemLabel: (value) => value.isEmpty ? 'All skills' : value,
                  onChanged: controller.updateSkillFilter,
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: AppDropdown<String>(
                  label: 'Mode',
                  value: controller.selectedMode.value,
                  items: controller.modeOptions,
                  itemLabel: (value) => value.isEmpty ? 'All modes' : value,
                  onChanged: controller.updateModeFilter,
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: AppDropdown<String>(
                  label: 'Status',
                  value: controller.selectedStatus.value,
                  items: controller.statusOptions,
                  itemLabel: (value) => value.isEmpty ? 'All statuses' : value,
                  onChanged: controller.updateStatusFilter,
                ),
              ),
              SizedBox(
                width: itemWidth,
                child: AppTextField(
                  controller: controller.searchController,
                  label: 'Search',
                  hint: 'Session, uid, mode...',
                  prefixIcon: Icons.search,
                  onChanged: controller.updateSearch,
                  suffixIcon: IconButton(
                    tooltip: 'Clear filters',
                    onPressed: controller.clearFilters,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SessionsTable extends StatelessWidget {
  const _SessionsTable({required this.sessions});

  final List<SessionModel> sessions;

  @override
  Widget build(BuildContext context) {
    final shellController = Get.find<AdminShellController>();
    return AdminSimpleTable(
      actionsWidth: 120,
      columns: const [
        AdminSimpleTableColumn(title: 'Session', flex: 2),
        AdminSimpleTableColumn(title: 'User', flex: 2),
        AdminSimpleTableColumn(title: 'Skill / Mode', flex: 2),
        AdminSimpleTableColumn(title: 'Score'),
        AdminSimpleTableColumn(title: 'Accuracy'),
        AdminSimpleTableColumn(title: 'Time spent'),
        AdminSimpleTableColumn(title: 'Status'),
        AdminSimpleTableColumn(title: 'Completed / Updated', flex: 2),
      ],
      rows:
          sessions.map((session) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(_shortId(session.id)),
                AdminTableText(session.uid.isEmpty ? 'N/A' : session.uid),
                AdminTableText(
                  '${_fallback(session.skill)} / ${_fallback(session.mode)}',
                ),
                AdminTableText(_numberLabel(session.score)),
                AdminTableText(_percentLabel(session.accuracy)),
                AdminTableText(_durationLabel(session.timeSpentSeconds)),
                _StatusChip(status: session.status),
                AdminTableText(_dateLabel(session.sortDate)),
              ],
              actions: AppButton(
                text: 'Detail',
                icon: Icons.open_in_new,
                type: AppButtonType.ghost,
                isFullWidth: false,
                height: 36,
                onPressed:
                    () => shellController.setDetailPage(
                      AppRoutes.adminSessionDetail,
                      id: session.id,
                    ),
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
    final value = status.isEmpty ? 'unknown' : status;
    final type = switch (value.toLowerCase()) {
      'completed' || 'submitted' => AppChipType.success,
      'in_progress' => AppChipType.info,
      'abandoned' || 'failed' => AppChipType.warning,
      _ => AppChipType.neutral,
    };
    return AppChip(text: value, type: type);
  }
}

String _shortId(String id) =>
    id.length <= 12 ? id : '${id.substring(0, 12)}...';
String _fallback(String value) => value.trim().isEmpty ? 'N/A' : value;
String _numberLabel(num? value) =>
    value == null ? 'N/A' : value.toStringAsFixed(value % 1 == 0 ? 0 : 1);
String _percentLabel(num? value) {
  if (value == null) return 'N/A';
  final normalized = value <= 1 ? value * 100 : value;
  return '${normalized.toStringAsFixed(1)}%';
}

String _durationLabel(int? seconds) {
  if (seconds == null) return 'N/A';
  final minutes = seconds ~/ 60;
  final remainder = seconds % 60;
  return '${minutes}m ${remainder}s';
}

String _dateLabel(DateTime? value) {
  if (value == null) return 'N/A';
  return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')} ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
}
