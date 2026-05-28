import '../../core/constants/content_status.dart';

class TaskTypeModel {
  const TaskTypeModel({
    required this.id,
    required this.title,
    required this.skill,
    required this.level,
    this.description = '',
    this.lessonCount = 0,
    this.mastery = 0,
    this.status = ContentStatus.draft,
    this.validationStatus,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String skill;
  final String level;
  final String description;
  final int lessonCount;
  final double mastery;
  final String status;
  final String? validationStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory TaskTypeModel.fromMap(Map<String, dynamic> map) {
    return TaskTypeModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      skill: map['skill'] as String? ?? '',
      level: map['level'] as String? ?? '',
      description: map['description'] as String? ?? '',
      lessonCount: _intFrom(map['lessonCount'] ?? map['lesson_count']),
      mastery: _normalizedMastery(map['mastery']),
      status: _statusFrom(map['status']),
      validationStatus:
          map['validationStatus'] as String? ??
          map['validation_status'] as String?,
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory TaskTypeModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return TaskTypeModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'skill': skill,
      'level': level,
      'description': description,
      'lesson_count': lessonCount,
      'mastery': _normalizedMastery(mastery),
      'status': status,
      'validation_status': validationStatus,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  TaskTypeModel copyWith({
    String? id,
    String? title,
    String? skill,
    String? level,
    String? description,
    int? lessonCount,
    double? mastery,
    String? status,
    String? validationStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskTypeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      skill: skill ?? this.skill,
      level: level ?? this.level,
      description: description ?? this.description,
      lessonCount: lessonCount ?? this.lessonCount,
      mastery: mastery ?? this.mastery,
      status: status ?? this.status,
      validationStatus: validationStatus ?? this.validationStatus,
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

  static double _doubleFrom(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static double _normalizedMastery(Object? value) {
    final parsed = _doubleFrom(value);
    if (parsed.isNaN || parsed.isInfinite) return 0;
    final normalized = parsed > 1 ? parsed / 100 : parsed;
    return normalized.clamp(0.0, 1.0).toDouble();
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
