import 'question_model.dart';

class ExerciseQuestionModel {
  const ExerciseQuestionModel({
    required this.id,
    required this.text,
    required this.hint,
    required this.options,
    required this.correctAnswer,
    this.questionId,
    this.questionType = QuestionTypes.multipleChoice,
    this.acceptableAnswers = const [],
    this.wordLimit,
    this.whyWrong = '',
    this.cluePhrase = '',
    this.clueEvidence = '',
    this.clueExplanation = '',
  });

  final int id;
  final String? questionId;
  final String questionType;
  final String text;
  final String hint;
  final List<String> options;
  final String correctAnswer;
  final List<String> acceptableAnswers;
  final int? wordLimit;
  final String whyWrong;
  final String cluePhrase;
  final String clueEvidence;
  final String clueExplanation;

  String get firestoreQuestionId => questionId ?? id.toString();

  bool get isShortAnswer => questionType == QuestionTypes.shortAnswer;

  bool get isUnsupportedLearnerType =>
      questionType == QuestionTypes.multipleSelect ||
      questionType == QuestionTypes.matching;

  String get wordLimitInstruction {
    final limit = wordLimit;
    if (limit == null || limit <= 0) return '';
    return limit == 1 ? 'NO MORE THAN ONE WORD' : 'NO MORE THAN $limit WORDS';
  }
}

class ExerciseSetModel {
  const ExerciseSetModel({
    required this.id,
    required this.taskTypeId,
    required this.lessonId,
    required this.title,
    required this.skill,
    required this.questionType,
    required this.passageTitle,
    required this.passageContent,
    required this.questions,
    this.part = '',
    this.durationMinutes = 20,
    this.passageId,
    this.listeningSectionId,
    this.transcriptExcerpt,
    this.audioAssetPath,
    this.audioMimeType,
    this.audioFileName,
    this.audioSizeBytes,
    this.audioDurationMs = 0,
    this.audioSource = '',
    this.hasLegacyAudioLocalPath = false,
    this.hasLegacyAudioBase64 = false,
  });

  final String id;
  final String taskTypeId;
  final String lessonId;
  final String title;
  final String skill;
  final String questionType;
  final String passageTitle;
  final String passageContent;
  final List<ExerciseQuestionModel> questions;
  final String part;
  final int durationMinutes;
  final String? passageId;
  final String? listeningSectionId;
  final String? transcriptExcerpt;
  final String? audioAssetPath;
  final String? audioMimeType;
  final String? audioFileName;
  final int? audioSizeBytes;
  final int audioDurationMs;
  final String audioSource;
  final bool hasLegacyAudioLocalPath;
  final bool hasLegacyAudioBase64;
}
