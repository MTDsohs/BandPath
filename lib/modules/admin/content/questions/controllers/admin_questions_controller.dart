import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/question_model.dart';
import 'package:bandpath/data/models/task_type_model.dart';
import 'package:bandpath/data/repositories/audio_asset_repository.dart';
import 'package:bandpath/data/repositories/question_bank_repository.dart';
import 'package:bandpath/data/repositories/task_type_repository.dart';
import 'package:bandpath/data/services/local/audio_service.dart';

class AdminQuestionsController extends GetxController {
  AdminQuestionsController(
    this._questionRepository,
    this._taskTypeRepository,
    this._audioService,
    this._audioAssetRepository,
  );

  final QuestionBankRepository _questionRepository;
  final TaskTypeRepository _taskTypeRepository;
  final AudioService _audioService;
  final AudioAssetRepository _audioAssetRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedSkill = ''.obs;
  final RxString selectedTaskTypeId = ''.obs;
  final RxString selectedQuestionType = ''.obs;
  final RxString selectedDifficulty = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxBool isLoadingAudioAssets = false.obs;
  final RxString audioAssetError = ''.obs;
  final RxnString selectedAudioAssetPath = RxnString();
  final RxList<QuestionModel> questions = <QuestionModel>[].obs;
  final RxList<TaskTypeModel> taskTypes = <TaskTypeModel>[].obs;
  final RxList<String> audioAssetPaths = <String>[].obs;

  Worker? _searchWorker;

