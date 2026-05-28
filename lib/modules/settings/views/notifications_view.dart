import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../controllers/settings_controller.dart';
import '../widgets/notification_toggle_item.dart';

class NotificationsView extends GetView<SettingsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Notifications',
              subtitle: 'Stay on track with gentle reminders',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.lg),
                children: [
                  Obx(
                    () => NotificationToggleItem(
                      title: 'Daily study reminder',
                      subtitle: 'A friendly nudge to keep your streak going',
                      value: controller.dailyReminder.value,
                      onChanged:
                          (val) => controller.updateNotificationPreference(
                            'dailyReminder',
                            val,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  Obx(
                    () => NotificationToggleItem(
                      title: 'Weekly summary',
                      subtitle:
                          'Receive a summary of your weekly practice progress',
                      value: controller.weeklySummary.value,
                      onChanged:
                          (val) => controller.updateNotificationPreference(
                            'weeklySummary',
                            val,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  Obx(
                    () => NotificationToggleItem(
                      title: 'Practice reminder',
                      subtitle:
                          'Suggests revisiting areas where you need more practice',
                      value: controller.practiceReminder.value,
                      onChanged:
                          (val) => controller.updateNotificationPreference(
                            'practiceReminder',
                            val,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.md),
                  Obx(
                    () => NotificationToggleItem(
                      title: 'Review reminder',
                      subtitle: 'Remind you to review wrong answers',
                      value: controller.reviewReminder.value,
                      onChanged:
                          (val) => controller.updateNotificationPreference(
                            'reviewReminder',
                            val,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: AppButton(
                text: 'Save preferences',
                onPressed: controller.saveNotificationPreferences,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
