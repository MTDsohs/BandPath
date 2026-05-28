import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../controllers/settings_controller.dart';
import '../widgets/edit_goal_form.dart';

class EditGoalView extends GetView<SettingsController> {
  const EditGoalView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Edit Goal',
              subtitle: 'Adjust your target and timeline',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.lg),
                children: const [AppCard(child: EditGoalForm())],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Obx(
                () => AppButton(
                  text: 'Save changes',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.saveGoal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
