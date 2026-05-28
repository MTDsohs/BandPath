import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/chips/skill_chip.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/question_model.dart';
import 'package:bandpath/modules/admin/content/questions/controllers/admin_questions_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_asset_audio_picker.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminQuestionsView extends GetView<AdminQuestionsController> {
  const AdminQuestionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.questions.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading question bank...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.questions.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load questions',
            message: controller.errorMessage.value,
            onRetry: controller.loadQuestions,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Question Bank',
            subtitle:
                'Create reusable Reading and Listening questions backed by Firestore.',
            actions: [
              AppButton(
                text: 'New question',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showQuestionDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminQuestions),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Question action failed',
              message: controller.errorMessage.value,
            ),
          ],
          if (controller.actionMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            InfoCallout(
              title: 'Saved',
              message: controller.actionMessage.value,
              icon: Icons.check_circle_outline,
            ),
          ],
          const SizedBox(height: AppSizes.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.filteredQuestions.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No questions found',
                        message: 'Create a question or adjust filters.',
                        icon: Icons.quiz_outlined,
                      ),
                    )
                    : _QuestionsTable(
                      questions: controller.filteredQuestions,
                      taskTypeTitle: controller.taskTypeTitle,
                      onEdit:
                          (item) => _showQuestionDialog(context, item: item),
                      onPublish: (item) => _confirmPublish(context, item),
                      onArchive: (item) => _confirmArchive(context, item),
                      onDeleteDraft:
                          (item) => _confirmDeleteDraft(context, item),
                    ),
          ),
        ],
      );
    });
  }

  Future<void> _showQuestionDialog(
    BuildContext context, {
    QuestionModel? item,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder:
          (_) => _QuestionEditorDialog(
            item: item,
            controller: controller,
            onSave:
                (model) =>
                    item == null
                        ? controller.createQuestion(model)
                        : controller.updateQuestion(model),
          ),
    );

    if (saved != true || !context.mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;

    controller.showActionMessage(
      item == null ? 'Question created.' : 'Question updated.',
    );
    await controller.loadQuestions();
  }

  Future<void> _confirmPublish(BuildContext context, QuestionModel item) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Publish question?',
      message: 'Publish this reusable question to learner-facing content.',
      confirmText: 'Publish',
    );
    if (confirmed) await controller.publishQuestion(item.id);
  }

  Future<void> _confirmArchive(BuildContext context, QuestionModel item) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Archive question?',
      message: 'Archive this question. Existing references should be reviewed.',
      confirmText: 'Archive',
      isDanger: true,
    );
    if (confirmed) await controller.archiveQuestion(item.id);
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    QuestionModel item,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete draft question?',
      message: 'Hard delete this draft question. This cannot be undone.',
      confirmText: 'Delete draft',
      isDanger: true,
    );
    if (confirmed) await controller.deleteDraftQuestion(item.id);
  }
}

class _QuestionEditorDialog extends StatefulWidget {
  const _QuestionEditorDialog({
    required this.controller,
    required this.onSave,
    this.item,
  });

  final AdminQuestionsController controller;
  final QuestionModel? item;
  final Future<void> Function(QuestionModel model) onSave;

  @override
  State<_QuestionEditorDialog> createState() => _QuestionEditorDialogState();
}

class _QuestionEditorDialogState extends State<_QuestionEditorDialog> {
  late final TextEditingController textController;
  late final TextEditingController correctAnswerController;
  late final TextEditingController acceptableAnswersController;
  late final TextEditingController wordLimitController;
  late final TextEditingController hintController;
  late final TextEditingController cluePhraseController;
  late final TextEditingController clueController;
  late final TextEditingController explanationController;
  late final TextEditingController tagsController;
  late final TextEditingController audioAssetPathController;
  late final TextEditingController audioMimeTypeController;
  late final TextEditingController audioFileNameController;
  late final TextEditingController audioSizeController;
  late final TextEditingController audioDurationController;
  late final List<TextEditingController> optionControllers;

  late String skill;
  late String taskTypeId;
  late String questionType;
  late String difficulty;

