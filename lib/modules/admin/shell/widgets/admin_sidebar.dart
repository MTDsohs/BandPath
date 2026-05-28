import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.isCollapsed,
    required this.onToggle,
    this.isDrawer = false,
  });

  final bool isCollapsed;
  final VoidCallback onToggle;
  final bool isDrawer;

  static const _items = [
    _AdminSidebarItem(
      'Dashboard',
      Icons.dashboard_outlined,
      AppRoutes.adminDashboard,
    ),
    _AdminSidebarItem('Users', Icons.people_alt_outlined, AppRoutes.adminUsers),
    _AdminSidebarItem(
      'Content',
      Icons.library_books_outlined,
      AppRoutes.adminTaskTypes,
    ),
    _AdminSidebarItem(
      'Practice',
      Icons.assignment_outlined,
      AppRoutes.adminPracticeSets,
    ),
    _AdminSidebarItem(
      'Monitoring',
      Icons.monitor_heart_outlined,
      AppRoutes.adminSessions,
    ),
    _AdminSidebarItem(
      'Review',
      Icons.rate_review_outlined,
      AppRoutes.adminReview,
    ),
    _AdminSidebarItem('System', Icons.settings_outlined, AppRoutes.adminSystem),
  ];

  @override
  Widget build(BuildContext context) {
    final width = isDrawer ? 280.0 : (isCollapsed ? 84.0 : 280.0);
    final controller = Get.find<AdminShellController>();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: width,
      color: const Color(0xFF0F172A),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: const Icon(
                      Icons.school_outlined,
                      color: Colors.white,
                    ),
                  ),
                  if (!isCollapsed || isDrawer) ...[
                    const SizedBox(width: AppSizes.md),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BandPath',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Admin Console',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                itemCount: _items.length,
                separatorBuilder:
                    (_, __) => const SizedBox(height: AppSizes.xs),
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final isEnabled = item.route != null;

                  return Obx(() {
                    final isSelected =
                        item.route != null &&
                        controller.isSelected(item.route!);

                    return Tooltip(
                      message: isCollapsed && !isDrawer ? item.label : '',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        onTap:
                            isEnabled
                                ? () {
                                  if (isDrawer) Get.back<void>();
                                  controller.setPage(item.route!);
                                }
                                : null,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                isCollapsed && !isDrawer
                                    ? AppSizes.sm
                                    : AppSizes.md,
                            vertical: AppSizes.md,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? Colors.white.withValues(alpha: 0.12)
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusMd,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment:
                                isCollapsed && !isDrawer
                                    ? MainAxisAlignment.center
                                    : MainAxisAlignment.start,
                            children: [
                              Icon(
                                item.icon,
                                color:
                                    isEnabled
                                        ? Colors.white
                                        : const Color(0xFF64748B),
                                size: 20,
                              ),
                              if (!isCollapsed || isDrawer) ...[
                                const SizedBox(width: AppSizes.md),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      color:
                                          isEnabled
                                              ? Colors.white
                                              : const Color(0xFF64748B),
                                      fontWeight:
                                          isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (!isEnabled)
                                  const Text(
                                    'Soon',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            if (!isDrawer)
              IconButton(
                tooltip: isCollapsed ? 'Expand sidebar' : 'Collapse sidebar',
                color: Colors.white70,
                onPressed: onToggle,
                icon: Icon(
                  isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdminSidebarItem {
  const _AdminSidebarItem(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String? route;
}
