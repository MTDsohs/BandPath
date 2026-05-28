import 'ai_review_model.dart';

class AnswerDetailModel {
  const AnswerDetailModel({
    required this.id,
    required this.questionId,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    this.questionText = '',
    this.explanation = '',
    this.whyWrong = '',
    this.cluePhrase = '',
    this.clueEvidence = '',
    this.clueMapping = '',
    this.recommendation = '',
    this.relatedLessonId = '',
    this.flagged = false,
    this.audioAssetPath,
    this.audioMimeType,
    this.audioFileName,
    this.audioSizeBytes,
    this.audioDurationMs = 0,
    this.audioSource = '',
    this.hasLegacyAudioLocalPath = false,
    this.hasLegacyAudioBase64 = false,
    this.imageBase64,
    this.imageMimeType,
    this.skill,
    this.taskTypeId,
    this.practiceSetId,
    this.passageId,
    this.passageTitle,
    this.passageContent,
    this.passageExcerpt,
    this.listeningSectionId,
    this.transcriptExcerpt,
    this.aiReviewStatus = 'not_requested',
    this.aiReview,
    this.aiReviewError,
    this.aiReviewUpdatedAt,
  });

  final String id;
  final String questionId;
  final String questionText;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final String explanation;
  final String whyWrong;
  final String cluePhrase;
  final String clueEvidence;
  final String clueMapping;
  final String recommendation;
  final String relatedLessonId;
  final bool flagged;
  final String? audioAssetPath;
  final String? audioMimeType;
  final String? audioFileName;
  final int? audioSizeBytes;
  final int audioDurationMs;
  final String audioSource;
  final bool hasLegacyAudioLocalPath;
  final bool hasLegacyAudioBase64;
  final String? imageBase64;
  final String? imageMimeType;
  final String? skill;
  final String? taskTypeId;
  final String? practiceSetId;
  final String? passageId;
  final String? passageTitle;
  final String? passageContent;
  final String? passageExcerpt;
  final String? listeningSectionId;
  final String? transcriptExcerpt;
  final String aiReviewStatus;
  final AiReviewModel? aiReview;
  final String? aiReviewError;
  final DateTime? aiReviewUpdatedAt;

