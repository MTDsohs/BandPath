import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/review_result_model.dart';
import '../../../data/repositories/ai_review_repository.dart';
import '../../../data/repositories/review_repository.dart';

class ReviewController extends GetxController {
  ReviewController(this._reviewRepository, this._aiReviewRepository);

  final ReviewRepository _reviewRepository;
  final AiReviewRepository _aiReviewRepository;

  final isLoading = true.obs;
  final isAutoGeneratingAiReviews = false.obs;
  final generatingAnswerIds = <String>{}.obs;
  final result = Rxn<ReviewResultModel>();
  final partResults = <ReviewResultModel>[].obs;
  final reviewTitle = 'Results'.obs;
  final userAnswers = <int, String>{}.obs;

  final currentPartIndex = 0.obs;
  final currentReviewIndex = 0.obs;
  final reviewTabIndex = 1.obs;
  bool _hasStartedAutoGenerateAiReviews = false;

  bool get hasMultipleParts => partResults.length > 1;
  ReviewResultModel? get currentResult {
    if (partResults.isNotEmpty) return partResults[currentPartIndex.value];
    return result.value;
  }

  List<ReviewQuestionResultModel> get questions =>
      currentResult?.questions ?? const [];
  String get passageTitle => currentResult?.passageTitle ?? '';
  String get passageContent => currentResult?.passageContent ?? '';
  int get correctCount =>
      partResults.isNotEmpty
          ? partResults.fold(0, (total, item) => total + item.correctCount)
          : result.value?.correctCount ?? 0;
  int get totalQuestions =>
      partResults.isNotEmpty
          ? partResults.fold(0, (total, item) => total + item.questions.length)
          : result.value?.questions.length ?? 0;
  double get accuracy =>
      totalQuestions == 0 ? 0 : correctCount / totalQuestions;
  String get timeString {
    final seconds =
        partResults.isNotEmpty
            ? partResults.fold(
              0,
              (total, item) => total + item.timeTakenSeconds,
            )
            : result.value?.timeTakenSeconds ?? 0;
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    if (minutes > 0) return '${minutes}m ${remaining}s';
    return '${remaining}s';
  }

  ReviewQuestionResultModel? get currentQuestion {
    if (questions.isEmpty) return null;
    final index = currentReviewIndex.value;
    if (index < 0 || index >= questions.length) return null;
    return questions[index];
  }

  @override
  void onInit() {
    super.onInit();
    loadResult();
  }