  bool isSaving = false;
  String saveError = '';

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    textController = TextEditingController(text: item?.text ?? '');
    correctAnswerController = TextEditingController(
      text: item?.correctAnswer ?? '',
    );
    acceptableAnswersController = TextEditingController(
      text: item?.acceptableAnswers.join(', ') ?? '',
    );
    wordLimitController = TextEditingController(
      text: item?.wordLimit?.toString() ?? '',
    );
    hintController = TextEditingController(text: item?.hint ?? '');
    cluePhraseController = TextEditingController(text: item?.cluePhrase ?? '');
    clueController = TextEditingController(text: item?.clue ?? '');
    explanationController = TextEditingController(
      text: item?.explanation ?? '',
    );
    tagsController = TextEditingController(text: item?.tags.join(', ') ?? '');
    audioAssetPathController = TextEditingController(
      text: item?.audioAssetPath ?? '',
    );
    audioMimeTypeController = TextEditingController(
      text: item?.audioMimeType ?? '',
    );
    audioFileNameController = TextEditingController(
      text: item?.audioFileName ?? '',
    );
    audioSizeController = TextEditingController(
      text: item?.audioSizeBytes?.toString() ?? '',
    );
    audioDurationController = TextEditingController(
      text: (item?.audioDurationMs ?? 0).toString(),
    );
    optionControllers = [
      for (final option in item?.options ?? const <String>[])
        TextEditingController(text: option),
    ];
    if (optionControllers.isEmpty) {
      optionControllers.add(TextEditingController());
    }

