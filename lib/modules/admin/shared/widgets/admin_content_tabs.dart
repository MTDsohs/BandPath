import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';

class AdminContentTabs extends StatelessWidget {
  const AdminContentTabs({super.key, required this.activeRoute});

  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    final shellController = Get.find<AdminShellController>();
    final tabs = [
      ('Task Types', AppRoutes.adminTaskTypes),
      ('Lessons', AppRoutes.adminLessons),
      ('Resources', AppRoutes.adminLessonResources),
      ('Questions', AppRoutes.adminQuestions),
      ('Practice Sets', AppRoutes.adminPracticeSets),
      ('Reading Passages', AppRoutes.adminPracticePassages),
      ('Listening Sections', AppRoutes.adminListeningSections),
      ('Timer Configs', AppRoutes.adminTimerConfigs),
    ];
    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.sm,
      children:
          tabs.map((tab) {
            final active = tab.$2 == activeRoute;
            return AppButton(
              text: tab.$1,
              type: active ? AppButtonType.primary : AppButtonType.outline,
              isFullWidth: false,
              height: 38,
              onPressed: active ? null : () => shellController.setPage(tab.$2),
            );
          }).toList(),
    );
  }
}
