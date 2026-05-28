import '../../core/constants/content_status.dart';

class ReviewTemplateModel {
  const ReviewTemplateModel({
    required this.id,
    required this.title,
    this.skill = '',
    this.questionType = '',
    this.prompt = '',
    this.rubric = '',
    this.feedbackFormat = '',
    this.status = ContentStatus.published,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String skill;
  final String questionType;
  final String prompt;
  final String rubric;
  final String feedbackFormat;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ReviewTemplateModel.fromMap(Map<String, dynamic> map) {
    return ReviewTemplateModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      skill: map['skill'] as String? ?? '',
      questionType:
          map['questionType'] as String? ??
          map['question_type'] as String? ??
          '',
      prompt: map['prompt'] as String? ?? '',
      rubric: map['rubric'] as String? ?? '',
      feedbackFormat:
          map['feedbackFormat'] as String? ??
          map['feedback_format'] as String? ??
          '',
      status: _statusFrom(map['status']),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory ReviewTemplateModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return ReviewTemplateModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'skill': skill,
      'question_type': questionType,
      'prompt': prompt,
      'rubric': rubric,
      'feedback_format': feedbackFormat,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  ReviewTemplateModel copyWith({
    String? id,
    String? title,
    String? skill,
    String? questionType,
    String? prompt,
    String? rubric,
    String? feedbackFormat,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewTemplateModel(
      id: id ?? this.id,
      title: title ?? this.title,
      skill: skill ?? this.skill,
      questionType: questionType ?? this.questionType,
      prompt: prompt ?? this.prompt,
      rubric: rubric ?? this.rubric,
      feedbackFormat: feedbackFormat ?? this.feedbackFormat,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static String _statusFrom(Object? value) {
    final status = value is String ? value.trim().toLowerCase() : null;
    if (ContentStatus.values.contains(status)) return status!;
    return ContentStatus.published;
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
