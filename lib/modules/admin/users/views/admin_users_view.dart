import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_roles.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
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
import 'package:bandpath/data/models/user_model.dart';
import 'package:bandpath/modules/admin/users/controllers/admin_users_controller.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminUsersView extends GetView<AdminUsersController> {
  const AdminUsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasError = controller.errorMessage.value.isNotEmpty;

      if (controller.isLoading.value && controller.users.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading learners...'),
        );
      }

      if (hasError && controller.users.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load learners',
            message: controller.errorMessage.value,
            onRetry: controller.loadUsers,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'User Management',
            subtitle:
                'Search, filter, inspect, and manage learner accounts from a desktop table workspace.',
            actions: [
              AppButton(
                text: 'Refresh',
                icon: Icons.refresh,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 42,
                onPressed: controller.loadUsers,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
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
          const SizedBox(height: AppSizes.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.users.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No learners found',
                        message:
                            'Try another search term or clear the status filter.',
                        icon: Icons.people_outline,
                      ),
                    )
                    : _LearnersTable(
                      users: controller.users,
                      updatingUserId: controller.updatingUserId.value,
                      onStatusSelected:
                          (user, status) =>
                              _confirmStatusUpdate(context, user, status),
                    ),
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminUsersController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final search = SizedBox(
            width: isWide ? constraints.maxWidth - 300 : constraints.maxWidth,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search by email, display name, or full name',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
              textInputAction: TextInputAction.search,
            ),
          );
          final status = SizedBox(
            width: isWide ? 252 : constraints.maxWidth,
            child: AppDropdown<String>(
              value: controller.selectedStatus.value,
              items: controller.statusFilterOptions,
              itemLabel: (value) => value.isEmpty ? 'All statuses' : value,
              onChanged: controller.updateStatusFilter,
            ),
          );

          return Wrap(
            spacing: AppSizes.lg,
            runSpacing: AppSizes.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [search, status],
          );
        },
      ),
    );
  }
}

class _LearnersTable extends StatelessWidget {
  const _LearnersTable({
    required this.users,
    required this.updatingUserId,
    required this.onStatusSelected,
  });

  final List<UserModel> users;
  final String updatingUserId;
  final void Function(UserModel user, String status) onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final shellController = Get.find<AdminShellController>();
    return AdminSimpleTable(
      actionsWidth: 260,
      columns: const [
        AdminSimpleTableColumn(title: 'Name / Email', flex: 3),
        AdminSimpleTableColumn(title: 'Status'),
        AdminSimpleTableColumn(title: 'Focus skill'),
        AdminSimpleTableColumn(title: 'Created'),
        AdminSimpleTableColumn(title: 'Last active'),
      ],
      rows:
          users.map((user) {
            final isUpdating = updatingUserId == user.uid;
            return AdminSimpleTableRow(
              cells: [
                _NameCell(user: user),
                _StatusChip(status: user.status),
                user.focusSkill?.isNotEmpty == true
                    ? SkillChip(skill: user.focusSkill!)
                    : const AdminTableText('N/A'),
                AdminTableText(_dateLabel(user.createdAt)),
                AdminTableText(_dateLabel(user.lastActiveAt)),
              ],
              actions: Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: [
                  AppButton(
                    text: 'Detail',
                    icon: Icons.open_in_new,
                    type: AppButtonType.ghost,
                    isFullWidth: false,
                    height: 36,
                    onPressed:
                        () => shellController.setDetailPage(
                          AppRoutes.adminUserDetail,
                          id: user.uid,
                        ),
                  ),
                  MenuAnchor(
                    menuChildren:
                        AppUserStatus.values.map((status) {
                          return MenuItemButton(
                            onPressed: () => onStatusSelected(user, status),
                            child: Text(status),
                          );
                        }).toList(),
                    builder: (context, menuController, child) {
                      return AppButton(
                        text: isUpdating ? 'Saving...' : 'Status',
                        icon: Icons.tune,
                        type: AppButtonType.outline,
                        isFullWidth: false,
                        height: 36,
                        onPressed:
                            isUpdating
                                ? null
                                : () {
                                  if (menuController.isOpen) {
                                    menuController.close();
                                  } else {
                                    menuController.open();
                                  }
                                },
                      );
                    },
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }
}

class _NameCell extends StatelessWidget {
  const _NameCell({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminTableText(
          user.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSizes.xs),
        AdminTableText(
          user.email,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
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

String _dateLabel(DateTime? date) {
  if (date == null) return 'N/A';
  final local = date.toLocal();
  return '${local.year}-${_two(local.month)}-${_two(local.day)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
