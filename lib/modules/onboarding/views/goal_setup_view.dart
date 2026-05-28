import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/sticky_primary_cta.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/inputs/app_dropdown.dart';
import '../controllers/onboarding_controller.dart';

class GoalSetupView extends GetView<OnboardingController> {
  const GoalSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSizes.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: AppSizes.xxl),
                  Text(
                    'Set your learning goal',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSizes.sm),
                  Text(
                    'Tell us what you want to achieve so we can customize your study plan.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: AppCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(
                        () => AppDropdown<String>(
                          label: 'Target band score',
                          value: controller.targetBand.value,
                          items: controller.bandOptions,
                          itemLabel: (item) => item,
                          onChanged:
                              (val) => controller.targetBand.value = val!,
                        ),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      Obx(
                        () => AppDropdown<String>(
                          label: 'Focus skill',
                          value: controller.focusSkill.value,
                          items: controller.focusSkillOptions,
                          itemLabel: (item) => item,
                          onChanged:
                              (val) => controller.focusSkill.value = val!,
                        ),
                      ),
                      const SizedBox(height: AppSizes.lg),
                      _buildDatePicker(context),
                      const SizedBox(height: AppSizes.lg),
                      Obx(
                        () => AppDropdown<String>(
                          label: 'Weekly study target',
                          value: controller.studyHoursString.value,
                          items: controller.hoursOptions,
                          itemLabel: (val) => val,
                          onChanged:
                              (val) => controller.studyHoursString.value = val!,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Obx(
        () => StickyPrimaryCta(
          text: 'Confirm',
          isLoading: controller.isLoading.value,
          onPressed: controller.saveGoalAndContinue,
        ),
      ),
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
                    DateFormat('MM/dd/yyyy').format(controller.examDate.value),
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