  Future<void> loadResult() async {
    final previousPartIndex = currentPartIndex.value;
    final previousReviewIndex = currentReviewIndex.value;
    isLoading.value = true;
    try {
      final args = Get.arguments;
      if (args is Map && args['sessionIds'] is List) {
        final sessionIds =
            (args['sessionIds'] as List)
                .whereType<String>()
                .where((item) => item.trim().isNotEmpty)
                .toList();
        partResults.value = await _reviewRepository
            .getReviewResultsBySessionIds(sessionIds);
        result.value = partResults.isEmpty ? null : partResults.first;
        reviewTitle.value = 'Full test result';
        _syncUserAnswersForCurrentPart();
      } else if (args is Map &&
          args['reviewResults'] is List<ReviewResultModel>) {
        final initialResults = args['reviewResults'] as List<ReviewResultModel>;
        final sessionIds = _sessionIdsFromResults(initialResults);
        if (sessionIds.isNotEmpty) {
          _log('Reloading reviewResults from Firebase. sessionIds=$sessionIds');
          final freshResults = await _reviewRepository
              .getReviewResultsBySessionIds(sessionIds);
          partResults.value =
              freshResults.isEmpty ? initialResults : freshResults;
        } else {
          partResults.value = initialResults;
        }
        result.value = partResults.isEmpty ? null : partResults.first;
        reviewTitle.value = args['reviewTitle'] as String? ?? 'Practice result';
        _syncUserAnswersForCurrentPart();
      } else if (args is Map && args['reviewResult'] is ReviewResultModel) {
        final initialResult = args['reviewResult'] as ReviewResultModel;
        final sessionId = _sessionIdFromResult(initialResult);
        if (sessionId.isNotEmpty) {
          _log('Reloading reviewResult from Firebase. sessionId=$sessionId');
          final freshResult = await _reviewRepository
              .getReviewResultBySessionId(sessionId);
          result.value = freshResult ?? initialResult;
        } else {
          result.value = initialResult;
        }
        partResults.clear();
        reviewTitle.value = result.value?.title ?? 'Results';
        userAnswers.value = {
          for (final question
              in result.value?.questions ?? const <ReviewQuestionResultModel>[])
            if (question.userAnswer != null) question.id: question.userAnswer!,
        };
      } else if (args is Map && args['answers'] is Map) {
        final rawAnswers = args['answers'] as Map;
        userAnswers.value = rawAnswers.map(
          (key, value) => MapEntry(key as int, value as String),
        );
        result.value = await _reviewRepository.buildResult(
          exerciseId: args['exerciseId'] as String? ?? 'r4-ex1',
          answers: Map<int, String>.from(userAnswers),
          timeTakenSeconds: args['time'] as int? ?? 0,
        );
        partResults.clear();
        reviewTitle.value = result.value?.title ?? 'Results';
      } else if (args is Map && args['sessionId'] is String) {
        result.value = await _reviewRepository.getReviewResultBySessionId(
          args['sessionId'] as String,
        );
        partResults.clear();
        reviewTitle.value = result.value?.title ?? 'Results';
        userAnswers.value = {
          for (final question
              in result.value?.questions ?? const <ReviewQuestionResultModel>[])
            if (question.userAnswer != null) question.id: question.userAnswer!,
        };
      } else {
        result.value = await _reviewRepository.getLatestReviewResultForUser('');
        partResults.clear();
        reviewTitle.value = result.value?.title ?? 'Results';
        userAnswers.value = {
          for (final question
              in result.value?.questions ?? const <ReviewQuestionResultModel>[])
            question.id: question.userAnswer ?? '',
        }..removeWhere((_, value) => value.isEmpty);
      }
    } finally {
      if (partResults.isNotEmpty && previousPartIndex < partResults.length) {
        currentPartIndex.value = previousPartIndex;
      }
      if (previousReviewIndex < questions.length) {
        currentReviewIndex.value = previousReviewIndex;
      }
      isLoading.value = false;
    }
  }

  Future<void> generateAiReviewForCurrentAnswer() async {
    final question = currentQuestion;
    if (question == null || question.isCorrect) return;
    if (question.sessionId.trim().isEmpty || question.answerId.trim().isEmpty) {
      _log(
        'AI review blocked: missing sessionId/answerId. '
        'questionId=${question.id}, sessionId=${question.sessionId}, '
        'answerId=${question.answerId}',
      );
      Helpers.showError('This answer cannot request AI review yet.');
      return;
    }

    _log(
      'AI review requested. questionId=${question.id}, '
      'sessionId=${question.sessionId}, answerId=${question.answerId}',
    );
    generatingAnswerIds.add(question.answerId);
    try {
      final aiReview = await _aiReviewRepository.generateAiReview(
        sessionId: question.sessionId,
        answerId: question.answerId,
      );
      _log(
        'AI review generated. answerId=${question.answerId}, '
        'hasContent=${aiReview?.hasContent == true}, '
        'summaryLength=${aiReview?.summary.length ?? 0}',
      );
      await loadResult();
      Helpers.showSuccess('AI insight generated.');
    } catch (error) {
      _log(
        'AI review failed. answerId=${question.answerId}, error=$error',
        error: error,
      );
      Helpers.showError(error.toString());
      await loadResult();
    } finally {
      generatingAnswerIds.remove(question.answerId);
    }
  }

