class AiReviewModel {
  const AiReviewModel({
    this.summary = '',
    this.whyWrong = '',
    this.errorLabels = const [],
    this.clueMapping = const AiReviewClueMappingModel(),
    this.recommendedLessonIds = const [],
    this.nextPracticeSuggestion = '',
  });

  final String summary;
  final String whyWrong;
  final List<AiReviewErrorLabelModel> errorLabels;
  final AiReviewClueMappingModel clueMapping;
  final List<String> recommendedLessonIds;
  final String nextPracticeSuggestion;

  bool get hasContent =>
      summary.trim().isNotEmpty ||
      whyWrong.trim().isNotEmpty ||
      clueMapping.hasContent ||
      nextPracticeSuggestion.trim().isNotEmpty;

  factory AiReviewModel.fromMap(Map<String, dynamic> map) {
    return AiReviewModel(
      summary: _stringFrom(map['summary']),
      whyWrong: _stringFrom(map['whyWrong'] ?? map['why_wrong']),
      errorLabels: _listFrom(map['errorLabels'] ?? map['error_labels'])
          .whereType<Map>()
          .map(
            (item) => AiReviewErrorLabelModel.fromMap(
              item.map((key, value) => MapEntry(key.toString(), value)),
            ),
          )
          .toList(growable: false),
      clueMapping: AiReviewClueMappingModel.fromMap(
        _mapFrom(map['clueMapping'] ?? map['clue_mapping']),
      ),
      recommendedLessonIds: _listFrom(
        map['recommendedLessonIds'] ?? map['recommended_lesson_ids'],
      ).map((item) => item.toString()).toList(growable: false),
      nextPracticeSuggestion: _stringFrom(
        map['nextPracticeSuggestion'] ?? map['next_practice_suggestion'],
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'summary': summary,
      'whyWrong': whyWrong,
      'errorLabels': errorLabels.map((item) => item.toMap()).toList(),
      'clueMapping': clueMapping.toMap(),
      'recommendedLessonIds': recommendedLessonIds,
      'nextPracticeSuggestion': nextPracticeSuggestion,
    };
  }

  static String _stringFrom(Object? value) => value?.toString() ?? '';

  static List<Object?> _listFrom(Object? value) {
    if (value is Iterable) return value.toList(growable: false);
    return const [];
  }

  static Map<String, dynamic> _mapFrom(Object? value) {
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    return const {};
  }
}

class AiReviewClueMappingModel {
  const AiReviewClueMappingModel({
    this.questionPhrase = '',
    this.passageEvidence = '',
    this.explanation = '',
  });

  final String questionPhrase;
  final String passageEvidence;
  final String explanation;

  bool get hasContent =>
      questionPhrase.trim().isNotEmpty ||
      passageEvidence.trim().isNotEmpty ||
      explanation.trim().isNotEmpty;

  factory AiReviewClueMappingModel.fromMap(Map<String, dynamic> map) {
    return AiReviewClueMappingModel(
      questionPhrase: AiReviewModel._stringFrom(
        map['questionPhrase'] ?? map['question_phrase'],
      ),
      passageEvidence: AiReviewModel._stringFrom(
        map['passageEvidence'] ?? map['passage_evidence'],
      ),
      explanation: AiReviewModel._stringFrom(map['explanation']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'questionPhrase': questionPhrase,
      'passageEvidence': passageEvidence,
      'explanation': explanation,
    };
  }
}

class AiReviewErrorLabelModel {
  const AiReviewErrorLabelModel({this.id = '', this.name = ''});

  final String id;
  final String name;

  factory AiReviewErrorLabelModel.fromMap(Map<String, dynamic> map) {
    return AiReviewErrorLabelModel(
      id: AiReviewModel._stringFrom(map['id']),
      name: AiReviewModel._stringFrom(map['name']),
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}
