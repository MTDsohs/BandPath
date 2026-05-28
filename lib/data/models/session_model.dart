class SessionModel {
  const SessionModel({
    required this.id,
    required this.uid,
    required this.skill,
    required this.mode,
    required this.status,
    this.title = '',
    this.setType = '',
    this.practiceSetId = '',
    this.taskTypeId = '',
    this.scope = '',
    this.part = '',
    this.score,
    this.accuracy,
    this.timeSpentSeconds,
    this.totalQuestions,
    this.correctCount,
    this.answeredCount,
    this.startedAt,
    this.completedAt,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String skill;
  final String mode;
  final String status;
  final String title;
  final String setType;
  final String practiceSetId;
  final String taskTypeId;
  final String scope;
  final String part;
  final num? score;
  final num? accuracy;
  final int? timeSpentSeconds;
  final int? totalQuestions;
  final int? correctCount;
  final int? answeredCount;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? updatedAt;

  factory SessionModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return SessionModel.fromMap({...data, 'id': id});
  }

  factory SessionModel.fromMap(Map<String, dynamic> map) {
    return SessionModel(
      id: _stringFrom(map['id']),
      uid: _stringFrom(map['uid'] ?? map['user_id'] ?? map['userId']),
      skill: _stringFrom(map['skill']),
      mode: _stringFrom(map['mode']),
      status: _stringFrom(map['status']),
      title: _stringFrom(map['title']),
      setType: _stringFrom(map['set_type'] ?? map['setType']),
      practiceSetId: _stringFrom(
        map['practice_set_id'] ?? map['practiceSetId'],
      ),
      taskTypeId: _stringFrom(map['task_type_id'] ?? map['taskTypeId']),
      scope: _stringFrom(map['scope']),
      part: _stringFrom(map['part']),
      score: _numFrom(map['score']),
      accuracy: _numFrom(map['accuracy']),
      timeSpentSeconds: _intFrom(
        map['time_spent_seconds'] ??
            map['timeSpentSeconds'] ??
            map['timeSpent'],
      ),
      totalQuestions: _intFrom(
        map['total_questions'] ??
            map['totalQuestions'] ??
            map['question_count'],
      ),
      correctCount: _intFrom(map['correct_count'] ?? map['correctCount']),
      answeredCount: _intFrom(map['answered_count'] ?? map['answeredCount']),
      startedAt: _dateTimeFrom(map['started_at'] ?? map['startedAt']),
      completedAt: _dateTimeFrom(map['completed_at'] ?? map['completedAt']),
      updatedAt: _dateTimeFrom(map['updated_at'] ?? map['updatedAt']),
    );
  }

  DateTime? get sortDate => completedAt ?? updatedAt ?? startedAt;

  String get displayTitle {
    final value = title.trim();
    return value.isEmpty ? 'Practice session' : value;
  }

  String get normalizedSetType {
    final value = setType.trim().toLowerCase();
    if (value == 'minidrill') return 'mini_drill';
    if (value == 'drill') return 'mini_drill';
    if (value == 'partpractice') return 'part_practice';
    if (value == 'practice' || value == 'guided') return 'part_practice';
    if (value == 'fulltest') return 'full_test';
    if (value == 'exam') return 'full_test';
    return value;
  }

  bool get isCompleted => status.trim().toLowerCase() == 'completed';

  bool get isMiniDrill {
    if (normalizedSetType == 'mini_drill') return true;
    return normalizedSetType.isEmpty && scope.trim().toLowerCase() == 'learn';
  }

  double? get normalizedAccuracy {
    final directAccuracy = _normalizedAccuracyValue(accuracy);
    if (directAccuracy != null) return directAccuracy;

    final correct = correctCount;
    final total = totalQuestions;
    if (correct == null || total == null || total <= 0) return null;
    return (correct / total).clamp(0.0, 1.0).toDouble();
  }

  static String _stringFrom(Object? value) => value?.toString() ?? '';

  static num? _numFrom(Object? value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }

  static int? _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _normalizedAccuracyValue(Object? value) {
    final parsed = _numFrom(value)?.toDouble();
    if (parsed == null || parsed.isNaN || parsed.isInfinite) return null;
    final normalized = parsed > 1 ? parsed / 100 : parsed;
    return normalized.clamp(0.0, 1.0).toDouble();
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
