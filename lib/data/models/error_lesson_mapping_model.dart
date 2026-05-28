import '../../core/constants/content_status.dart';

class ErrorLessonMappingModel {
  const ErrorLessonMappingModel({
    required this.id,
    required this.errorLabelId,
    required this.lessonId,
    this.priority = 0,
    this.reason = '',
    this.isActive = true,
    this.status = ContentStatus.published,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String errorLabelId;
  final String lessonId;
  final int priority;
  final String reason;
  final bool isActive;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ErrorLessonMappingModel.fromMap(Map<String, dynamic> map) {
    return ErrorLessonMappingModel(
      id: map['id'] as String? ?? '',
      errorLabelId:
          map['errorLabelId'] as String? ??
          map['error_label_id'] as String? ??
          '',
      lessonId: map['lessonId'] as String? ?? map['lesson_id'] as String? ?? '',
      priority: _intFrom(map['priority']),
      reason: map['reason'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? map['is_active'] as bool? ?? true,
      status: _statusFrom(map['status']),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory ErrorLessonMappingModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return ErrorLessonMappingModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'error_label_id': errorLabelId,
      'lesson_id': lessonId,
      'priority': priority,
      'reason': reason,
      'is_active': isActive,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  ErrorLessonMappingModel copyWith({
    String? id,
    String? errorLabelId,
    String? lessonId,
    int? priority,
    String? reason,
    bool? isActive,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ErrorLessonMappingModel(
      id: id ?? this.id,
      errorLabelId: errorLabelId ?? this.errorLabelId,
      lessonId: lessonId ?? this.lessonId,
      priority: priority ?? this.priority,
      reason: reason ?? this.reason,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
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
