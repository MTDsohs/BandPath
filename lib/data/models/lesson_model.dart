import '../../core/constants/content_status.dart';

class LessonModel {
  const LessonModel({
    required this.id,
    required this.taskTypeId,
    this.exerciseId,
    required this.title,
    this.subtitle = '',
    required this.durationLabel,
    required this.objective,
    this.durationMinutes,
    this.orderIndex = 0,
    this.status = ContentStatus.draft,
    this.validationStatus,
    this.createdAt,
    this.updatedAt,
    this.progress = 0,
    this.completed = false,
  });

  final String id;
  final String taskTypeId;
  final String? exerciseId;
  final String title;
  final String subtitle;
  final String durationLabel;
  final String objective;
  final int? durationMinutes;
  final int orderIndex;
  final String status;
  final String? validationStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double progress;
  final bool completed;

  factory LessonModel.fromMap(Map<String, dynamic> map) {
    final durationMinutes = _intNullableFrom(
      map['durationMinutes'] ?? map['duration_minutes'],
    );

    return LessonModel(
      id: map['id'] as String? ?? '',
      taskTypeId:
          map['taskTypeId'] as String? ?? map['task_type_id'] as String? ?? '',
      exerciseId: map['exerciseId'] as String? ?? map['exercise_id'] as String?,
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      durationLabel:
          map['durationLabel'] as String? ??
          map['duration_label'] as String? ??
          (durationMinutes == null ? '' : '$durationMinutes min'),
      objective: map['objective'] as String? ?? '',
      durationMinutes: durationMinutes,
      orderIndex: _intFrom(map['orderIndex'] ?? map['order_index']),
      status: _statusFrom(map['status']),
      validationStatus:
          map['validationStatus'] as String? ??
          map['validation_status'] as String?,
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
      progress: _doubleFrom(map['progress']),
      completed: map['completed'] as bool? ?? false,
    );
  }

  factory LessonModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return LessonModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'task_type_id': taskTypeId,
      'exercise_id': exerciseId,
      'title': title,
      'subtitle': subtitle,
      'duration_label': durationLabel,
      'objective': objective,
      'duration_minutes': durationMinutes,
      'order_index': orderIndex,
      'status': status,
      'validation_status': validationStatus,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'progress': progress,
      'completed': completed,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  LessonModel copyWith({
    String? id,
    String? taskTypeId,
    String? exerciseId,
    String? title,
    String? subtitle,
    String? durationLabel,
    String? objective,
    int? durationMinutes,
    int? orderIndex,
    String? status,
    String? validationStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? progress,
    bool? completed,
  }) {
    return LessonModel(
      id: id ?? this.id,
      taskTypeId: taskTypeId ?? this.taskTypeId,
      exerciseId: exerciseId ?? this.exerciseId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      durationLabel: durationLabel ?? this.durationLabel,
      objective: objective ?? this.objective,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      orderIndex: orderIndex ?? this.orderIndex,
      status: status ?? this.status,
      validationStatus: validationStatus ?? this.validationStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      progress: progress ?? this.progress,
      completed: completed ?? this.completed,
    );
  }

  static int _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _intNullableFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double _doubleFrom(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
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
