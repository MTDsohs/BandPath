import '../../core/constants/content_status.dart';

class PracticePassageModel {
  const PracticePassageModel({
    required this.id,
    required this.practiceSetId,
    required this.title,
    this.passageText = '',
    this.paragraphs = const [],
    this.status = ContentStatus.draft,
    this.validationStatus,
    this.orderIndex = 0,
    this.imageBase64,
    this.imageMimeType,
    this.imageFileName,
    this.imageSizeBytes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String practiceSetId;
  final String title;
  final String passageText;
  final List<String> paragraphs;
  final String status;
  final String? validationStatus;
  final int orderIndex;
  final String? imageBase64;
  final String? imageMimeType;
  final String? imageFileName;
  final int? imageSizeBytes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PracticePassageModel.fromMap(Map<String, dynamic> map) {
    return PracticePassageModel(
      id: map['id'] as String? ?? '',
      practiceSetId:
          map['practiceSetId'] as String? ??
          map['practice_set_id'] as String? ??
          '',
      title: map['title'] as String? ?? '',
      passageText:
          map['passageText'] as String? ?? map['passage_text'] as String? ?? '',
      paragraphs: _stringListFrom(map['paragraphs']),
      status: _statusFrom(map['status']),
      validationStatus:
          map['validationStatus'] as String? ??
          map['validation_status'] as String?,
      orderIndex: _intFrom(map['orderIndex'] ?? map['order_index']),
      imageBase64:
          map['imageBase64'] as String? ?? map['image_base64'] as String?,
      imageMimeType:
          map['imageMimeType'] as String? ?? map['image_mime_type'] as String?,
      imageFileName:
          map['imageFileName'] as String? ?? map['image_file_name'] as String?,
      imageSizeBytes: _nullableIntFrom(
        map['imageSizeBytes'] ?? map['image_size_bytes'],
      ),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory PracticePassageModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return PracticePassageModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'practice_set_id': practiceSetId,
      'title': title,
      'passage_text': passageText,
      'paragraphs': paragraphs,
      'status': status,
      'validation_status': validationStatus,
      'order_index': orderIndex,
      'image_base64': imageBase64,
      'image_mime_type': imageMimeType,
      'image_file_name': imageFileName,
      'image_size_bytes': imageSizeBytes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  PracticePassageModel copyWith({
    String? id,
    String? practiceSetId,
    String? title,
    String? passageText,
    List<String>? paragraphs,
    String? status,
    String? validationStatus,
    int? orderIndex,
    String? imageBase64,
    String? imageMimeType,
    String? imageFileName,
    int? imageSizeBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PracticePassageModel(
      id: id ?? this.id,
      practiceSetId: practiceSetId ?? this.practiceSetId,
      title: title ?? this.title,
      passageText: passageText ?? this.passageText,
      paragraphs: paragraphs ?? this.paragraphs,
      status: status ?? this.status,
      validationStatus: validationStatus ?? this.validationStatus,
      orderIndex: orderIndex ?? this.orderIndex,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageMimeType: imageMimeType ?? this.imageMimeType,
      imageFileName: imageFileName ?? this.imageFileName,
      imageSizeBytes: imageSizeBytes ?? this.imageSizeBytes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static List<String> _stringListFrom(Object? value) {
    if (value is Iterable) {
      return value
          .whereType<Object>()
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return value
          .split('\n')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static int _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _nullableIntFrom(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value);
    return null;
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
