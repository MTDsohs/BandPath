import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/modals/confirmation_dialog.dart';
import '../../../data/models/exercise_model.dart';
import '../../../data/models/practice_set_model.dart';
import '../../../data/repositories/practice_repository.dart';
import '../../../data/services/local/audio_service.dart';

class PracticeExamController extends GetxController {
  PracticeExamController(this._practiceRepository, this._audioService);

  final PracticeRepository _practiceRepository;
  final AudioService _audioService;

  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final skill = 'Reading'.obs;
  final mode = 'Exam'.obs;
  final parts = <ExerciseSetModel>[].obs;
  final currentPartIndex = 0.obs;
  final selectedTabIndex = 0.obs;
  final answersByPart = <String, Map<int, String>>{}.obs;
  final flagsByPart = <String, Map<int, bool>>{}.obs;
  final remainingSeconds = 0.obs;
  final isAudioPlaying = false.obs;
  final isAudioLoading = false.obs;
  final currentAudioAssetPath = ''.obs;
  final audioPosition = Duration.zero.obs;
  final audioDuration = Duration.zero.obs;
  final audioErrorMessage = ''.obs;

  Timer? _timer;
  StreamSubscription<Duration>? _audioPositionSubscription;
  StreamSubscription<Duration>? _audioDurationSubscription;
  StreamSubscription<PlayerState>? _audioStateSubscription;

  ExerciseSetModel? get currentPart =>
      parts.isEmpty ? null : parts[currentPartIndex.value];

  int questionNumberOffsetForCurrentPart() {
    final index = currentPartIndex.value;
    var offset = 0;

    for (var i = 0; i < index && i < parts.length; i++) {
      offset += parts[i].questions.length;
    }

    return offset;
  }

  int displayQuestionNumber(ExerciseQuestionModel question) {
    return questionNumberOffsetForCurrentPart() + question.id;
  }

  bool get isLastPart => currentPartIndex.value == parts.length - 1;
  String get partLabel => '${currentPartIndex.value + 1}/${parts.length}';
  String get title => '${skill.value} Full Test';

  Map<int, String> get currentAnswers {
    final part = currentPart;
    if (part == null) return const {};
    return answersByPart[part.id] ?? const {};
  }

  Map<int, bool> get currentFlags {
    final part = currentPart;
    if (part == null) return const {};
    return flagsByPart[part.id] ?? const {};
  }

