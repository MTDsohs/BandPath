import '../../core/constants/content_status.dart';

class LessonResourceType {
  LessonResourceType._();

  static const String strategy = 'strategy';
  static const String trap = 'trap';
  static const String workedExample = 'worked_example';

  static const List<String> values = [strategy, trap, workedExample];
}

class LessonResourceModel {
  const LessonResourceModel({
    required this.id,
    required this.taskTypeId,
    required this.type,
    required this.title,
    this.lessonId = '',
    this.content = '',
    this.exampleQuestion = '',
    this.explanation = '',
    this.correctAnswer = '',
    this.orderIndex = 0,
    this.status = ContentStatus.draft,
    this.validationStatus,
    this.createdAt,
    this.updatedAt,
    this.imageBase64,
  });

  final String id;
  final String lessonId;
  final String taskTypeId;
  final String type;
  final String title;
  final String content;
  final String exampleQuestion;
  final String explanation;
  final String correctAnswer;
  final int orderIndex;
  final String status;
  final String? validationStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? imageBase64;

  factory LessonResourceModel.fromMap(Map<String, dynamic> map) {
    return LessonResourceModel(
      id: map['id'] as String? ?? '',
      lessonId: map['lessonId'] as String? ?? map['lesson_id'] as String? ?? '',
      taskTypeId:
          map['taskTypeId'] as String? ?? map['task_type_id'] as String? ?? '',
      type: _typeFrom(map['type']),
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      exampleQuestion:
          map['exampleQuestion'] as String? ??
          map['example_question'] as String? ??
          map['question'] as String? ??
          '',
      explanation: map['explanation'] as String? ?? '',
      correctAnswer:
          map['correctAnswer'] as String? ??
          map['correct_answer'] as String? ??
          '',
      orderIndex: _intFrom(map['orderIndex'] ?? map['order_index']),
      status: _statusFrom(map['status']),
      validationStatus:
          map['validationStatus'] as String? ??
          map['validation_status'] as String?,
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
      imageBase64:
          map['imageBase64'] as String? ?? map['image_base64'] as String?,
    );
  }

  factory LessonResourceModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return LessonResourceModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'task_type_id': taskTypeId,
      'type': type,
      'title': title,
      'content': content,
      'example_question': exampleQuestion,
      'explanation': explanation,
      'correct_answer': correctAnswer,
      'order_index': orderIndex,
      'status': status,
      'validation_status': validationStatus,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'image_base64': imageBase64,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  LessonResourceModel copyWith({
    String? id,
    String? lessonId,
    String? taskTypeId,
    String? type,
    String? title,
    String? content,
    String? exampleQuestion,
    String? explanation,
    String? correctAnswer,
    int? orderIndex,
    String? status,
    String? validationStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imageBase64,
  }) {
    return LessonResourceModel(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      taskTypeId: taskTypeId ?? this.taskTypeId,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      exampleQuestion: exampleQuestion ?? this.exampleQuestion,
      explanation: explanation ?? this.explanation,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      orderIndex: orderIndex ?? this.orderIndex,
      status: status ?? this.status,
      validationStatus: validationStatus ?? this.validationStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageBase64: imageBase64 ?? this.imageBase64,
    );
  }

  static int _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _typeFrom(Object? value) {
    final type = value is String ? value.trim().toLowerCase() : null;
    if (LessonResourceType.values.contains(type)) return type!;
    return LessonResourceType.strategy;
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