  Future<void> autoGenerateMissingAiReviews() async {
    if (_hasStartedAutoGenerateAiReviews || isLoading.value) return;
    _hasStartedAutoGenerateAiReviews = true;

    final targets = _missingAiReviewQuestions();
    _log('Auto AI review scan completed. missingCount=${targets.length}');
    if (targets.isEmpty) return;

    isAutoGeneratingAiReviews.value = true;
    var generatedCount = 0;
    var failedCount = 0;

    for (final question in targets) {
      if (question.sessionId.trim().isEmpty ||
          question.answerId.trim().isEmpty) {
        _log(
          'Auto AI review skipped: missing sessionId/answerId. '
          'questionId=${question.id}, sessionId=${question.sessionId}, '
          'answerId=${question.answerId}',
        );
        continue;
      }

      generatingAnswerIds.add(question.answerId);
      try {
        _log(
          'Auto AI review generating. questionId=${question.id}, '
          'sessionId=${question.sessionId}, answerId=${question.answerId}',
        );
        final aiReview = await _aiReviewRepository.generateAiReview(
          sessionId: question.sessionId,
          answerId: question.answerId,
        );
        if (aiReview?.hasContent == true) {
          generatedCount++;
        }
        _log(
          'Auto AI review generated. answerId=${question.answerId}, '
          'hasContent=${aiReview?.hasContent == true}',
        );
      } catch (error) {
        failedCount++;
        _log(
          'Auto AI review failed. answerId=${question.answerId}, error=$error',
          error: error,
        );
      } finally {
        generatingAnswerIds.remove(question.answerId);
      }
    }

    isAutoGeneratingAiReviews.value = false;
    _log(
      'Auto AI review finished. generatedCount=$generatedCount, '
      'failedCount=$failedCount',
    );
    await loadResult();
  }

  List<ReviewQuestionResultModel> _missingAiReviewQuestions() {
    final allQuestions =
        partResults.isNotEmpty
            ? partResults.expand((item) => item.questions)
            : result.value?.questions ?? const <ReviewQuestionResultModel>[];
    return allQuestions
        .where((question) {
          if (question.isCorrect) return false;
          if (question.aiReviewStatus == 'loading') return false;
          if (generatingAnswerIds.contains(question.answerId)) return false;
          if (question.aiReviewStatus == 'completed' &&
              question.aiReview?.hasContent == true) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  List<String> _sessionIdsFromResults(List<ReviewResultModel> results) {
    return results
        .map(_sessionIdFromResult)
        .where((sessionId) => sessionId.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  String _sessionIdFromResult(ReviewResultModel result) {
    if (result.id.trim().isNotEmpty) return result.id.trim();
    for (final question in result.questions) {
      if (question.sessionId.trim().isNotEmpty) {
        return question.sessionId.trim();
      }
    }
    return '';
  }

  void _log(String message, {Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: 'ReviewController',
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _syncUserAnswersForCurrentPart() {
    userAnswers.value = {
      for (final question in questions)
        if (question.userAnswer != null) question.id: question.userAnswer!,
    };
  }

  void selectReviewPart(int index) {
    if (index < 0 || index >= partResults.length) return;
    currentPartIndex.value = index;
    currentReviewIndex.value = 0;
    reviewTabIndex.value = 1;
    _syncUserAnswersForCurrentPart();
  }

  void nextReviewPartOrFinish() {
    if (hasMultipleParts && currentPartIndex.value < partResults.length - 1) {
      selectReviewPart(currentPartIndex.value + 1);
      return;
    }
    Get.back();
  }

  void goToReviewDetail() {
    currentReviewIndex.value = 0;
    reviewTabIndex.value = 1;
    if (partResults.isNotEmpty) {
      Get.toNamed(
        AppRoutes.reviewDetail,
        arguments: {
          'reviewTitle': reviewTitle.value,
          'reviewResults': List<ReviewResultModel>.from(partResults),
        },
      );
    } else {
      Get.toNamed(
        AppRoutes.reviewDetail,
        arguments: {'reviewResult': result.value},
      );
    }
  }

  void retryExercise() {
    if (partResults.isNotEmpty) {
      Get.offNamed(
        AppRoutes.practiceExam,
        arguments: {'skill': currentResult?.skill ?? 'Reading', 'mode': 'Exam'},
      );
      return;
    }

    Get.offNamed(
      AppRoutes.exercise,
      arguments: {
        'exerciseId': result.value?.exerciseId ?? 'r4-ex1',
        'taskTypeId': result.value?.taskTypeId,
      },
    );
  }

  void confirmAndFinish() {
    Get.offAllNamed(AppRoutes.learn);
  }

  void goHome() => Get.offAllNamed(AppRoutes.home);
}