  String get timerString {
    final minutes = remainingSeconds.value ~/ 60;
    final seconds = remainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onInit() {
    super.onInit();
    _bindAudioStreams();
    loadExam();
  }

  void _bindAudioStreams() {
    _audioPositionSubscription = _audioService.positionStream.listen((
      position,
    ) {
      audioPosition.value = position;
    });
    _audioDurationSubscription = _audioService.durationStream.listen((
      duration,
    ) {
      audioDuration.value = duration;
    });
    _audioStateSubscription = _audioService.playerStateStream.listen((state) {
      isAudioPlaying.value = state == PlayerState.playing;
      if (state == PlayerState.stopped) {
        audioPosition.value = Duration.zero;
      }
    });
  }

  Future<void> loadExam() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final args = Get.arguments;
      if (args is Map) {
        skill.value = args['skill'] as String? ?? 'Reading';
        mode.value = args['mode'] as String? ?? 'Exam';
      }

      final loadedParts = await _practiceRepository.getFullTestParts(
        skill.value,
      );
      parts.assignAll(loadedParts);

      if (!_validateLoadedFullTestParts()) {
        _timer?.cancel();
        remainingSeconds.value = 0;
        answersByPart.clear();
        flagsByPart.clear();
        return;
      }

      currentPartIndex.value = 0;
      selectedTabIndex.value = 0;
      answersByPart.clear();
      flagsByPart.clear();

      for (final part in parts) {
        answersByPart[part.id] = <int, String>{};
        flagsByPart[part.id] = {
          for (final question in part.questions) question.id: false,
        };
      }

      remainingSeconds.value = skill.value == 'Reading' ? 60 * 60 : 32 * 60;
      _startTimer();
    } catch (error) {
      _timer?.cancel();
      remainingSeconds.value = 0;
      parts.clear();
      answersByPart.clear();
      flagsByPart.clear();

      errorMessage.value =
          'Failed to load the full test. Please check practice sets, passages, and question links in Admin.';

      Helpers.showError(errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateLoadedFullTestParts() {
    final normalizedSkill = skill.value.trim().toLowerCase();

    if (parts.isEmpty) {
      errorMessage.value =
          'No published full test is available for ${skill.value}. '
          'Please create and publish full-test practice sets in Admin.';

      Helpers.showError(errorMessage.value);
      return false;
    }

    if (normalizedSkill != 'reading') {
      return true;
    }

    if (parts.length != 3) {
      errorMessage.value =
          'Reading full test requires exactly 3 published parts: '
          'Passage 1, Passage 2, and Passage 3. '
          'Found ${parts.length}. Please check Admin Practice Sets.';

      Helpers.showError(errorMessage.value);
      return false;
    }

    const requiredParts = {'passage_1', 'passage_2', 'passage_3'};

    final loadedParts = parts.map((part) => part.part.trim()).toSet();
    final missingParts = requiredParts.difference(loadedParts);

    if (missingParts.isNotEmpty) {
      errorMessage.value =
          'Reading full test is missing required parts: '
          '${missingParts.join(', ')}. '
          'Please check the Exam part field in Admin.';

      Helpers.showError(errorMessage.value);
      return false;
    }

    final duplicatedParts = _duplicatedPartValues();
    if (duplicatedParts.isNotEmpty) {
      errorMessage.value =
          'Reading full test has duplicated parts: '
          '${duplicatedParts.join(', ')}. '
          'Each part should appear only once.';

      Helpers.showError(errorMessage.value);
      return false;
    }

    for (final part in parts) {
      if (part.part.trim().isEmpty) {
        errorMessage.value =
            'Reading full test part is missing Exam part value: ${part.title}.';

        Helpers.showError(errorMessage.value);
        return false;
      }

      if (part.passageId == null || part.passageId!.trim().isEmpty) {
        errorMessage.value =
            'Reading full test part is missing a reading passage: ${part.title}. '
            'Please create one passage for this practice set in Admin.';

        Helpers.showError(errorMessage.value);
        return false;
      }

      if (part.passageContent.trim().isEmpty) {
        errorMessage.value =
            'Reading full test passage content is empty: ${part.title}. '
            'Please update the passage text in Admin.';

        Helpers.showError(errorMessage.value);
        return false;
      }

      if (part.questions.isEmpty) {
        errorMessage.value =
            'Reading full test part has no linked questions: ${part.title}. '
            'Please link at least one question to this practice set in Admin.';

        Helpers.showError(errorMessage.value);
        return false;
      }
    }

    return true;
  }

  List<String> _duplicatedPartValues() {
    final seen = <String>{};
    final duplicated = <String>{};

    for (final part in parts) {
      final value = part.part.trim();
      if (value.isEmpty) continue;

      if (!seen.add(value)) {
        duplicated.add(value);
      }
    }

    return duplicated.toList()..sort();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      }
    });
  }

  void setTab(int index) => selectedTabIndex.value = index;

  void selectAnswer(int questionId, String answer) {
    _setAnswer(questionId, answer);
  }

  void enterTextAnswer(int questionId, String answer) {
    _setAnswer(questionId, answer, removeWhenBlank: true);
  }

  void _setAnswer(
    int questionId,
    String answer, {
    bool removeWhenBlank = false,
  }) {
    final part = currentPart;
    if (part == null) return;

    final nextAnswers = Map<int, String>.from(answersByPart[part.id] ?? {});
    if (removeWhenBlank && answer.trim().isEmpty) {
      nextAnswers.remove(questionId);
    } else {
      nextAnswers[questionId] = answer;
    }
    answersByPart[part.id] = nextAnswers;
    answersByPart.refresh();
  }

  void toggleFlag(int questionId) {
    final part = currentPart;
    if (part == null) return;

    final nextFlags = Map<int, bool>.from(flagsByPart[part.id] ?? {});
    nextFlags[questionId] = !(nextFlags[questionId] ?? false);
    flagsByPart[part.id] = nextFlags;
    flagsByPart.refresh();
  }

  Future<void> toggleAudio(String? assetPath) async {
    final path = assetPath?.trim() ?? '';
    if (path.isEmpty) {
      audioErrorMessage.value = AudioService.unavailableMessage;
      Helpers.showError(AudioService.unavailableMessage);
      return;
    }
    try {
      audioErrorMessage.value = '';
      final isSameAudio = currentAudioAssetPath.value == path;
      if (isSameAudio && isAudioPlaying.value) {
        await _audioService.pause();
        return;
      }
      if (isSameAudio && !isAudioPlaying.value) {
        if (audioDuration.value > Duration.zero &&
            audioPosition.value >= audioDuration.value) {
          isAudioLoading.value = true;
          await _audioService.playAsset(path);
        } else {
          await _audioService.resume();
        }
        return;
      }
      currentAudioAssetPath.value = path;
      isAudioLoading.value = true;
      await _audioService.playAsset(path);
    } catch (_) {
      audioErrorMessage.value = AudioService.unavailableMessage;
      Helpers.showError(AudioService.unavailableMessage);
    } finally {
      isAudioLoading.value = false;
    }
  }

  Future<void> seekAudioBackward5() async {
    await _audioService.seekBackward5Seconds();
  }

  Future<void> seekAudioForward5() async {
    await _audioService.seekForward5Seconds();
  }

  String formatAudioTime(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void nextPart() {
    if (isLastPart) return;
    currentPartIndex.value++;
    selectedTabIndex.value = 0;
  }

  Future<void> nextOrSubmit(BuildContext context) async {
    if (!isLastPart) {
      nextPart();
      return;
    }

    final isConfirmed = await showConfirmationDialog(
      context: context,
      title: 'Submit full test?',
      message:
          'This will finish the ${skill.value} full test and open your result.',
      confirmText: 'Submit',
    );

    if (!isConfirmed) return;

    _timer?.cancel();
    final sessionIds = <String>[];
    for (final part in parts) {
      sessionIds.add(
        await _practiceRepository.submitExerciseAttempt(
          exercise: part,
          answers: answersByPart[part.id] ?? const <int, String>{},
          timeSpentSeconds: part.durationMinutes * 60,
          mode: mode.value,
          scope: 'Full test',
          setType: PracticeSetTypes.fullTest,
          part: part.part.isEmpty ? null : part.part,
        ),
      );
    }
    Get.offNamed(
      AppRoutes.reviewResult,
      arguments: {
        if (sessionIds.length == 1) 'sessionId': sessionIds.first,
        if (sessionIds.length > 1) 'sessionIds': sessionIds,
      },
    );
    Helpers.showSuccess('Full test submitted.');
  }

  @override
  void onClose() {
    _timer?.cancel();
    _audioPositionSubscription?.cancel();
    _audioDurationSubscription?.cancel();
    _audioStateSubscription?.cancel();
    _audioService.stop();
    super.onClose();
  }
}
