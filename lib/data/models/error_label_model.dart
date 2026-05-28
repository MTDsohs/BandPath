import '../../core/constants/content_status.dart';

class ErrorLabelModel {
  const ErrorLabelModel({
    required this.id,
    required this.name,
    this.description = '',
    this.skill = '',
    this.questionType = '',
    this.severity = '',
    this.isActive = true,
    this.status = ContentStatus.published,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String skill;
  final String questionType;
  final String severity;
  final bool isActive;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ErrorLabelModel.fromMap(Map<String, dynamic> map) {
    return ErrorLabelModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      skill: map['skill'] as String? ?? '',
      questionType:
          map['questionType'] as String? ??
          map['question_type'] as String? ??
          '',
      severity: map['severity'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? map['is_active'] as bool? ?? true,
      status: _statusFrom(map['status']),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory ErrorLabelModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return ErrorLabelModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'skill': skill,
      'question_type': questionType,
      'severity': severity,
      'is_active': isActive,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  ErrorLabelModel copyWith({
    String? id,
    String? name,
    String? description,
    String? skill,
    String? questionType,
    String? severity,
    bool? isActive,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ErrorLabelModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      skill: skill ?? this.skill,
      questionType: questionType ?? this.questionType,
      severity: severity ?? this.severity,
      isActive: isActive ?? this.isActive,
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
