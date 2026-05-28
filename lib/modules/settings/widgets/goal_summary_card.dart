import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../controllers/settings_controller.dart';

class GoalSummaryCard extends GetView<SettingsController> {
  const GoalSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.userProfile.value;

      String formattedDate = 'Not set';
      if (user != null) {
        formattedDate = DateFormat(
          'dd MMM yyyy',
        ).format(controller.examDate.value);
      }

      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Learning goal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.md),

            _buildInfoRow(
              Icons.adjust,
              'Target band: ${user?.targetBand ?? "N/A"}',
            ),
            const SizedBox(height: AppSizes.sm),

            _buildInfoRow(
              Icons.track_changes,
              'Focus skill: ${controller.focusSkill.value}',
            ),
            const SizedBox(height: AppSizes.sm),

            _buildInfoRow(Icons.calendar_today, 'Exam date: $formattedDate'),
            const SizedBox(height: AppSizes.sm),

            _buildInfoRow(
              Icons.access_time,
              'Weekly target: ${controller.weeklyTargetHours.value} hours',
            ),

            const SizedBox(height: AppSizes.lg),
            OutlinedButton(
              onPressed: () => Get.toNamed(AppRoutes.editGoal),
              child: const Text(
                'Edit goal',
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.secondary),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