    skill = item?.skill ?? 'Reading';
    taskTypeId = item?.taskTypeId ?? _firstTaskTypeIdFor(skill);
    questionType = item?.questionType ?? QuestionTypes.multipleChoice;
    difficulty = item?.difficulty ?? QuestionDifficulties.medium;
  }

  @override
  void dispose() {
    textController.dispose();
    correctAnswerController.dispose();
    acceptableAnswersController.dispose();
    wordLimitController.dispose();
    hintController.dispose();
    cluePhraseController.dispose();
    clueController.dispose();
    explanationController.dispose();
    tagsController.dispose();
    audioAssetPathController.dispose();
    audioMimeTypeController.dispose();
    audioFileNameController.dispose();
    audioSizeController.dispose();
    audioDurationController.dispose();
    for (final controller in optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final taskTypeOptions = widget.controller.taskTypesForSkill(skill);
    if (taskTypeOptions.isNotEmpty &&
        !taskTypeOptions.any((taskType) => taskType.id == taskTypeId)) {
      taskTypeId = taskTypeOptions.first.id;
    }
    final optionValues =
        optionControllers
            .map((controller) => controller.text.trim())
            .where((value) => value.isNotEmpty)
            .toList();
    final isListening = _isListeningSkill(skill);
    final isShortAnswer = questionType == QuestionTypes.shortAnswer;
    final isUnsupportedLearnerType = _isUnsupportedLearnerType(questionType);

    return AlertDialog(
      title: Text(item == null ? 'Create question' : 'Edit question'),
      content: SizedBox(
        width: 960,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Skill',
                            value: skill,
                            items: const ['Reading', 'Listening'],
                            itemLabel: (value) => value,
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                skill = value;
                                taskTypeId = _firstTaskTypeIdFor(skill);
                                if (!_isListeningSkill(skill)) {
                                  _clearAudioFields();
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: AppSizes.lg),
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Task type',
                            value: taskTypeId,
                            items: [
                              '',
                              ...taskTypeOptions.map((item) => item.id),
                            ],
                            itemLabel:
                                (value) =>
                                    value.isEmpty
                                        ? 'Select task type'
                                        : widget.controller.taskTypeTitle(
                                          value,
                                        ),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => taskTypeId = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),
                    Row(
                      children: [
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Question type',
                            value: questionType,
                            items: QuestionTypes.values,
                            itemLabel: (value) => value,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => questionType = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: AppSizes.lg),
                        Expanded(
                          child: AppDropdown<String>(
                            label: 'Difficulty',
                            value: difficulty,
                            items: QuestionDifficulties.values,
                            itemLabel: (value) => value,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => difficulty = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    if (isUnsupportedLearnerType) ...[
                      const SizedBox(height: AppSizes.md),
                      const WarningCallout(
                        title: 'Learner app support pending',
                        message:
                            'This question type can be saved, but the learner app does not fully support answering it yet. Avoid using it in demo practice sets.',
                      ),
                    ] else if (isShortAnswer) ...[
                      const SizedBox(height: AppSizes.md),
                      const InfoCallout(
                        title: 'Short answer',
                        message:
                            'Short answer questions do not need options. Learners will type a short text answer and it will be checked against the correct or acceptable answers.',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Question text',
                      controller: textController,
                      maxLines: 5,
                    ),
                    if (!isShortAnswer) ...[
                      const SizedBox(height: AppSizes.md),
                      _OptionsEditor(
                        controllers: optionControllers,
                        onChanged: () => setState(() {}),
                        onAdd: () {
                          setState(
                            () =>
                                optionControllers.add(TextEditingController()),
                          );
                        },
                        onRemove: (index) {
                          if (optionControllers.length == 1) {
                            optionControllers.first.clear();
                            setState(() {});
                            return;
                          }
                          setState(
                            () => optionControllers.removeAt(index).dispose(),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: AppSizes.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Correct answer',
                            controller: correctAnswerController,
                          ),
                        ),
                        if (!isShortAnswer && optionValues.isNotEmpty) ...[
                          const SizedBox(width: AppSizes.lg),
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Pick from options',
                              value:
                                  optionValues.contains(
                                        correctAnswerController.text,
                                      )
                                      ? correctAnswerController.text
                                      : null,
                              items: optionValues,
                              itemLabel: (value) => value,
                              onChanged: (value) {
                                if (value == null) return;
                                correctAnswerController.text = value;
                                setState(() {});
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (isShortAnswer) ...[
                      const SizedBox(height: AppSizes.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: AppTextField(
                              label: 'Acceptable answers',
                              hint: 'Optional, comma or line separated',
                              controller: acceptableAnswersController,
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(width: AppSizes.lg),
                          Expanded(
                            child: AppTextField(
                              label: 'Word limit',
                              hint: 'Optional',
                              controller: wordLimitController,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Hint',
                            controller: hintController,
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(width: AppSizes.lg),
                        Expanded(
                          child: AppTextField(
                            label: 'Question phrase',
                            controller: cluePhraseController,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      label: 'Passage evidence',
                      controller: clueController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      label: 'Explanation',
                      controller: explanationController,
                      maxLines: 4,
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      label: 'Tags (comma separated)',
                      controller: tagsController,
                    ),
                  ],
                ),
              ),
              if (isListening) ...[
                const SizedBox(height: AppSizes.md),
                Obx(
                  () => _AudioMediaSection(
                    audioAssetPathController: audioAssetPathController,
                    availableAudioAssets: widget.controller.audioAssetPaths,
                    isLoadingAudioAssets:
                        widget.controller.isLoadingAudioAssets.value,
                    audioAssetError: widget.controller.audioAssetError.value,
                    audioMimeTypeController: audioMimeTypeController,
                    audioFileNameController: audioFileNameController,
                    audioSizeController: audioSizeController,
                    audioDurationController: audioDurationController,
                    hasLegacyAudio: item?.hasLegacyAudioBase64 ?? false,
                    onClearAudio: () {
                      setState(() {
                        _clearAudioFields();
                      });
                    },
                    onAssetSelected: (assetPath) {
                      setState(() {
                        widget.controller.selectAudioAsset(assetPath);
                        _applySelectedAudioAsset(assetPath);
                      });
                    },
                    onPlayAudio:
                        () => widget.controller.playAudio(
                          audioAssetPathController.text,
                        ),
                    onPauseAudio: widget.controller.pauseAudio,
                    onChanged: () => setState(() {}),
                  ),
                ),
              ],
              if (saveError.isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                WarningCallout(
                  title: 'Could not save question',
                  message: saveError,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        AppButton(
          text: isSaving ? 'Saving...' : 'Save',
          isFullWidth: false,
          isLoading: isSaving,
          onPressed: isSaving ? null : _save,
        ),
      ],
    );
  }

  Future<void> _save() async {
    setState(() {
      isSaving = true;
      saveError = '';
    });
    try {
      await widget.onSave(_buildModel());
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        saveError = error.toString();
        isSaving = false;
      });
    }
  }

  QuestionModel _buildModel() {
    final item = widget.item;
    final isListening = _isListeningSkill(skill);
    final audioAssetPath =
        isListening ? _emptyToNull(audioAssetPathController.text) : null;
    final audioFileName =
        isListening
            ? _emptyToNull(audioFileNameController.text) ??
                (audioAssetPath == null
                    ? null
                    : widget.controller.audioFileNameOf(audioAssetPath))
            : null;
    final audioMimeType =
        isListening
            ? _emptyToNull(audioMimeTypeController.text) ??
                (audioAssetPath == null
                    ? null
                    : widget.controller.audioMimeTypeOf(audioAssetPath))
            : null;
    return QuestionModel(
      id: item?.id ?? '',
      skill: skill,
      taskTypeId: taskTypeId,
      questionType: questionType,
      difficulty: difficulty,
      text: textController.text,
      options:
          questionType == QuestionTypes.shortAnswer
              ? const []
              : optionControllers.map((controller) => controller.text).toList(),
      correctAnswer: correctAnswerController.text,
      acceptableAnswers:
          questionType == QuestionTypes.shortAnswer
              ? _splitList(acceptableAnswersController.text)
              : const [],
      wordLimit:
          questionType == QuestionTypes.shortAnswer
              ? _nullablePositiveInt(wordLimitController.text)
              : null,
      hint: hintController.text,
      cluePhrase: cluePhraseController.text,
      clue: clueController.text,
      explanation: explanationController.text,
      tags:
          tagsController.text
              .split(',')
              .map((tag) => tag.trim())
              .where((tag) => tag.isNotEmpty)
              .toList(),
      status: item?.status ?? ContentStatus.draft,
      validationStatus: item?.validationStatus,
      createdAt: item?.createdAt,
      audioAssetPath: audioAssetPath,
      audioMimeType: audioMimeType,
      audioFileName: audioFileName,
      audioSizeBytes:
          isListening ? int.tryParse(audioSizeController.text) ?? 0 : null,
      audioDurationMs:
          isListening ? int.tryParse(audioDurationController.text) ?? 0 : 0,
      audioSource: isListening && audioAssetPath != null ? 'asset' : '',
      hasLegacyAudioLocalPath: item?.hasLegacyAudioLocalPath ?? false,
      hasLegacyAudioBase64: item?.hasLegacyAudioBase64 ?? false,
    );
  }

  bool _isListeningSkill(String skill) {
    return skill.trim().toLowerCase() == 'listening';
  }

  bool _isUnsupportedLearnerType(String type) {
    return type == QuestionTypes.multipleSelect ||
        type == QuestionTypes.matching;
  }

  void _clearAudioFields() {
    audioAssetPathController.clear();
    audioMimeTypeController.clear();
    audioFileNameController.clear();
    audioSizeController.clear();
    audioDurationController.clear();
  }

  void _applySelectedAudioAsset(String assetPath) {
    audioAssetPathController.text = assetPath;
    audioFileNameController.text = widget.controller.audioFileNameOf(assetPath);
    audioMimeTypeController.text = widget.controller.audioMimeTypeOf(assetPath);
  }

  String _firstTaskTypeIdFor(String skill) {
    final taskTypes = widget.controller.taskTypesForSkill(skill);
    if (taskTypes.isEmpty) return '';
    return taskTypes.first.id;
  }

  String? _emptyToNull(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return trimmed;
  }

  List<String> _splitList(String value) {
    return value
        .split(RegExp(r'[\n,]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  int? _nullablePositiveInt(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminQuestionsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.lg,
        runSpacing: AppSizes.md,
        children: [
          SizedBox(
            width: 320,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search question text',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              value: controller.selectedSkill.value,
              items: controller.skillOptions,
              itemLabel: (value) => value.isEmpty ? 'All skills' : value,
              onChanged: controller.updateSkillFilter,
            ),
          ),
          SizedBox(
            width: 240,
            child: AppDropdown<String>(
              value: controller.selectedTaskTypeId.value,
              items: ['', ...controller.taskTypes.map((item) => item.id)],
              itemLabel:
                  (value) =>
                      value.isEmpty
                          ? 'All task types'
                          : controller.taskTypeTitle(value),
              onChanged: controller.updateTaskTypeFilter,
            ),
          ),
          SizedBox(
            width: 210,
            child: AppDropdown<String>(
              value: controller.selectedQuestionType.value,
              items: controller.questionTypeOptions,
              itemLabel: (value) => value.isEmpty ? 'All types' : value,
              onChanged: controller.updateQuestionTypeFilter,
            ),
          ),
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              value: controller.selectedDifficulty.value,
              items: controller.difficultyOptions,
              itemLabel: (value) => value.isEmpty ? 'All levels' : value,
              onChanged: controller.updateDifficultyFilter,
            ),
          ),
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              value: controller.selectedStatus.value,
              items: controller.statusOptions,
              itemLabel: (value) => value.isEmpty ? 'All statuses' : value,
              onChanged: controller.updateStatusFilter,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionsEditor extends StatelessWidget {
  const _OptionsEditor({
    required this.controllers,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  final List<TextEditingController> controllers;
  final VoidCallback onChanged;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Options',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            AppButton(
              text: 'Add option',
              icon: Icons.add,
              type: AppButtonType.outline,
              isFullWidth: false,
              height: 36,
              onPressed: onAdd,
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        ...controllers.asMap().entries.map((entry) {
          final index = entry.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  height: 52,
                  child: Center(
                    child: AppChip(
                      text: String.fromCharCode(65 + index),
                      type: AppChipType.neutral,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: AppTextField(
                    controller: entry.value,
                    hint: 'Option ${index + 1}',
                    onChanged: (_) => onChanged(),
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                AppButton(
                  text: 'Remove',
                  type: AppButtonType.ghost,
                  isFullWidth: false,
                  height: 48,
                  onPressed: () => onRemove(index),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _AudioMediaSection extends StatelessWidget {
  const _AudioMediaSection({
    required this.audioAssetPathController,
    required this.availableAudioAssets,
    required this.isLoadingAudioAssets,
    required this.audioAssetError,
    required this.audioMimeTypeController,
    required this.audioFileNameController,
    required this.audioSizeController,
    required this.audioDurationController,
    required this.hasLegacyAudio,
    required this.onClearAudio,
    required this.onAssetSelected,
    required this.onPlayAudio,
    required this.onPauseAudio,
    required this.onChanged,
  });

  final TextEditingController audioAssetPathController;
  final List<String> availableAudioAssets;
  final bool isLoadingAudioAssets;
  final String audioAssetError;
  final TextEditingController audioMimeTypeController;
  final TextEditingController audioFileNameController;
  final TextEditingController audioSizeController;
  final TextEditingController audioDurationController;
  final bool hasLegacyAudio;
  final VoidCallback onClearAudio;
  final ValueChanged<String> onAssetSelected;
  final VoidCallback onPlayAudio;
  final VoidCallback onPauseAudio;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AdminAssetAudioPicker(
        assetPathController: audioAssetPathController,
        availableAudioAssets: availableAudioAssets,
        isLoadingAudioAssets: isLoadingAudioAssets,
        audioAssetError: audioAssetError,
        mimeTypeController: audioMimeTypeController,
        fileNameController: audioFileNameController,
        sizeController: audioSizeController,
        durationController: audioDurationController,
        hasLegacyAudio: hasLegacyAudio,
        onAssetSelected: onAssetSelected,
        onChanged: onChanged,
        onClear: onClearAudio,
        onPlay: onPlayAudio,
        onPause: onPauseAudio,
      ),
    );
  }
}

class _QuestionsTable extends StatelessWidget {
  const _QuestionsTable({
    required this.questions,
    required this.taskTypeTitle,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<QuestionModel> questions;
  final String Function(String id) taskTypeTitle;
  final ValueChanged<QuestionModel> onEdit;
  final ValueChanged<QuestionModel> onPublish;
  final ValueChanged<QuestionModel> onArchive;
  final ValueChanged<QuestionModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 280,
      columns: const [
        AdminSimpleTableColumn(title: 'Question', flex: 4),
        AdminSimpleTableColumn(title: 'Skill'),
        AdminSimpleTableColumn(title: 'Task type', flex: 2),
        AdminSimpleTableColumn(title: 'Type'),
        AdminSimpleTableColumn(title: 'Difficulty'),
        AdminSimpleTableColumn(title: 'Status'),
        AdminSimpleTableColumn(title: 'Answer', flex: 2),
      ],
      rows:
          questions.map((item) {
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(
                  item.text.isEmpty ? '(No question text)' : item.text,
                  maxLines: 2,
                ),
                SkillChip(skill: item.skill),
                AdminTableText(taskTypeTitle(item.taskTypeId)),
                AppChip(text: item.questionType, type: AppChipType.info),
                AppChip(text: item.difficulty, type: AppChipType.neutral),
                _StatusChip(status: item.status),
                AdminTableText(item.correctAnswer),
              ],
              actions: Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: [
                  AppButton(
                    text: 'Edit',
                    type: AppButtonType.ghost,
                    isFullWidth: false,
                    height: 36,
                    onPressed: () => onEdit(item),
                  ),
                  AppButton(
                    text: 'Publish',
                    type: AppButtonType.outline,
                    isFullWidth: false,
                    height: 36,
                    onPressed:
                        item.status == ContentStatus.published
                            ? null
                            : () => onPublish(item),
                  ),
                  AppButton(
                    text: 'Archive',
                    type: AppButtonType.danger,
                    isFullWidth: false,
                    height: 36,
                    onPressed:
                        item.status == ContentStatus.archived
                            ? null
                            : () => onArchive(item),
                  ),
                  if (item.status == ContentStatus.draft)
                    AppButton(
                      text: 'Delete',
                      type: AppButtonType.ghost,
                      isFullWidth: false,
                      height: 36,
                      onPressed: () => onDeleteDraft(item),
                    ),
                ],
              ),
            );
          }).toList(),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final type = switch (status) {
      ContentStatus.published => AppChipType.success,
      ContentStatus.archived => AppChipType.danger,
      ContentStatus.inReview || ContentStatus.ready => AppChipType.warning,
      _ => AppChipType.neutral,
    };
    return AppChip(text: status, type: type);
  }
}
