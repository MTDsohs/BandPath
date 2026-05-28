class ActivityLogModel {
  const ActivityLogModel({
    required this.id,
    required this.actorId,
    required this.actorEmail,
    required this.action,
    required this.entityType,
    required this.entityId,
    this.message = '',
    this.metadata = const {},
    this.createdAt,
  });

  final String id;
  final String actorId;
  final String actorEmail;
  final String action;
  final String entityType;
  final String entityId;
  final String message;
  final Map<String, dynamic> metadata;
  final DateTime? createdAt;

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    return ActivityLogModel(
      id: map['id'] as String? ?? '',
      actorId: map['actor_id'] as String? ?? map['adminUid'] as String? ?? '',
      actorEmail: map['actor_email'] as String? ?? '',
      action: map['action'] as String? ?? '',
      entityType:
          map['entity_type'] as String? ??
          map['targetCollection'] as String? ??
          '',
      entityId: map['entity_id'] as String? ?? map['targetId'] as String? ?? '',
      message: map['message'] as String? ?? map['action'] as String? ?? '',
      metadata: _mapFrom(map['metadata']),
      createdAt: _dateTimeFrom(map['created_at'] ?? map['createdAt']),
    );
  }

  factory ActivityLogModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return ActivityLogModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'actor_id': actorId,
      'actor_email': actorEmail,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
      'message': message,
      'metadata': metadata,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  ActivityLogModel copyWith({
    String? id,
    String? actorId,
    String? actorEmail,
    String? action,
    String? entityType,
    String? entityId,
    String? message,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return ActivityLogModel(
      id: id ?? this.id,
      actorId: actorId ?? this.actorId,
      actorEmail: actorEmail ?? this.actorEmail,
      action: action ?? this.action,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      message: message ?? this.message,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static Map<String, dynamic> _mapFrom(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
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
