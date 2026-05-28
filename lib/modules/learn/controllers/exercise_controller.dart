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

class ExerciseController extends GetxController {
  ExerciseController(this._practiceRepository, this._audioService);

  final PracticeRepository _practiceRepository;
  final AudioService _audioService;

  final isLoading = true.obs;
  final isSubmitting = false.obs;
  final exercise = Rxn<ExerciseSetModel>();
  final errorMessage = ''.obs;

  final isQuestionGridVisible = true.obs;
  final selectedTabIndex = 0.obs;
  final isHighlightMode = false.obs;

  final answers = <int, String>{}.obs;
  final flags = <int, bool>{}.obs;
  final hintVisibility = <String, bool>{}.obs;

  final elapsedSeconds = 0.obs;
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

  List<ExerciseQuestionModel> get questions =>
      exercise.value?.questions ?? const [];
  String get passageTitle => exercise.value?.passageTitle ?? '';
  String get passageContent => exercise.value?.passageContent ?? '';
  bool get hasAudio =>
      exercise.value?.audioAssetPath?.trim().isNotEmpty == true;
  String get title {
    final currentExercise = exercise.value;
    if (currentExercise == null) return 'Exercise';

    final resourceTitle = currentExercise.passageTitle.trim();
    final setTitle = currentExercise.title.trim();
    if (resourceTitle.isNotEmpty && resourceTitle != setTitle) {
      return resourceTitle;
    }
    if (setTitle.isNotEmpty) return setTitle;
    return _friendlySetType(currentExercise.questionType);
  }

  @override
  void onInit() {
    super.onInit();
    _bindAudioStreams();
    loadExercise();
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

  Future<void> loadExercise() async {
    isLoading.value = true;
    try {
      final args = Get.arguments;
      final exerciseId = args is Map ? args['exerciseId'] as String? : null;
      final practiceSetId =
          args is Map ? args['practiceSetId'] as String? : null;
      final taskTypeId = args is Map ? args['taskTypeId'] as String? : null;
      final skill = args is Map ? args['skill'] as String? : null;
      final part = args is Map ? args['part'] as String? : null;
      final setType =
          args is Map
              ? args['setType'] as String? ?? PracticeSetTypes.miniDrill
              : PracticeSetTypes.miniDrill;

      final loaded = await _practiceRepository.getLearnerExerciseSet(
        practiceSetId: practiceSetId ?? exerciseId,
        taskTypeId: taskTypeId,
        skill: skill,
        setType: setType,
        part: part,
      );
      exercise.value = loaded;
      flags
        ..clear()
        ..addEntries(questions.map((question) => MapEntry(question.id, false)));
      hintVisibility
        ..clear()
        ..addEntries(
          questions.map((question) => MapEntry(hintKey(question), false)),
        );
      if (loaded == null) {
        errorMessage.value = 'No published practice set available.';
      } else {
        errorMessage.value = '';
        _startTimer();
      }
    } catch (error) {
      exercise.value = null;
      hintVisibility.clear();
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds.value++;
    });
  }

  String get timerString {
    final minutes = elapsedSeconds.value ~/ 60;
    final seconds = elapsedSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void toggleGrid() => isQuestionGridVisible.toggle();
  void toggleHighlight() => isHighlightMode.toggle();
  void setTab(int index) => selectedTabIndex.value = index;

  void toggleFlag(int id) {
    flags[id] = !(flags[id] ?? false);
  }

  void selectAnswer(int id, String answer) {
    answers[id] = answer;
  }

  void enterTextAnswer(int id, String answer) {
    final value = answer.trim();
    if (value.isEmpty) {
      answers.remove(id);
      return;
    }
    answers[id] = value;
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

  String hintKey(ExerciseQuestionModel question) {
    final firestoreId = question.questionId?.trim();
    if (firestoreId != null && firestoreId.isNotEmpty) return firestoreId;
    return question.id.toString();
  }

  bool isHintVisible(ExerciseQuestionModel question) {
    return hintVisibility[hintKey(question)] ?? false;
  }

  void toggleHint(ExerciseQuestionModel question) {
    final key = hintKey(question);
    hintVisibility[key] = !(hintVisibility[key] ?? false);
  }

  Future<void> submitExercise(BuildContext context) async {
    final currentExercise = exercise.value;
    if (currentExercise == null) {
      Helpers.showError('Exercise data is not ready.');
      return;
    }

    final unanswered = questions.length - answers.length;
    final message =
        unanswered > 0
            ? 'You still have $unanswered unanswered question(s). Submit anyway?'
            : 'All questions are answered. Submit your result now?';

    final isConfirmed = await showConfirmationDialog(
      context: context,
      title: 'Submit exercise?',
      message: message,
      confirmText: 'Submit',
    );

    if (!isConfirmed) return;

    try {
      isSubmitting.value = true;
      _timer?.cancel();
      final sessionId = await _practiceRepository.submitExerciseAttempt(
        exercise: currentExercise,
        answers: Map<int, String>.from(answers),
        flags: Map<int, bool>.from(flags),
        timeSpentSeconds: elapsedSeconds.value,
        mode: _argumentString('mode') ?? PracticeSetModes.guided,
        scope: _argumentString('scope') ?? 'Learn',
        part: _argumentString('part'),
      );

      Get.offNamed(AppRoutes.reviewResult, arguments: {'sessionId': sessionId});
      Helpers.showSuccess('Exercise submitted successfully.');
    } catch (error) {
      _startTimer();
      Helpers.showError(error.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _argumentString(String key) {
    final args = Get.arguments;
    if (args is Map && args[key] is String) return args[key] as String;
    return null;
  }

  String _friendlySetType(String value) {
    return switch (value.trim().toLowerCase()) {
      PracticeSetTypes.miniDrill => 'Mini Drill',
      PracticeSetTypes.partPractice => 'Part Practice',
      PracticeSetTypes.fullTest => 'Full Test',
      _ => 'Exercise',
    };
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
