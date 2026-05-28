import '../../core/constants/content_status.dart';

class ListeningSectionModel {
  const ListeningSectionModel({
    required this.id,
    required this.practiceSetId,
    required this.title,
    this.transcript = '',
    this.durationSeconds = 0,
    this.audioAssetPath,
    this.audioMimeType,
    this.audioFileName,
    this.audioSizeBytes,
    this.audioDurationMs = 0,
    this.audioSource = '',
    this.hasLegacyAudioLocalPath = false,
    this.hasLegacyAudioBase64 = false,
    this.imageBase64,
    this.imageMimeType,
    this.imageFileName,
    this.imageSizeBytes,
    this.status = ContentStatus.draft,
    this.validationStatus,
    this.orderIndex = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String practiceSetId;
  final String title;
  final String transcript;
  final int durationSeconds;
  final String? audioAssetPath;
  final String? audioMimeType;
  final String? audioFileName;
  final int? audioSizeBytes;
  final int audioDurationMs;
  final String audioSource;
  final bool hasLegacyAudioLocalPath;
  final bool hasLegacyAudioBase64;
  final String? imageBase64;
  final String? imageMimeType;
  final String? imageFileName;
  final int? imageSizeBytes;
  final String status;
  final String? validationStatus;
  final int orderIndex;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ListeningSectionModel.fromMap(Map<String, dynamic> map) {
    return ListeningSectionModel(
      id: map['id'] as String? ?? '',
      practiceSetId:
          map['practiceSetId'] as String? ??
          map['practice_set_id'] as String? ??
          '',
      title: map['title'] as String? ?? '',
      transcript: map['transcript'] as String? ?? '',
      durationSeconds: _intFrom(
        map['durationSeconds'] ?? map['duration_seconds'],
      ),
      audioAssetPath:
          map['audioAssetPath'] as String? ??
          map['audio_asset_path'] as String?,
      audioMimeType:
          map['audioMimeType'] as String? ?? map['audio_mime_type'] as String?,
      audioFileName:
          map['audioFileName'] as String? ?? map['audio_file_name'] as String?,
      audioSizeBytes: _nullableIntFrom(
        map['audioSizeBytes'] ?? map['audio_size_bytes'],
      ),
      audioDurationMs: _intFrom(
        map['audioDurationMs'] ?? map['audio_duration_ms'],
      ),
      audioSource:
          map['audioSource'] as String? ?? map['audio_source'] as String? ?? '',
      hasLegacyAudioLocalPath:
          _hasNoAssetPath(map) &&
          (_hasNonEmptyString(map['audioLocalPath']) ||
              _hasNonEmptyString(map['audio_local_path'])),
      hasLegacyAudioBase64:
          _hasNoAssetPath(map) &&
          (_hasNonEmptyString(map['audioBase64']) ||
              _hasNonEmptyString(map['audio_base64'])),
      imageBase64:
          map['imageBase64'] as String? ?? map['image_base64'] as String?,
      imageMimeType:
          map['imageMimeType'] as String? ?? map['image_mime_type'] as String?,
      imageFileName:
          map['imageFileName'] as String? ?? map['image_file_name'] as String?,
      imageSizeBytes: _nullableIntFrom(
        map['imageSizeBytes'] ?? map['image_size_bytes'],
      ),
      status: _statusFrom(map['status']),
      validationStatus:
          map['validationStatus'] as String? ??
          map['validation_status'] as String?,
      orderIndex: _intFrom(map['orderIndex'] ?? map['order_index']),
      createdAt: _dateTimeFrom(map['createdAt'] ?? map['created_at']),
      updatedAt: _dateTimeFrom(map['updatedAt'] ?? map['updated_at']),
    );
  }

  factory ListeningSectionModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return ListeningSectionModel.fromMap({...data, 'id': id});
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'practice_set_id': practiceSetId,
      'title': title,
      'transcript': transcript,
      'duration_seconds': durationSeconds,
      'audio_asset_path': audioAssetPath,
      'audio_mime_type': audioMimeType,
      'audio_file_name': audioFileName,
      'audio_size_bytes': audioSizeBytes,
      'audio_duration_ms': audioDurationMs,
      'audio_source': audioSource,
      'image_base64': imageBase64,
      'image_mime_type': imageMimeType,
      'image_file_name': imageFileName,
      'image_size_bytes': imageSizeBytes,
      'status': status,
      'validation_status': validationStatus,
      'order_index': orderIndex,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  ListeningSectionModel copyWith({
    String? id,
    String? practiceSetId,
    String? title,
    String? transcript,
    int? durationSeconds,
    String? audioAssetPath,
    String? audioMimeType,
    String? audioFileName,
    int? audioSizeBytes,
    int? audioDurationMs,
    String? audioSource,
    bool? hasLegacyAudioLocalPath,
    bool? hasLegacyAudioBase64,
    String? imageBase64,
    String? imageMimeType,
    String? imageFileName,
    int? imageSizeBytes,
    String? status,
    String? validationStatus,
    int? orderIndex,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ListeningSectionModel(
      id: id ?? this.id,
      practiceSetId: practiceSetId ?? this.practiceSetId,
      title: title ?? this.title,
      transcript: transcript ?? this.transcript,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      audioAssetPath: audioAssetPath ?? this.audioAssetPath,
      audioMimeType: audioMimeType ?? this.audioMimeType,
      audioFileName: audioFileName ?? this.audioFileName,
      audioSizeBytes: audioSizeBytes ?? this.audioSizeBytes,
      audioDurationMs: audioDurationMs ?? this.audioDurationMs,
      audioSource: audioSource ?? this.audioSource,
      hasLegacyAudioLocalPath:
          hasLegacyAudioLocalPath ?? this.hasLegacyAudioLocalPath,
      hasLegacyAudioBase64: hasLegacyAudioBase64 ?? this.hasLegacyAudioBase64,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageMimeType: imageMimeType ?? this.imageMimeType,
      imageFileName: imageFileName ?? this.imageFileName,
      imageSizeBytes: imageSizeBytes ?? this.imageSizeBytes,
      status: status ?? this.status,
      validationStatus: validationStatus ?? this.validationStatus,
      orderIndex: orderIndex ?? this.orderIndex,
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

  static bool _hasNoAssetPath(Map<String, dynamic> map) {
    return !_hasNonEmptyString(map['audioAssetPath']) &&
        !_hasNonEmptyString(map['audio_asset_path']);
  }

  static bool _hasNonEmptyString(Object? value) {
    return value is String && value.trim().isNotEmpty;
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
