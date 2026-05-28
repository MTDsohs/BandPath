class PublishingRecordModel {
  const PublishingRecordModel({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.targetStatus,
    this.previousStatus = '',
    this.validationStatus = '',
    this.actorId = '',
    this.actorEmail = '',
    this.note = '',
    this.createdAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String action;
  final String targetStatus;
  final String previousStatus;
  final String validationStatus;
  final String actorId;
  final String actorEmail;
  final String note;
  final DateTime? createdAt;

  factory PublishingRecordModel.fromMap(Map<String, dynamic> map) {
    return PublishingRecordModel(
      id: map['id'] as String? ?? '',
      entityType: map['entity_type'] as String? ?? '',
      entityId: map['entity_id'] as String? ?? '',
      action: map['action'] as String? ?? '',
      targetStatus: map['target_status'] as String? ?? '',
      previousStatus: map['previous_status'] as String? ?? '',
      validationStatus: map['validation_status'] as String? ?? '',
      actorId: map['actor_id'] as String? ?? '',
      actorEmail: map['actor_email'] as String? ?? '',
      note: map['note'] as String? ?? '',
      createdAt: _dateTimeFrom(map['created_at'] ?? map['createdAt']),
    );
  }

  factory PublishingRecordModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return PublishingRecordModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'action': action,
      'target_status': targetStatus,
      'previous_status': previousStatus,
      'validation_status': validationStatus,
      'actor_id': actorId,
      'actor_email': actorEmail,
      'note': note,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  PublishingRecordModel copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? action,
    String? targetStatus,
    String? previousStatus,
    String? validationStatus,
    String? actorId,
    String? actorEmail,
    String? note,
    DateTime? createdAt,
  }) {
    return PublishingRecordModel(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      targetStatus: targetStatus ?? this.targetStatus,
      previousStatus: previousStatus ?? this.previousStatus,
      validationStatus: validationStatus ?? this.validationStatus,
      actorId: actorId ?? this.actorId,
      actorEmail: actorEmail ?? this.actorEmail,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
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