  factory AnswerDetailModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return AnswerDetailModel.fromMap({...data, 'id': id});
  }

  factory AnswerDetailModel.fromMap(Map<String, dynamic> map) {
    return AnswerDetailModel(
      id: _stringFrom(map['id']),
      questionId: _stringFrom(
        map['question_id'] ?? map['questionId'] ?? map['question'],
      ),
      questionText: _stringFrom(
        map['question_text'] ?? map['questionText'] ?? map['text'],
      ),
      userAnswer: _answerStringFrom(
        map['user_answer'] ?? map['userAnswer'] ?? map['answer'],
      ),
      correctAnswer: _answerStringFrom(
        map['correct_answer'] ?? map['correctAnswer'],
      ),
      isCorrect: _boolFrom(map['is_correct'] ?? map['isCorrect']),
      explanation: _stringFrom(map['explanation']),
      whyWrong: _stringFrom(map['why_wrong'] ?? map['whyWrong']),
      cluePhrase: _stringFrom(map['clue_phrase'] ?? map['cluePhrase']),
      clueEvidence: _stringFrom(map['clue_evidence'] ?? map['clueEvidence']),
      clueMapping: _stringFrom(map['clue_mapping'] ?? map['clueMapping']),
      recommendation: _stringFrom(map['recommendation']),
      relatedLessonId: _stringFrom(
        map['related_lesson_id'] ?? map['relatedLessonId'],
      ),
      flagged: _boolFrom(
        map['flagged'] ?? map['is_flagged'] ?? map['isFlagged'],
      ),
      audioAssetPath: _nullableStringFrom(
        map['audio_asset_path'] ?? map['audioAssetPath'],
      ),
      audioMimeType: _nullableStringFrom(
        map['audio_mime_type'] ?? map['audioMimeType'],
      ),
      audioFileName: _nullableStringFrom(
        map['audio_file_name'] ?? map['audioFileName'],
      ),
      audioSizeBytes: _nullableIntFrom(
        map['audio_size_bytes'] ?? map['audioSizeBytes'],
      ),
      audioDurationMs: _intFrom(
        map['audio_duration_ms'] ?? map['audioDurationMs'],
      ),
      audioSource: _stringFrom(map['audio_source'] ?? map['audioSource']),
      hasLegacyAudioLocalPath:
          _nullableStringFrom(
                map['audio_asset_path'] ?? map['audioAssetPath'],
              ) ==
              null &&
          _nullableStringFrom(
                map['audio_local_path'] ?? map['audioLocalPath'],
              ) !=
              null,
      hasLegacyAudioBase64:
          _nullableStringFrom(
                map['audio_asset_path'] ?? map['audioAssetPath'],
              ) ==
              null &&
          _nullableStringFrom(map['audio_base64'] ?? map['audioBase64']) !=
              null,
      imageBase64: _nullableStringFrom(
        map['image_base64'] ?? map['imageBase64'],
      ),
      imageMimeType: _nullableStringFrom(
        map['image_mime_type'] ?? map['imageMimeType'],
      ),
      skill: _nullableStringFrom(map['skill']),
      taskTypeId: _nullableStringFrom(map['task_type_id'] ?? map['taskTypeId']),
      practiceSetId: _nullableStringFrom(
        map['practice_set_id'] ?? map['practiceSetId'],
      ),
      passageId: _nullableStringFrom(map['passage_id'] ?? map['passageId']),
      passageTitle: _nullableStringFrom(
        map['passage_title'] ?? map['passageTitle'],
      ),
      passageContent: _nullableStringFrom(
        map['passage_content'] ?? map['passageContent'],
      ),
      passageExcerpt: _nullableStringFrom(
        map['passage_excerpt'] ?? map['passageExcerpt'],
      ),
      listeningSectionId: _nullableStringFrom(
        map['listening_section_id'] ?? map['listeningSectionId'],
      ),
      transcriptExcerpt: _nullableStringFrom(
        map['transcript_excerpt'] ?? map['transcriptExcerpt'],
      ),
      aiReviewStatus: _normalizedAiStatus(
        map['ai_review_status'] ?? map['aiReviewStatus'],
      ),
      aiReview: _aiReviewFrom(map['ai_review'] ?? map['aiReview']),
      aiReviewError: _nullableStringFrom(
        map['ai_review_error'] ?? map['aiReviewError'],
      ),
      aiReviewUpdatedAt: _dateTimeFrom(
        map['ai_review_updated_at'] ?? map['aiReviewUpdatedAt'],
      ),
    );
  }

  AnswerDetailModel copyWith({
    String? questionText,
    String? correctAnswer,
    String? explanation,
    bool? flagged,
    String? aiReviewStatus,
    AiReviewModel? aiReview,
    String? aiReviewError,
    DateTime? aiReviewUpdatedAt,
  }) {
    return AnswerDetailModel(
      id: id,
      questionId: questionId,
      questionText: questionText ?? this.questionText,
      userAnswer: userAnswer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      isCorrect: isCorrect,
      explanation: explanation ?? this.explanation,
      whyWrong: whyWrong,
      cluePhrase: cluePhrase,
      clueEvidence: clueEvidence,
      clueMapping: clueMapping,
      recommendation: recommendation,
      relatedLessonId: relatedLessonId,
      flagged: flagged ?? this.flagged,
      audioAssetPath: audioAssetPath,
      audioMimeType: audioMimeType,
      audioFileName: audioFileName,
      audioSizeBytes: audioSizeBytes,
      audioDurationMs: audioDurationMs,
      audioSource: audioSource,
      hasLegacyAudioLocalPath: hasLegacyAudioLocalPath,
      hasLegacyAudioBase64: hasLegacyAudioBase64,
      imageBase64: imageBase64,
      imageMimeType: imageMimeType,
      skill: skill,
      taskTypeId: taskTypeId,
      practiceSetId: practiceSetId,
      passageId: passageId,
      passageTitle: passageTitle,
      passageContent: passageContent,
      passageExcerpt: passageExcerpt,
      listeningSectionId: listeningSectionId,
      transcriptExcerpt: transcriptExcerpt,
      aiReviewStatus: aiReviewStatus ?? this.aiReviewStatus,
      aiReview: aiReview ?? this.aiReview,
      aiReviewError: aiReviewError ?? this.aiReviewError,
      aiReviewUpdatedAt: aiReviewUpdatedAt ?? this.aiReviewUpdatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question_id': questionId,
      'question_text': questionText,
      'user_answer': userAnswer,
      'correct_answer': correctAnswer,
      'is_correct': isCorrect,
      'explanation': explanation,
      'why_wrong': whyWrong,
      'clue_phrase': cluePhrase,
      'clue_evidence': clueEvidence,
      'clue_mapping': clueMapping,
      'recommendation': recommendation,
      'related_lesson_id': relatedLessonId,
      'flagged': flagged,
      'audio_asset_path': audioAssetPath,
      'audio_mime_type': audioMimeType,
      'audio_file_name': audioFileName,
      'audio_size_bytes': audioSizeBytes,
      'audio_duration_ms': audioDurationMs,
      'audio_source': audioSource,
      'skill': skill,
      'task_type_id': taskTypeId,
      'practice_set_id': practiceSetId,
      'passage_id': passageId,
      'passage_title': passageTitle,
      'passage_content': passageContent,
      'passage_excerpt': passageExcerpt,
      'listening_section_id': listeningSectionId,
      'transcript_excerpt': transcriptExcerpt,
      'ai_review_status': aiReviewStatus,
      'ai_review': aiReview?.toMap(),
      'ai_review_error': aiReviewError,
      'ai_review_updated_at': aiReviewUpdatedAt?.toIso8601String(),
    };
  }

  bool get hasMedia =>
      (audioAssetPath?.isNotEmpty ?? false) ||
      hasLegacyAudioLocalPath ||
      hasLegacyAudioBase64 ||
      (imageBase64?.isNotEmpty ?? false);

  static String _stringFrom(Object? value) => value?.toString() ?? '';

  static String? _nullableStringFrom(Object? value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return null;
    return text;
  }

  static int? _nullableIntFrom(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static int _intFrom(Object? value) => _nullableIntFrom(value) ?? 0;

  static String _answerStringFrom(Object? value) {
    if (value is Iterable) {
      return value.map((item) => item.toString()).join(', ');
    }
    return _stringFrom(value);
  }

  static bool _boolFrom(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  static AiReviewModel? _aiReviewFrom(Object? value) {
    if (value is Map) {
      final data = value.map((key, value) => MapEntry(key.toString(), value));
      final model = AiReviewModel.fromMap(data);
      return model.hasContent ? model : null;
    }
    return null;
  }

  static String _normalizedAiStatus(Object? value) {
    final status = value?.toString().trim();
    const allowed = {'not_requested', 'loading', 'completed', 'failed'};
    if (status != null && allowed.contains(status)) return status;
    return 'not_requested';
  }

  static DateTime? _dateTimeFrom(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      final converted = (value as dynamic).toDate();
      if (converted is DateTime) return converted;
    } catch (_) {}
    return null;
  }
}
