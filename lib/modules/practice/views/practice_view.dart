import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/inputs/app_dropdown.dart';
import '../../../core/widgets/navigation/bandpath_shell.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../../../core/widgets/states/app_loading.dart';
import '../controllers/practice_controller.dart';

class PracticeView extends GetView<PracticeController> {
  const PracticeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BandPathShell(
      currentIndex: 2,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoading(message: 'Loading practice options...');
        }

        return ListView(
          children: [
            const ScreenHeader(
              title: 'Practice',
              subtitle: 'Practice by IELTS Part or run a full-test simulation.',
              showBack: false,
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Column(
                children: [
                  AppDropdown<String>(
                    label: 'Skill',
                    value: controller.selectedSkill.value,
                    items: const ['Reading', 'Listening'],
                    itemLabel: (item) => item,
                    onChanged: (value) {
                      if (value != null) controller.selectSkill(value);
                    },
                  ),
                  const SizedBox(height: AppSizes.lg),
                  AppDropdown<String>(
                    label: 'Practice scope',
                    value: controller.selectedScope.value,
                    items: controller.scopes,
                    itemLabel: controller.scopeLabel,
                    onChanged: (value) {
                      if (value != null) controller.selectScope(value);
                    },
                  ),
                  const SizedBox(height: AppSizes.lg),
                  if (controller.shouldShowPartSelector) ...[
                    AppDropdown<String>(
                      label: 'Part',
                      value: controller.selectedPart.value,
                      items: controller.partOptions,
                      itemLabel: controller.partLabel,
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectPart(value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSizes.lg),
                  ],
                  AppDropdown<String>(
                    label: 'Mode',
                    value: controller.selectedMode.value,
                    items: controller.modes,
                    itemLabel: controller.modeLabel,
                    onChanged: (value) {
                      if (value != null) controller.selectMode(value);
                    },
                  ),
                  const SizedBox(height: AppSizes.lg),
                  _PracticeModeCard(
                    mode: controller.selectedModeLabel,
                    description: controller.modeDescription,
                  ),
                  const SizedBox(height: AppSizes.xl),
                  AppButton(
                    text: 'Start practice',
                    onPressed: controller.startPractice,
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _PracticeModeCard extends StatelessWidget {
  const _PracticeModeCard({required this.mode, required this.description});

  final String mode;
  final String description;

  @override
  Widget build(BuildContext context) {
    final color = switch (mode) {
      'Timed' => AppColors.warning,
      'Exam' => AppColors.danger,
      _ => AppColors.success,
    };

    return AppCard(
      backgroundColor: color.withValues(alpha: 0.08),
      borderColor: color.withValues(alpha: 0.18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.tune, color: color),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$mode mode',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
