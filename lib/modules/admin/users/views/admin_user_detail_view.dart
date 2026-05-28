import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_roles.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/cards/app_metric_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/chips/skill_chip.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/user_model.dart';
import 'package:bandpath/data/repositories/admin_user_repository.dart';
import 'package:bandpath/modules/admin/users/controllers/admin_user_detail_controller.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminUserDetailView extends GetView<AdminUserDetailController> {
  const AdminUserDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading learner detail...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load learner',
            message: controller.errorMessage.value,
            onRetry: controller.loadUser,
          ),
        );
      }

      final detail = controller.detail.value;
      if (detail == null) {
        return const SizedBox(
          height: 420,
          child: EmptyState(
            title: 'Learner not found',
            message: 'The requested learner profile does not exist.',
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Learner Detail',
            subtitle: 'Review profile, goals, progress, and recent sessions.',
            actions: [
              AppButton(
                text: 'Back to users',
                icon: Icons.arrow_back,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 42,
                onPressed:
                    () => Get.find<AdminShellController>().setPage(
                      AppRoutes.adminUsers,
                    ),
              ),
              AppButton(
                text: 'Refresh',
                icon: Icons.refresh,
                type: AppButtonType.ghost,
                isFullWidth: false,
                height: 42,
                onPressed: controller.loadUser,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xl),
          _ProfileHeader(
            detail: detail,
            updatingStatus: controller.updatingStatus.value,
            onStatusSelected:
                (status) => _confirmStatusUpdate(context, detail.user, status),
          ),
          if (controller.actionErrorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Action failed',
              message: controller.actionErrorMessage.value,
            ),
          ],
          if (controller.successMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            InfoCallout(
              title: 'Saved',
              message: controller.successMessage.value,
              icon: Icons.check_circle_outline,
            ),
          ],
          const SizedBox(height: AppSizes.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 980;
              final leftWidth =
                  isWide
                      ? (constraints.maxWidth - AppSizes.lg) * 0.38
                      : constraints.maxWidth;
              final rightWidth =
                  isWide
                      ? (constraints.maxWidth - AppSizes.lg) * 0.62
                      : constraints.maxWidth;

              return Wrap(
                spacing: AppSizes.lg,
                runSpacing: AppSizes.lg,
                children: [
                  SizedBox(
                    width: leftWidth,
                    child: Column(
                      children: [
                        _ProfileCard(user: detail.user),
                        const SizedBox(height: AppSizes.lg),
                        _GoalsCard(goals: detail.learningGoals),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: rightWidth,
                    child: Column(
                      children: [
                        _ProgressCard(progress: detail.userProgress),
                        const SizedBox(height: AppSizes.lg),
                        _RecentSessionsCard(sessions: detail.recentSessions),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      );
    });
  }

  Future<void> _confirmStatusUpdate(
    BuildContext context,
    UserModel user,
    String status,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Update learner status?',
      message: 'Change ${user.name} from ${user.status} to $status.',
      confirmText: 'Update status',
      isDanger: status == AppUserStatus.disabled,
    );

    if (confirmed) {
      await controller.updateUserStatus(user.uid, status);
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.detail,
    required this.updatingStatus,
    required this.onStatusSelected,
  });

  final AdminUserDetailData detail;
  final String updatingStatus;
  final ValueChanged<String> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final user = detail.user;

    return AppCard(
      child: Wrap(
        spacing: AppSizes.xl,
        runSpacing: AppSizes.lg,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Text(
                    user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.lg),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        user.email,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Wrap(
                        spacing: AppSizes.sm,
                        runSpacing: AppSizes.sm,
                        children: [
                          _StatusChip(status: user.status),
                          if (user.focusSkill?.isNotEmpty == true)
                            SkillChip(skill: user.focusSkill!),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children:
                AppUserStatus.values.map((status) {
                  return AppButton(
                    text: updatingStatus == status ? 'Saving...' : status,
                    type:
                        status == AppUserStatus.disabled
                            ? AppButtonType.danger
                            : user.status == status
                            ? AppButtonType.secondary
                            : AppButtonType.outline,
                    isFullWidth: false,
                    height: 40,
                    onPressed:
                        updatingStatus.isNotEmpty
                            ? null
                            : () => onStatusSelected(status),
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.lg),
          _InfoRow(label: 'UID', value: user.uid),
          _InfoRow(label: 'Full name', value: user.fullName ?? 'N/A'),
          _InfoRow(label: 'Display name', value: user.displayName ?? 'N/A'),
          _InfoRow(label: 'Role', value: user.role),
          _InfoRow(
            label: 'Target band',
            value: user.targetBand?.toString() ?? 'N/A',
          ),
          _InfoRow(
            label: 'Study minutes/day',
            value: user.studyMinutesPerDay?.toString() ?? 'N/A',
          ),
          _InfoRow(label: 'Created', value: _dateTimeLabel(user.createdAt)),
          _InfoRow(
            label: 'Last active',
            value: _dateTimeLabel(user.lastActiveAt),
          ),
        ],
      ),
    );
  }
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({required this.goals});

  final List<Map<String, dynamic>> goals;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Learning goals', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.lg),
          if (goals.isEmpty)
            const EmptyState(
              title: 'No learning goals',
              message: 'No learning_goals data is available for this learner.',
              icon: Icons.flag_outlined,
            )
          else
            ...goals.map(
              (goal) => Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.md),
                child: _MapPreview(data: goal),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});

  final Map<String, dynamic>? progress;

  @override
  Widget build(BuildContext context) {
    final data = progress;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Progress', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.lg),
          if (data == null)
            const EmptyState(
              title: 'No progress data',
              message:
                  'No user_progress document is available for this learner.',
              icon: Icons.insights_outlined,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth =
                    constraints.maxWidth >= 680
                        ? (constraints.maxWidth - AppSizes.lg) / 2
                        : constraints.maxWidth;
                return Wrap(
                  spacing: AppSizes.lg,
                  runSpacing: AppSizes.lg,
                  children: [
                    SizedBox(
                      width: itemWidth,
                      child: AppMetricCard(
                        label: 'Completed sessions',
                        value: _valueLabel(data, 'completedSessions'),
                        icon: Icons.assignment_turned_in_outlined,
                        accentColor: AppColors.practice,
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: AppMetricCard(
                        label: 'Average accuracy',
                        value: _percentLabel(data),
                        icon: Icons.speed_outlined,
                        accentColor: AppColors.progress,
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: AppMetricCard(
                        label: 'Study streak',
                        value: _valueLabel(data, 'studyStreak'),
                        icon: Icons.local_fire_department_outlined,
                        accentColor: AppColors.warning,
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: AppMetricCard(
                        label: 'Minutes this week',
                        value: _valueLabel(data, 'minutesThisWeek'),
                        icon: Icons.timer_outlined,
                        accentColor: AppColors.primary,
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _RecentSessionsCard extends StatelessWidget {
  const _RecentSessionsCard({required this.sessions});

  final List<Map<String, dynamic>> sessions;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Text(
              'Recent sessions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (sessions.isEmpty)
            const SizedBox(
              height: 260,
              child: EmptyState(
                title: 'No recent sessions',
                message: 'No sessions data is available for this learner.',
                icon: Icons.history_outlined,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.lg,
                0,
                AppSizes.lg,
                AppSizes.lg,
              ),
              child: AdminSimpleTable(
                actionsWidth: 0,
                columns: const [
                  AdminSimpleTableColumn(title: 'Title', flex: 3),
                  AdminSimpleTableColumn(title: 'Skill'),
                  AdminSimpleTableColumn(title: 'Status'),
                  AdminSimpleTableColumn(title: 'Accuracy'),
                  AdminSimpleTableColumn(title: 'Date'),
                ],
                rows:
                    sessions.map((session) {
                      final skill = session['skill'] as String?;
                      return AdminSimpleTableRow(
                        cells: [
                          AdminTableText(_valueLabel(session, 'title')),
                          skill?.isNotEmpty == true
                              ? SkillChip(skill: skill!)
                              : const AdminTableText('N/A'),
                          AdminTableText(_valueLabel(session, 'status')),
                          AdminTableText(_percentLabel(session)),
                          AdminTableText(_dateValueLabel(session)),
                        ],
                      );
                    }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            entries
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.xs),
                    child: Text('${entry.key}: ${entry.value}'),
                  ),
                )
                .toList(),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final type = switch (status) {
      AppUserStatus.active => AppChipType.success,
      AppUserStatus.inactive => AppChipType.warning,
      AppUserStatus.disabled => AppChipType.danger,
      _ => AppChipType.neutral,
    };

    return AppChip(text: status, type: type, icon: Icons.circle);
  }
}

String _valueLabel(Map<String, dynamic> data, String field) {
  final value = data[field];
  if (value == null || value.toString().isEmpty) return 'N/A';
  return value.toString();
}

String _percentLabel(Map<String, dynamic> data) {
  for (final field in const [
    'averageAccuracy',
    'avgAccuracy',
    'accuracy',
    'overallAccuracy',
  ]) {
    final value = data[field];
    if (value is num) {
      final normalized = value <= 1 ? value * 100 : value;
      return '${normalized.round()}%';
    }
  }
  return 'N/A';
}

String _dateValueLabel(Map<String, dynamic> data) {
  for (final field in const [
    'completedAt',
    'lastActiveAt',
    'updatedAt',
    'createdAt',
  ]) {
    final label = _objectDateLabel(data[field]);
    if (label != null) return label;
  }
  return 'N/A';
}

String _dateTimeLabel(DateTime? date) {
  if (date == null) return 'N/A';
  return _formatDate(date.toLocal());
}

String? _objectDateLabel(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return _formatDate(value.toLocal());
  if (value is String) {
    final date = DateTime.tryParse(value);
    return date == null ? null : _formatDate(date.toLocal());
  }
  try {
    final converted = (value as dynamic).toDate();
    if (converted is DateTime) return _formatDate(converted.toLocal());
  } catch (_) {}
  return null;
}

String _formatDate(DateTime date) {
  return '${date.year}-${_two(date.month)}-${_two(date.day)} ${_two(date.hour)}:${_two(date.minute)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
