import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/media/audio_asset_controls.dart';
import '../../../core/widgets/states/app_loading.dart';
import '../../../core/widgets/states/empty_state.dart';
import '../controllers/exercise_controller.dart';
import '../widgets/exercise_widgets.dart';

class ExerciseView extends GetView<ExerciseController> {
  const ExerciseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(body: AppLoading(message: 'Loading exercise...'));
      }

      if (controller.exercise.value == null) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Get.back(),
            ),
            backgroundColor: AppColors.background,
            elevation: 0,
          ),
          body: EmptyState(
            title: 'No published practice set available',
            message:
                controller.errorMessage.value.isEmpty
                    ? 'Firestore has no learner exercise data for this route.'
                    : controller.errorMessage.value,
            actionText: 'Reload',
            onAction: controller.loadExercise,
          ),
        );
      }

      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.05),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Get.back(),
          ),
          title: Text(
            controller.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Obx(
                  () => Text(
                    controller.timerString,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.md,
                  AppSizes.lg,
                  AppSizes.md,
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExerciseQuestionGrid(),
                    SizedBox(height: AppSizes.md),
                    ExerciseTabBar(),
                  ],
                ),
              ),

              Expanded(
                child: Obx(() {
                  if (controller.selectedTabIndex.value == 0) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSizes.lg),
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusLg,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.passageTitle,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (controller.hasAudio) ...[
                              const SizedBox(height: AppSizes.md),
                              Obx(() {
                                final audioPath =
                                    controller.exercise.value?.audioAssetPath;
                                final isCurrent =
                                    controller.currentAudioAssetPath.value ==
                                    audioPath;
                                return AudioAssetControls(
                                  fileName:
                                      controller.exercise.value?.audioFileName,
                                  audioAssetPath: audioPath,
                                  mimeType:
                                      controller.exercise.value?.audioMimeType,
                                  sizeBytes:
                                      controller.exercise.value?.audioSizeBytes,
                                  isPlaying: controller.isAudioPlaying.value,
                                  isLoading: controller.isAudioLoading.value,
                                  isCurrent: isCurrent,
                                  position: controller.audioPosition.value,
                                  duration: controller.audioDuration.value,
                                  errorMessage:
                                      isCurrent
                                          ? controller.audioErrorMessage.value
                                          : '',
                                  onToggle:
                                      () => controller.toggleAudio(audioPath),
                                  onSeekBackward: controller.seekAudioBackward5,
                                  onSeekForward: controller.seekAudioForward5,
                                  formatTime: controller.formatAudioTime,
                                );
                              }),
                            ] else if (controller
                                    .exercise
                                    .value
                                    ?.hasLegacyAudioBase64 ==
                                true) ...[
                              const SizedBox(height: AppSizes.md),
                              const _LegacyAudioWarning(),
                            ],
                            const SizedBox(height: AppSizes.md),
                            Text(
                              controller.passageContent,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.6,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSizes.lg,
                      vertical: AppSizes.md,
                    ),
                    child: ExerciseQuestionList(),
                  );
                }),
              ),

              Container(
                padding: const EdgeInsets.all(AppSizes.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Obx(
                  () => AppButton(
                    text: 'Submit',
                    isLoading: controller.isSubmitting.value,
                    onPressed: () => controller.submitExercise(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _LegacyAudioWarning extends StatelessWidget {
  const _LegacyAudioWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.24)),
      ),
      child: const Text(
        'Audio asset is not available in this build. This content uses legacy audio storage and needs migration.',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}
