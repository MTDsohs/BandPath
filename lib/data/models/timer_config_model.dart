import '../../core/constants/content_status.dart';

class TimerModes {
  TimerModes._();

  static const String countdown = 'countdown';
  static const String countup = 'countup';
  static const String sectioned = 'sectioned';

  static const List<String> values = [countdown, countup, sectioned];
}

class TimerConfigModel {
  const TimerConfigModel({
    required this.id,
    required this.name,
    this.durationMinutes = 0,
    this.durationSeconds = 0,
    this.mode = TimerModes.countdown,
    this.isActive = true,
    this.status = ContentStatus.draft,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final int durationMinutes;
  final int durationSeconds;
  final String mode;
  final bool isActive;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory TimerConfigModel.fromMap(Map<String, dynamic> map) {
    return TimerConfigModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      durationMinutes: _intFrom(
        map['durationMinutes'] ?? map['duration_minutes'],
      ),
      durationSeconds: _intFrom(
        map['durationSeconds'] ?? map['duration_seconds'],
      ),
      mode: _modeFrom(map['mode']),
      isActive: map['isActive'] as bool? ?? map['is_active'] as bool? ?? true,
      status: _statusFrom(map['status']),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory TimerConfigModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return TimerConfigModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'duration_minutes': durationMinutes,
      'duration_seconds': durationSeconds,
      'mode': mode,
      'is_active': isActive,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  int get totalSeconds => durationMinutes * 60 + durationSeconds;

  TimerConfigModel copyWith({
    String? id,
    String? name,
    int? durationMinutes,
    int? durationSeconds,
    String? mode,
    bool? isActive,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TimerConfigModel(
      id: id ?? this.id,
      name: name ?? this.name,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      mode: mode ?? this.mode,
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

  static String _modeFrom(Object? value) {
    final mode = value is String ? value.trim().toLowerCase() : null;
    if (TimerModes.values.contains(mode)) return mode!;
    return TimerModes.countdown;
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