  List<QuestionModel> get filteredQuestions {
    final query = searchQuery.value.trim().toLowerCase();
    return questions.where((question) {
      if (selectedSkill.value.isNotEmpty &&
          question.skill.toLowerCase() != selectedSkill.value.toLowerCase()) {
        return false;
      }
      if (selectedTaskTypeId.value.isNotEmpty &&
          question.taskTypeId != selectedTaskTypeId.value) {
        return false;
      }
      if (selectedQuestionType.value.isNotEmpty &&
          question.questionType != selectedQuestionType.value) {
        return false;
      }
      if (selectedDifficulty.value.isNotEmpty &&
          question.difficulty != selectedDifficulty.value) {
        return false;
      }
      if (selectedStatus.value.isNotEmpty &&
          question.status != selectedStatus.value) {
        return false;
      }
      if (query.isEmpty) return true;
      return question.text.toLowerCase().contains(query) ||
          question.correctAnswer.toLowerCase().contains(query) ||
          question.cluePhrase.toLowerCase().contains(query) ||
          question.clue.toLowerCase().contains(query) ||
          question.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  }

  List<String> get skillOptions => const ['', 'Reading', 'Listening'];
  List<String> get questionTypeOptions => const ['', ...QuestionTypes.values];
  List<String> get difficultyOptions => const [
    '',
    ...QuestionDifficulties.values,
  ];
  List<String> get statusOptions => const ['', ...ContentStatus.values];

  @override
  void onInit() {
    super.onInit();
    _searchWorker = debounce<String>(
      searchQuery,
      (_) => questions.refresh(),
      time: const Duration(milliseconds: 250),
    );
    loadQuestions();
    loadAudioAssets();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) => searchQuery.value = value;
  void updateSkillFilter(String? value) => selectedSkill.value = value ?? '';
  void updateTaskTypeFilter(String? value) =>
      selectedTaskTypeId.value = value ?? '';
  void updateQuestionTypeFilter(String? value) =>
      selectedQuestionType.value = value ?? '';
  void updateDifficultyFilter(String? value) =>
      selectedDifficulty.value = value ?? '';
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';

  Future<void> loadQuestions() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedTaskTypes = await _taskTypeRepository.getTaskTypes();
      final loadedQuestions = await _questionRepository.getQuestions();
      taskTypes.assignAll(
        loadedTaskTypes.where((item) {
          final skill = item.skill.toLowerCase();
          return skill.contains('reading') || skill.contains('listening');
        }),
      );
      questions.assignAll(loadedQuestions);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createQuestion(QuestionModel model) async {
    await _questionRepository.createQuestion(_normalizedModel(model));
  }

  Future<void> updateQuestion(QuestionModel model) async {
    await _questionRepository.updateQuestion(model.id, _normalizedModel(model));
  }

  Future<void> publishQuestion(String id) async {
    await _runAction(
      () => _questionRepository.publishQuestion(id),
      'Question published.',
    );
  }

  Future<void> archiveQuestion(String id) async {
    await _runAction(
      () => _questionRepository.archiveQuestion(id),
      'Question archived.',
    );
  }

  Future<void> deleteDraftQuestion(String id) async {
    await _runAction(
      () => _questionRepository.deleteDraftQuestion(id),
      'Draft deleted.',
    );
  }

  String taskTypeTitle(String id) {
    for (final item in taskTypes) {
      if (item.id == id) return item.title;
    }
    return id;
  }

  List<TaskTypeModel> taskTypesForSkill(String skill) {
    return taskTypes
        .where((item) => item.skill.toLowerCase() == skill.toLowerCase())
        .toList();
  }

  void showActionMessage(String message) {
    errorMessage.value = '';
    actionMessage.value = message;
  }

  Future<void> loadAudioAssets() async {
    try {
      isLoadingAudioAssets.value = true;
      audioAssetError.value = '';
      final paths = await _audioAssetRepository.getAudioAssetPaths();
      audioAssetPaths.assignAll(paths);
    } catch (_) {
      audioAssetError.value =
          'Cannot load audio assets. Please check assets/audio and pubspec.yaml.';
    } finally {
      isLoadingAudioAssets.value = false;
    }
  }

  void selectAudioAsset(String path) {
    selectedAudioAssetPath.value = path;
    audioAssetError.value = '';
  }

  String audioFileNameOf(String assetPath) {
    return _audioAssetRepository.fileNameOf(assetPath);
  }

  String audioMimeTypeOf(String assetPath) {
    return _audioAssetRepository.mimeTypeOf(assetPath);
  }

  Future<void> playAudio(String? assetPath) async {
    await previewSelectedAudio(fallbackPath: assetPath);
  }

  Future<void> pauseAudio() async {
    await _audioService.pause();
  }

  Future<void> previewSelectedAudio({String? fallbackPath}) async {
    final fallback = fallbackPath?.trim() ?? '';
    final path =
        fallback.isNotEmpty ? fallback : selectedAudioAssetPath.value ?? '';
    if (path.isEmpty) {
      audioAssetError.value = 'Please select an audio asset.';
      return;
    }
    try {
      validateAudioAssetPath(path);
      await _audioService.playAsset(path);
      audioAssetError.value = '';
    } catch (_) {
      audioAssetError.value = AudioService.unavailableMessage;
    }
  }

  void validateAudioAssetPath(String? assetPath) {
    final path = assetPath?.trim().replaceAll('\\', '/');
    if (!_audioAssetRepository.isValidAudioAssetPath(path)) {
      throw StateError('Audio asset path must start with assets/audio/.');
    }
    if (!audioAssetPaths.contains(path)) {
      throw StateError(AudioService.unavailableMessage);
    }
  }

  QuestionModel _normalizedModel(QuestionModel model) {
    final isListening = model.skill.trim().toLowerCase() == 'listening';
    if (isListening && _emptyToNull(model.audioAssetPath) != null) {
      validateAudioAssetPath(model.audioAssetPath);
    }
    return QuestionModel(
      id: model.id,
      skill: model.skill,
      taskTypeId: model.taskTypeId,
      questionType: model.questionType,
      difficulty: model.difficulty,
      status: model.status,
      validationStatus: model.validationStatus,
      text: model.text.trim(),
      correctAnswer: model.correctAnswer.trim(),
      hint: model.hint.trim(),
      cluePhrase: model.cluePhrase.trim(),
      clue: model.clue.trim(),
      explanation: model.explanation.trim(),
      options:
          model.options
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList(),
      tags:
          model.tags
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toSet()
              .toList(),
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
      audioAssetPath: isListening ? _emptyToNull(model.audioAssetPath) : null,
      audioMimeType: isListening ? _emptyToNull(model.audioMimeType) : null,
      audioFileName: isListening ? _emptyToNull(model.audioFileName) : null,
      audioSizeBytes: isListening ? model.audioSizeBytes ?? 0 : null,
      audioDurationMs: isListening ? model.audioDurationMs : 0,
      audioSource:
          isListening && _emptyToNull(model.audioAssetPath) != null
              ? 'asset'
              : '',
      hasLegacyAudioLocalPath: model.hasLegacyAudioLocalPath,
      hasLegacyAudioBase64: model.hasLegacyAudioBase64,
    );
  }

  String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String message,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      actionMessage.value = '';
      await action();
      actionMessage.value = message;
      await loadQuestions();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
