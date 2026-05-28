import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/navigation/bandpath_shell.dart';
import '../../../core/widgets/states/loading_skeleton.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_attention_and_stats.dart';
import '../widgets/home_header.dart';
import '../widgets/home_recommendation_section.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BandPathShell(
      currentIndex: 0,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Padding(
            padding: EdgeInsets.all(AppSizes.lg),
            child: LoadingSkeleton(),
          );
        }

        final continueTask = controller.continueTask.value;
        final recommendedTasks = controller.recommendedTasks.toList();
        final needAttentionTask = controller.needAttentionTask.value;

        return ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            const HomeHeader(),
            const SizedBox(height: AppSizes.xl),

            const Text(
              'Recommended for you',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.md),
            if (continueTask != null) ...[
              HomeContinueCard(task: continueTask),
              const SizedBox(height: AppSizes.md),
            ],
            for (final task in recommendedTasks)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.md),
                child: HomeNextLessonCard(task: task),
              ),

            const SizedBox(height: AppSizes.xl),
            const Text(
              'Needs attention',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.md),
            if (needAttentionTask != null)
              HomeAttentionCard(
                task: needAttentionTask,
                onTap:
                    () => Get.toNamed(
                      AppRoutes.taskTypeDetail,
                      arguments: {'taskTypeId': needAttentionTask.id},
                    ),
              )
            else
              HomeAttentionEmptyCard(onTap: () => Get.toNamed(AppRoutes.learn)),

            const SizedBox(height: AppSizes.xl),
            const Text(
              'Goal countdown',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.md),
            const HomeCountdownCard(),
            const SizedBox(height: AppSizes.xl),
          ],
        );
      }),
    );
  }
}
