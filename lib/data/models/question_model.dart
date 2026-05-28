import '../../core/constants/content_status.dart';

class QuestionTypes {
  QuestionTypes._();

  static const String multipleChoice = 'multiple_choice';
  static const String multipleSelect = 'multiple_select';
  static const String shortAnswer = 'short_answer';
  static const String trueFalse = 'true_false';
  static const String matching = 'matching';

  static const List<String> values = [
    multipleChoice,
    multipleSelect,
    shortAnswer,
    trueFalse,
    matching,
  ];

  static bool requiresOptions(String value) {
    return value == multipleChoice ||
        value == multipleSelect ||
        value == matching;
  }
}

class QuestionDifficulties {
  QuestionDifficulties._();

  static const String easy = 'easy';
  static const String medium = 'medium';
  static const String hard = 'hard';

  static const List<String> values = [easy, medium, hard];
}

class QuestionModel {
  const QuestionModel({
    required this.id,
    required this.skill,
    required this.taskTypeId,
    required this.questionType,
    required this.difficulty,
    required this.text,
    this.status = ContentStatus.draft,
    this.validationStatus,
    this.options = const [],
    this.correctAnswer = '',
    this.acceptableAnswers = const [],
    this.wordLimit,
    this.hint = '',
    this.cluePhrase = '',
    this.clue = '',
    this.explanation = '',
    this.tags = const [],
    this.createdAt,
    this.updatedAt,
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
  final String skill;
  final String taskTypeId;
  final String questionType;
  final String difficulty;
  final String status;
  final String? validationStatus;
  final String text;
  final List<String> options;
  final String correctAnswer;
  final List<String> acceptableAnswers;
  final int? wordLimit;
  final String hint;
  final String cluePhrase;
  final String clue;
  final String explanation;
  final List<String> tags;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? audioAssetPath;
  final String? audioMimeType;
  final String? audioFileName;
  final int? audioSizeBytes;
  final int audioDurationMs;
  final String audioSource;
  final bool hasLegacyAudioLocalPath;
  final bool hasLegacyAudioBase64;

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'] as String? ?? '',
      skill: map['skill'] as String? ?? '',
      taskTypeId:
          map['taskTypeId'] as String? ?? map['task_type_id'] as String? ?? '',
      questionType: _questionTypeFrom(
        map['questionType'] ?? map['question_type'],
      ),
      difficulty: _difficultyFrom(map['difficulty']),
      status: _statusFrom(map['status']),
      validationStatus:
          map['validationStatus'] as String? ??
          map['validation_status'] as String?,
      text: map['text'] as String? ?? '',
      options: _stringListFrom(map['options']),
      correctAnswer:
          map['correctAnswer'] as String? ??
          map['correct_answer'] as String? ??
          '',
      acceptableAnswers: _stringListFrom(
        map['acceptableAnswers'] ?? map['acceptable_answers'],
      ),
      wordLimit: _nullableIntFrom(map['wordLimit'] ?? map['word_limit']),
      hint: map['hint'] as String? ?? '',
      cluePhrase:
          map['cluePhrase'] as String? ?? map['clue_phrase'] as String? ?? '',
      clue: map['clue'] as String? ?? '',
      explanation: map['explanation'] as String? ?? '',
      tags: _stringListFrom(map['tags']),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
      audioAssetPath:
          map['audioAssetPath'] as String? ??
          map['audio_asset_path'] as String?,
      audioMimeType:
          map['audioMimeType'] as String? ?? map['audio_mime_type'] as String?,
      audioFileName:
          map['audioFileName'] as String? ?? map['audio_file_name'] as String?,
      audioSizeBytes: _nullableIntFrom(
        map['audioSizeBytes'] ?? map['audio_size_bytes'],
      ),
      audioDurationMs: _intFrom(
        map['audioDurationMs'] ?? map['audio_duration_ms'],
      ),
      audioSource:
          map['audioSource'] as String? ?? map['audio_source'] as String? ?? '',
      hasLegacyAudioLocalPath:
          _hasNoAssetPath(map) &&
          (_hasNonEmptyString(map['audioLocalPath']) ||
              _hasNonEmptyString(map['audio_local_path'])),
      hasLegacyAudioBase64:
          _hasNoAssetPath(map) &&
          (_hasNonEmptyString(map['audioBase64']) ||
              _hasNonEmptyString(map['audio_base64'])),
    );
  }

