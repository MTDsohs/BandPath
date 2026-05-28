import '../../core/constants/content_status.dart';

class PracticeSetModes {
  PracticeSetModes._();

  static const String guided = 'guided';
  static const String timed = 'timed';
  static const String exam = 'exam';
  static const String legacyUntimed = 'untimed';

  static const List<String> values = [guided, timed, exam];

  static bool requiresTimer(String value) => value == timed || value == exam;

  static String normalize(Object? value) {
    final mode = value is String ? value.trim().toLowerCase() : '';
    if (mode == legacyUntimed) return guided;
    if (values.contains(mode)) return mode;
    return guided;
  }
}

class PracticeSetTypes {
  PracticeSetTypes._();

  static const String miniDrill = 'mini_drill';
  static const String partPractice = 'part_practice';
  static const String fullTest = 'full_test';

  static const List<String> values = [miniDrill, partPractice, fullTest];

  static String normalize(Object? value) {
    final type = value is String ? value.trim().toLowerCase() : '';
    if (values.contains(type)) return type;
    if (type == 'drill') return miniDrill;
    if (type == 'exam') return fullTest;
    if (type == 'practice' || type == 'guided') return partPractice;
    return partPractice;
  }
}

class PracticeSetParts {
  PracticeSetParts._();

  static const String passage1 = 'passage_1';
  static const String passage2 = 'passage_2';
  static const String passage3 = 'passage_3';
  static const String part1 = 'part_1';
  static const String part2 = 'part_2';
  static const String part3 = 'part_3';
  static const String part4 = 'part_4';

  static const List<String> reading = [passage1, passage2, passage3];
  static const List<String> listening = [part1, part2, part3, part4];
  static const List<String> values = [...reading, ...listening];

  static String normalize(Object? value) {
    final part = value is String ? value.trim().toLowerCase() : '';
    if (values.contains(part)) return part;
    return '';
  }
}

class PracticeSetModel {
  const PracticeSetModel({
    required this.id,
    required this.title,
    required this.skill,
    required this.setType,
    this.taskTypeId = '',
    this.part = '',
    this.description = '',
    this.status = ContentStatus.draft,
    this.modeDefault = PracticeSetModes.guided,
    this.timerConfigId = '',
    this.durationSeconds = 0,
    this.questionCount = 0,
    this.imageBase64,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String skill;
  final String setType;
  final String taskTypeId;
  final String part;
  final String description;
  final String status;
  final String modeDefault;
  final String timerConfigId;
  final int durationSeconds;
  final int questionCount;
  final String? imageBase64;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PracticeSetModel.fromMap(Map<String, dynamic> map) {
    return PracticeSetModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      skill: map['skill'] as String? ?? '',
      setType: PracticeSetTypes.normalize(map['setType'] ?? map['set_type']),
      taskTypeId:
          map['taskTypeId'] as String? ?? map['task_type_id'] as String? ?? '',
      part: PracticeSetParts.normalize(map['part']),
      description: map['description'] as String? ?? '',
      status: _statusFrom(map['status']),
      modeDefault: PracticeSetModes.normalize(
        map['modeDefault'] ?? map['mode_default'],
      ),
      timerConfigId:
          map['timerConfigId'] as String? ??
          map['timer_config_id'] as String? ??
          '',
      durationSeconds: _intFrom(
        map['durationSeconds'] ?? map['duration_seconds'],
      ),
      questionCount: _intFrom(map['questionCount'] ?? map['question_count']),
      imageBase64:
          map['imageBase64'] as String? ?? map['image_base64'] as String?,
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory PracticeSetModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return PracticeSetModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'skill': skill,
      'set_type': PracticeSetTypes.normalize(setType),
      'task_type_id': taskTypeId,
      'part': part.trim().isEmpty ? null : part,
      'description': description,
      'status': status,
      'mode_default': PracticeSetModes.normalize(modeDefault),
      'timer_config_id': timerConfigId,
      'duration_seconds': durationSeconds,
      'question_count': questionCount,
      'image_base64': imageBase64,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  PracticeSetModel copyWith({
    String? id,
    String? title,
    String? skill,
    String? setType,
    String? taskTypeId,
    String? part,
    String? description,
    String? status,
    String? modeDefault,
    String? timerConfigId,
    int? durationSeconds,
    int? questionCount,
    String? imageBase64,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PracticeSetModel(
      id: id ?? this.id,
      title: title ?? this.title,
      skill: skill ?? this.skill,
      setType: setType ?? this.setType,
      taskTypeId: taskTypeId ?? this.taskTypeId,
      part: part ?? this.part,
      description: description ?? this.description,
      status: status ?? this.status,
      modeDefault: modeDefault ?? this.modeDefault,
      timerConfigId: timerConfigId ?? this.timerConfigId,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      questionCount: questionCount ?? this.questionCount,
      imageBase64: imageBase64 ?? this.imageBase64,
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
