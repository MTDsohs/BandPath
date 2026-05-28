import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../controllers/settings_controller.dart';
import '../widgets/goal_summary_card.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/settings_menu_group.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(
          () =>
              controller.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    children: [
                      const ScreenHeader(title: 'Profile'),
                      const ProfileHeaderCard(),
                      const SizedBox(height: AppSizes.lg),
                      const GoalSummaryCard(),
                      const SizedBox(height: AppSizes.lg),
                      const SettingsMenuGroup(),
                      const SizedBox(height: AppSizes.xl),
                      _buildLogoutButton(),
                    ],
                  ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return InkWell(
      onTap: controller.logout,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          color: AppColors.danger.withValues(alpha: 0.05),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: AppColors.danger, size: 18),
            SizedBox(width: AppSizes.sm),
            Text(
              'Log out',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