  factory QuestionModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return QuestionModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'skill': skill,
      'task_type_id': taskTypeId,
      'question_type': questionType,
      'difficulty': difficulty,
      'status': status,
      'validation_status': validationStatus,
      'text': text,
      'options': options,
      'correct_answer': correctAnswer,
      'acceptable_answers': acceptableAnswers,
      'word_limit': wordLimit,
      'hint': hint,
      'clue_phrase': cluePhrase,
      'clue': clue,
      'explanation': explanation,
      'tags': tags,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'audio_asset_path': audioAssetPath,
      'audio_mime_type': audioMimeType,
      'audio_file_name': audioFileName,
      'audio_size_bytes': audioSizeBytes,
      'audio_duration_ms': audioDurationMs,
      'audio_source': audioSource,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  QuestionModel copyWith({
    String? id,
    String? skill,
    String? taskTypeId,
    String? questionType,
    String? difficulty,
    String? status,
    String? validationStatus,
    String? text,
    List<String>? options,
    String? correctAnswer,
    List<String>? acceptableAnswers,
    int? wordLimit,
    String? hint,
    String? cluePhrase,
    String? clue,
    String? explanation,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? audioAssetPath,
    String? audioMimeType,
    String? audioFileName,
    int? audioSizeBytes,
    int? audioDurationMs,
    String? audioSource,
    bool? hasLegacyAudioLocalPath,
    bool? hasLegacyAudioBase64,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      skill: skill ?? this.skill,
      taskTypeId: taskTypeId ?? this.taskTypeId,
      questionType: questionType ?? this.questionType,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      validationStatus: validationStatus ?? this.validationStatus,
      text: text ?? this.text,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      acceptableAnswers: acceptableAnswers ?? this.acceptableAnswers,
      wordLimit: wordLimit ?? this.wordLimit,
      hint: hint ?? this.hint,
      cluePhrase: cluePhrase ?? this.cluePhrase,
      clue: clue ?? this.clue,
      explanation: explanation ?? this.explanation,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      audioAssetPath: audioAssetPath ?? this.audioAssetPath,
      audioMimeType: audioMimeType ?? this.audioMimeType,
      audioFileName: audioFileName ?? this.audioFileName,
      audioSizeBytes: audioSizeBytes ?? this.audioSizeBytes,
      audioDurationMs: audioDurationMs ?? this.audioDurationMs,
      audioSource: audioSource ?? this.audioSource,
      hasLegacyAudioLocalPath:
          hasLegacyAudioLocalPath ?? this.hasLegacyAudioLocalPath,
      hasLegacyAudioBase64: hasLegacyAudioBase64 ?? this.hasLegacyAudioBase64,
    );
  }

  static List<String> _stringListFrom(Object? value) {
    if (value is Iterable) {
      return value
          .whereType<Object>()
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return value
          .split(RegExp(r'[\n,]'))
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static bool _hasNoAssetPath(Map<String, dynamic> map) {
    return !_hasNonEmptyString(map['audioAssetPath']) &&
        !_hasNonEmptyString(map['audio_asset_path']);
  }

  static bool _hasNonEmptyString(Object? value) {
    return value is String && value.trim().isNotEmpty;
  }

  static int? _nullableIntFrom(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static int _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _difficultyFrom(Object? value) {
    final difficulty = value is String ? value.trim().toLowerCase() : null;
    if (QuestionDifficulties.values.contains(difficulty)) return difficulty!;
    return QuestionDifficulties.medium;
  }

  static String _questionTypeFrom(Object? value) {
    final type = value is String ? value.trim().toLowerCase() : null;
    if (QuestionTypes.values.contains(type)) return type!;
    return QuestionTypes.multipleChoice;
  }

  static String _statusFrom(Object? value) {
    final status = value is String ? value.trim().toLowerCase() : null;
    if (ContentStatus.values.contains(status)) return status!;
    return ContentStatus.draft;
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
