import 'exercise_model.dart';
import 'ai_review_model.dart';

class ReviewQuestionResultModel {
  const ReviewQuestionResultModel({
    required this.id,
    required this.text,
    required this.correctAnswer,
    this.answerId = '',
    this.sessionId = '',
    this.userAnswer,
    this.isCorrectOverride,
    this.whyWrong = '',
    this.cluePhrase = '',
    this.clueEvidence = '',
    this.clueExplanation = '',
    this.aiReviewStatus = 'not_requested',
    this.aiReview,
    this.aiReviewError,
  });

  factory ReviewQuestionResultModel.fromQuestion({
    required ExerciseQuestionModel question,
    required String? userAnswer,
  }) {
    return ReviewQuestionResultModel(
      id: question.id,
      text: question.text,
      userAnswer: userAnswer,
      correctAnswer: question.correctAnswer,
      isCorrectOverride:
          userAnswer == null ? null : userAnswer == question.correctAnswer,
      whyWrong: question.whyWrong,
      cluePhrase: question.cluePhrase,
      clueEvidence: question.clueEvidence,
      clueExplanation: question.clueExplanation,
    );
  }

  final int id;
  final String answerId;
  final String sessionId;
  final String text;
  final String? userAnswer;
  final String correctAnswer;
  final bool? isCorrectOverride;
  final String whyWrong;
  final String cluePhrase;
  final String clueEvidence;
  final String clueExplanation;
  final String aiReviewStatus;
  final AiReviewModel? aiReview;
  final String? aiReviewError;

  bool get isCorrect => isCorrectOverride ?? userAnswer == correctAnswer;
}

class ReviewResultModel {
  const ReviewResultModel({
    required this.id,
    required this.exerciseId,
    required this.title,
    required this.skill,
    required this.passageTitle,
    required this.passageContent,
    required this.questions,
    required this.timeTakenSeconds,
    this.taskTypeId = '',
  });

  final String id;
  final String exerciseId;
  final String taskTypeId;
  final String title;
  final String skill;
  final String passageTitle;
  final String passageContent;
  final List<ReviewQuestionResultModel> questions;
  final int timeTakenSeconds;

  int get correctCount => questions.where((item) => item.isCorrect).length;

  double get accuracy =>
      questions.isEmpty ? 0 : correctCount / questions.length;

  String get timeString {
    final minutes = timeTakenSeconds ~/ 60;
    final seconds = timeTakenSeconds % 60;
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }
}
