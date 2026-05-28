import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/inputs/app_dropdown.dart';
import '../controllers/settings_controller.dart';

class EditGoalForm extends GetView<SettingsController> {
  const EditGoalForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => AppDropdown<String>(
            label: 'Target band score',
            value: controller.targetBand.value,
            items: const ['6.0', '6.5', '7.0', '7.5', '8.0'],
            itemLabel: (val) => 'Band $val',
            onChanged: (val) => controller.targetBand.value = val!,
          ),
        ),
        const SizedBox(height: AppSizes.lg),
        Obx(
          () => AppDropdown<String>(
            label: 'Focus skill',
            value: controller.focusSkill.value,
            items: controller.focusSkillOptions,
            itemLabel: (val) => val,
            onChanged: (val) => controller.focusSkill.value = val!,
          ),
        ),
        const SizedBox(height: AppSizes.lg),
        _buildDatePicker(context),
        const SizedBox(height: AppSizes.lg),
        Obx(
          () => AppDropdown<int>(
            label: 'Weekly study target',
            value: controller.weeklyTargetHours.value,
            items: const [2, 5, 10, 15],
            itemLabel: (val) => '$val hours / week',
            onChanged: (val) => controller.weeklyTargetHours.value = val!,
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Exam date',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: controller.examDate.value,
              firstDate: DateTime.now(),
              lastDate: DateTime(2030),
            );
            if (date != null) controller.examDate.value = date;
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg,
              vertical: AppSizes.md,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => Text(
                    DateFormat('dd MMM yyyy').format(controller.examDate.value),
                  ),
                ),
                const Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
