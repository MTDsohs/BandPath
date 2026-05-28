class QaIssueModel {
  const QaIssueModel({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.title,
    this.description = '',
    this.status = QaIssueStatus.open,
    this.severity = QaIssueSeverity.medium,
    this.validationStatus = '',
    this.createdBy = '',
    this.resolvedBy = '',
    this.createdAt,
    this.updatedAt,
    this.resolvedAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String title;
  final String description;
  final String status;
  final String severity;
  final String validationStatus;
  final String createdBy;
  final String resolvedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;

  factory QaIssueModel.fromMap(Map<String, dynamic> map) {
    return QaIssueModel(
      id: map['id'] as String? ?? '',
      entityType: map['entity_type'] as String? ?? '',
      entityId: map['entity_id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      status: _statusFrom(map['status']),
      severity: _severityFrom(map['severity']),
      validationStatus: map['validation_status'] as String? ?? '',
      createdBy: map['created_by'] as String? ?? '',
      resolvedBy: map['resolved_by'] as String? ?? '',
      createdAt: _dateTimeFrom(map['created_at'] ?? map['createdAt']),
      updatedAt: _dateTimeFrom(map['updated_at'] ?? map['updatedAt']),
      resolvedAt: _dateTimeFrom(map['resolved_at'] ?? map['resolvedAt']),
    );
  }

  factory QaIssueModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return QaIssueModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'title': title,
      'description': description,
      'status': status,
      'severity': severity,
      'validation_status': validationStatus,
      'created_by': createdBy,
      'resolved_by': resolvedBy,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  QaIssueModel copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? title,
    String? description,
    String? status,
    String? severity,
    String? validationStatus,
    String? createdBy,
    String? resolvedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
  }) {
    return QaIssueModel(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      validationStatus: validationStatus ?? this.validationStatus,
      createdBy: createdBy ?? this.createdBy,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  static String _statusFrom(Object? value) {
    final status = value is String ? value.trim().toLowerCase() : '';
    if (QaIssueStatus.values.contains(status)) return status;
    return QaIssueStatus.open;
  }

  static String _severityFrom(Object? value) {
    final severity = value is String ? value.trim().toLowerCase() : '';
    if (QaIssueSeverity.values.contains(severity)) return severity;
    return QaIssueSeverity.medium;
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

class QaIssueStatus {
  QaIssueStatus._();

  static const String open = 'open';
  static const String resolved = 'resolved';
  static const String ignored = 'ignored';
  static const String archived = 'archived';

  static const List<String> values = [open, resolved, ignored, archived];
}

class QaIssueSeverity {
  QaIssueSeverity._();

  static const String low = 'low';
  static const String medium = 'medium';
  static const String high = 'high';
  static const String critical = 'critical';

  static const List<String> values = [low, medium, high, critical];
}
