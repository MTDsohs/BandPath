import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/media/audio_asset_controls.dart';
import '../../../core/widgets/states/app_loading.dart';
import '../../../core/widgets/states/empty_state.dart';
import '../../../data/models/exercise_model.dart';
import '../controllers/practice_exam_controller.dart';

class PracticeExamView extends GetView<PracticeExamController> {
  const PracticeExamView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(
          body: AppLoading(message: 'Loading full test...'),
        );
      }

      final errorMessage = controller.errorMessage.value;
      if (errorMessage.trim().isNotEmpty) {
        return Scaffold(
          appBar: AppBar(),
          body: EmptyState(
            title: 'Full test is not ready',
            message: errorMessage,
          ),
        );
      }

      final part = controller.currentPart;
      if (part == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(
            title: 'No published practice test',
            message:
                'Firestore has no published practice sets with questions for this skill.',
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
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Part ${controller.partLabel} - ${controller.mode.value}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Text(
                  controller.timerString,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PartProgress(parts: controller.parts),
                    const SizedBox(height: AppSizes.md),
                    _QuestionGrid(part: part),
                    const SizedBox(height: AppSizes.md),
                    const _PracticeExamTabBar(),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.selectedTabIndex.value == 0) {
                    return _PracticeContentTab(part: part);
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.lg,
                      vertical: AppSizes.md,
                    ),
                    child: _PracticeQuestionList(part: part),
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
                child: AppButton(
                  text: controller.isLastPart ? 'Submit' : 'Next Part',
                  onPressed: () => controller.nextOrSubmit(context),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _PartProgress extends GetView<PracticeExamController> {
  const _PartProgress({required this.parts});

  final List<ExerciseSetModel> parts;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Row(
        children: List.generate(parts.length, (index) {
          final isActive = index == controller.currentPartIndex.value;
          final isDone = index < controller.currentPartIndex.value;
          return Expanded(
            child: Container(
              height: 6,
              margin: EdgeInsets.only(
                right: index == parts.length - 1 ? 0 : AppSizes.xs,
              ),
              decoration: BoxDecoration(
                color:
                    isDone || isActive
                        ? AppColors.primary
                        : AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _QuestionGrid extends GetView<PracticeExamController> {
  const _QuestionGrid({required this.part});

  final ExerciseSetModel part;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Wrap(
        spacing: 8,
        runSpacing: 8,
        children:
            part.questions.map((question) {
              final answers = controller.currentAnswers;
              final flags = controller.currentFlags;
              final isAnswered = answers.containsKey(question.id);
              final isFlagged = flags[question.id] ?? false;

              return Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color:
                      isAnswered
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.surface,
                  border: Border.all(
                    color: isAnswered ? AppColors.success : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      '${controller.displayQuestionNumber(question)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            isAnswered
                                ? AppColors.success
                                : AppColors.textPrimary,
                      ),
                    ),
                    if (isFlagged)
                      const Positioned(
                        top: 2,
                        right: 2,
                        child: Icon(
                          Icons.flag,
                          size: 10,
                          color: AppColors.warning,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

class _PracticeExamTabBar extends GetView<PracticeExamController> {
  const _PracticeExamTabBar();

  @override
  Widget build(BuildContext context) {
    final contentLabel =
        controller.skill.value == 'Listening' ? 'Audio' : 'Passage';
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabButton(0, contentLabel)),
          Expanded(child: _buildTabButton(1, 'Questions')),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String title) {
    return Obx(() {
      final isSelected = controller.selectedTabIndex.value == index;
      return InkWell(
        onTap: () => controller.setTab(index),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            boxShadow:
                isSelected
                    ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                      ),
                    ]
                    : [],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color:
                    isSelected
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _PracticeContentTab extends GetView<PracticeExamController> {
  const _PracticeContentTab({required this.part});

  final ExerciseSetModel part;

  @override
  Widget build(BuildContext context) {
    final isListening = controller.skill.value == 'Listening';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.lg),
      child:
          isListening
              ? _AudioExamPanel(part: part)
              : AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      part.passageTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    Text(
                      part.passageContent,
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
}

class _AudioExamPanel extends GetView<PracticeExamController> {
  const _AudioExamPanel({required this.part});

  final ExerciseSetModel part;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            part.passageTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: AppSizes.md),
          Container(
            padding: const EdgeInsets.all(AppSizes.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.graphic_eq,
                  color: AppColors.primary,
                  size: 40,
                ),
                const SizedBox(height: AppSizes.md),
                const Text(
                  'Listening audio',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                const Text(
                  'Firestore stores only the bundled asset path and metadata.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.lg),
                if (part.audioAssetPath?.trim().isNotEmpty == true)
                  Obx(() {
                    final audioPath = part.audioAssetPath;
                    final isCurrent =
                        controller.currentAudioAssetPath.value == audioPath;
                    return AudioAssetControls(
                      fileName: part.audioFileName,
                      audioAssetPath: audioPath,
                      mimeType: part.audioMimeType,
                      sizeBytes: part.audioSizeBytes,
                      isPlaying: controller.isAudioPlaying.value,
                      isLoading: controller.isAudioLoading.value,
                      isCurrent: isCurrent,
                      position: controller.audioPosition.value,
                      duration: controller.audioDuration.value,
                      errorMessage:
                          isCurrent ? controller.audioErrorMessage.value : '',
                      onToggle: () => controller.toggleAudio(audioPath),
                      onSeekBackward: controller.seekAudioBackward5,
                      onSeekForward: controller.seekAudioForward5,
                      formatTime: controller.formatAudioTime,
                    );
                  })
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSizes.md),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Text(
                      part.hasLegacyAudioBase64
                          ? 'Audio asset is not available in this build. This content uses legacy audio storage and needs migration.'
                          : 'Audio asset is not available in this build. Please check assets/audio and pubspec.yaml.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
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

class _PracticeQuestionList extends GetView<PracticeExamController> {
  const _PracticeQuestionList({required this.part});

  final ExerciseSetModel part;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: part.questions.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSizes.lg),
      itemBuilder: (context, index) {
        final question = part.questions[index];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question ${controller.displayQuestionNumber(question)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          question.text,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.toggleFlag(question.id),
                    icon: Obx(() {
                      final isFlagged =
                          controller.currentFlags[question.id] ?? false;
                      return Icon(
                        isFlagged ? Icons.flag : Icons.flag_outlined,
                        color:
                            isFlagged ? AppColors.warning : AppColors.textMuted,
                      );
                    }),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.md),
              if (question.isShortAnswer)
                _ShortAnswerInput(
                  question: question,
                  initialAnswer: controller.currentAnswers[question.id] ?? '',
                  onChanged:
                      (value) => controller.enterTextAnswer(question.id, value),
                )
              else if (question.isUnsupportedLearnerType)
                _UnsupportedQuestionType(questionType: question.questionType)
              else
                ...question.options.map(
                  (option) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.sm),
                    child: _OptionButton(
                      questionId: question.id,
                      option: option,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ShortAnswerInput extends StatefulWidget {
  const _ShortAnswerInput({
    required this.question,
    required this.initialAnswer,
    required this.onChanged,
  });

  final ExerciseQuestionModel question;
  final String initialAnswer;
  final ValueChanged<String> onChanged;

  @override
  State<_ShortAnswerInput> createState() => _ShortAnswerInputState();
}

class _ShortAnswerInputState extends State<_ShortAnswerInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAnswer);
  }

  @override
  void didUpdateWidget(covariant _ShortAnswerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialAnswer != widget.initialAnswer &&
        _controller.text != widget.initialAnswer) {
      _controller.text = widget.initialAnswer;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final instruction = widget.question.wordLimitInstruction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (instruction.isNotEmpty) ...[
          Text(
            instruction,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
        ],
        TextField(
          controller: _controller,
          onChanged: widget.onChanged,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            hintText: 'Type your answer',
            prefixIcon: Icon(Icons.edit_outlined),
          ),
        ),
      ],
    );
  }
}

class _UnsupportedQuestionType extends StatelessWidget {
  const _UnsupportedQuestionType({required this.questionType});

  final String questionType;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.22)),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Text(
              'This question type is not supported in the learner app yet: $questionType.',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionButton extends GetView<PracticeExamController> {
  const _OptionButton({required this.questionId, required this.option});

  final int questionId;
  final String option;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSelected = controller.currentAnswers[questionId] == option;
      return InkWell(
        onTap: () => controller.selectAnswer(questionId, option),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: AppSizes.lg,
          ),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.surface,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          child: Text(
            option,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
              color: isSelected ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      );
    });
  }
}
