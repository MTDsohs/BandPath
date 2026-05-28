class PracticeSetQuestionLinkModel {
  const PracticeSetQuestionLinkModel({
    required this.id,
    required this.practiceSetId,
    required this.questionId,
    required this.orderIndex,
    this.questionText = '',
    this.skill = '',
    this.taskTypeId = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String practiceSetId;
  final String questionId;
  final int orderIndex;
  final String questionText;
  final String skill;
  final String taskTypeId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PracticeSetQuestionLinkModel.fromMap(Map<String, dynamic> map) {
    return PracticeSetQuestionLinkModel(
      id: map['id'] as String? ?? '',
      practiceSetId:
          map['practiceSetId'] as String? ??
          map['practice_set_id'] as String? ??
          '',
      questionId:
          map['questionId'] as String? ?? map['question_id'] as String? ?? '',
      orderIndex: _intFrom(map['orderIndex'] ?? map['order_index']),
      questionText:
          map['questionText'] as String? ??
          map['question_text'] as String? ??
          '',
      skill: map['skill'] as String? ?? '',
      taskTypeId:
          map['taskTypeId'] as String? ?? map['task_type_id'] as String? ?? '',
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory PracticeSetQuestionLinkModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return PracticeSetQuestionLinkModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'practice_set_id': practiceSetId,
      'question_id': questionId,
      'order_index': orderIndex,
      'question_text': questionText,
      'skill': skill,
      'task_type_id': taskTypeId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  PracticeSetQuestionLinkModel copyWith({
    String? id,
    String? practiceSetId,
    String? questionId,
    int? orderIndex,
    String? questionText,
    String? skill,
    String? taskTypeId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PracticeSetQuestionLinkModel(
      id: id ?? this.id,
      practiceSetId: practiceSetId ?? this.practiceSetId,
      questionId: questionId ?? this.questionId,
      orderIndex: orderIndex ?? this.orderIndex,
      questionText: questionText ?? this.questionText,
      skill: skill ?? this.skill,
      taskTypeId: taskTypeId ?? this.taskTypeId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static int _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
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
