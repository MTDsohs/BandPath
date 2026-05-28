import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/activity_log_model.dart';
import '../models/publishing_record_model.dart';
import '../services/firebase/firestore_service.dart';

class PublishingRepository {
  PublishingRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<PublishingRecordModel>> getPublishingRecords({
    String? entityType,
    String? action,
    int limit = 100,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.publishingRecords,
      filters: [
        if (_hasValue(entityType))
          FirestoreQueryFilter(field: 'entity_type', isEqualTo: entityType),
        if (_hasValue(action))
          FirestoreQueryFilter(field: 'action', isEqualTo: action),
      ],
      orderBy: const [FirestoreOrderBy('created_at', descending: true)],
      limit: limit,
    );
    return docs
        .map(
          (doc) =>
              PublishingRecordModel.fromFirestore(id: doc.id, data: doc.data),
        )
        .toList();
  }

  Future<void> createPublishingRecord(PublishingRecordModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'publishing_record');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.publishingRecords,
      id: id,
      data:
          model
              .copyWith(id: id, createdAt: model.createdAt ?? now)
              .toFirestore(),
    );
  }

  Future<void> publishEntity({
    required String entityType,
    required String entityId,
    String targetStatus = ContentStatus.published,
    String actorId = '',
    String actorEmail = '',
    String note = '',
  }) {
    return _changeEntityStatus(
      entityType: entityType,
      entityId: entityId,
      targetStatus: targetStatus,
      action: 'publish',
      actorId: actorId,
      actorEmail: actorEmail,
      note: note,
    );
  }

  Future<void> archiveEntity({
    required String entityType,
    required String entityId,
    String actorId = '',
    String actorEmail = '',
    String note = '',
  }) {
    return _changeEntityStatus(
      entityType: entityType,
      entityId: entityId,
      targetStatus: ContentStatus.archived,
      action: 'archive',
      actorId: actorId,
      actorEmail: actorEmail,
      note: note,
      skipValidation: true,
    );
  }

  Future<void> validateBeforePublish({
    required String entityType,
    required String entityId,
  }) async {
    final collection = _collectionForEntityType(entityType);
    final data = await _firestoreService.getDocument(
      collection: collection,
      id: entityId,
    );
    if (data == null) throw StateError('Entity not found.');
    _validateEntityBeforePublish(entityType, data);
  }

  Future<void> _changeEntityStatus({
    required String entityType,
    required String entityId,
    required String targetStatus,
    required String action,
    required String actorId,
    required String actorEmail,
    required String note,
    bool skipValidation = false,
  }) async {
    final collection = _collectionForEntityType(entityType);
    final data = await _firestoreService.getDocument(
      collection: collection,
      id: entityId,
    );
    if (data == null) throw StateError('Entity not found.');
    if (!skipValidation) {
      _validateEntityBeforePublish(entityType, data);
    }

    final now = DateTime.now();
    final nowText = now.toIso8601String();
    final recordId = 'publishing_record_${now.microsecondsSinceEpoch}';
    final logId = 'activity_log_${now.microsecondsSinceEpoch}';
    final previousStatus = data['status'] as String? ?? '';
    final validationStatus = data['validation_status'] as String? ?? '';

    await _firestoreService.commitBatch([
      FirestoreBatchOperation.update(
        collection: collection,
        id: entityId,
        data: {'status': targetStatus, 'updated_at': nowText},
      ),
      FirestoreBatchOperation.set(
        collection: FirestoreCollections.publishingRecords,
        id: recordId,
        data:
            PublishingRecordModel(
              id: recordId,
              entityType: entityType,
              entityId: entityId,
              action: action,
              targetStatus: targetStatus,
              previousStatus: previousStatus,
              validationStatus: validationStatus,
              actorId: actorId,
              actorEmail: actorEmail,
              note: note,
              createdAt: now,
            ).toFirestore(),
      ),
      FirestoreBatchOperation.set(
        collection: FirestoreCollections.activityLogs,
        id: logId,
        data:
            ActivityLogModel(
              id: logId,
              actorId: actorId,
              actorEmail: actorEmail,
              action: action,
              entityType: entityType,
              entityId: entityId,
              message: '$action $entityType/$entityId',
              metadata: {
                'previous_status': previousStatus,
                'target_status': targetStatus,
                'validation_status': validationStatus,
              },
              createdAt: now,
            ).toFirestore(),
      ),
    ]);
  }

  String _collectionForEntityType(String entityType) {
    switch (entityType.trim()) {
      case 'task_type':
      case 'task_types':
        return FirestoreCollections.taskTypes;
      case 'lesson':
      case 'lessons':
        return FirestoreCollections.lessons;
      case 'lesson_resource':
      case 'lesson_resources':
        return FirestoreCollections.lessonResources;
      case 'question':
      case 'question_bank':
        return FirestoreCollections.questionBank;
      case 'practice_set':
      case 'practice_sets':
        return FirestoreCollections.practiceSets;
      case 'practice_passage':
      case 'practice_passages':
        return FirestoreCollections.practicePassages;
      case 'listening_section':
      case 'listening_sections':
        return FirestoreCollections.listeningSections;
      case 'timer_config':
      case 'timer_configs':
        return FirestoreCollections.timerConfigs;
      default:
        throw ArgumentError('Unsupported entity type: $entityType');
    }
  }

  void _validateEntityBeforePublish(
    String entityType,
    Map<String, dynamic> data,
  ) {
    final validationStatus = _stringValue(data, const [
      'validation_status',
      'validationStatus',
    ]);
    if (validationStatus == 'failed') {
      throw StateError('Cannot publish entity with failed validation.');
    }

    switch (entityType.trim()) {
      case 'task_type':
      case 'task_types':
        _requireFields(data, const ['title', 'skill'], 'Task type');
        return;
      case 'lesson':
      case 'lessons':
        _requireFields(data, const ['task_type_id', 'objective'], 'Lesson');
        if (_intValue(data, const ['duration_minutes', 'durationMinutes']) <=
            0) {
          throw StateError('Lesson needs duration before publishing.');
        }
        return;
      case 'question':
      case 'question_bank':
        _validateQuestion(data);
        return;
      case 'practice_set':
      case 'practice_sets':
        if (_intValue(data, const ['question_count', 'questionCount']) <= 0) {
          throw StateError(
            'Practice set needs at least one question before publishing.',
          );
        }
        return;
      case 'practice_passage':
      case 'practice_passages':
        _validatePracticePassage(data);
        return;
      case 'listening_section':
      case 'listening_sections':
        _validateListeningSection(data);
        return;
      case 'lesson_resource':
      case 'lesson_resources':
      case 'timer_config':
      case 'timer_configs':
        return;
      default:
        throw ArgumentError('Unsupported entity type: $entityType');
    }
  }

  void _validateQuestion(Map<String, dynamic> data) {
    _requireFields(data, const ['text', 'explanation'], 'Question');
    if (_stringValue(data, const ['correct_answer', 'correctAnswer']).isEmpty) {
      throw StateError('Question needs a correct answer before publishing.');
    }
    final questionType = _stringValue(data, const [
      'question_type',
      'questionType',
    ]);
    if (_questionTypeRequiresOptions(questionType) &&
        _stringListValue(data['options']).isEmpty) {
      throw StateError('This question type needs at least one option.');
    }
  }

  void _validatePracticePassage(Map<String, dynamic> data) {
    final passageText = _stringValue(data, const [
      'passage_text',
      'passageText',
    ]);
    final paragraphs = _stringListValue(data['paragraphs']);
    if (passageText.isEmpty && paragraphs.isEmpty) {
      throw StateError('Reading passage needs text before publishing.');
    }
  }

  void _validateListeningSection(Map<String, dynamic> data) {
    if (_stringValue(data, const [
      'audio_asset_path',
      'audioAssetPath',
    ]).isEmpty) {
      throw StateError(
        'Listening section needs an audio file before publishing.',
      );
    }
    if (_stringValue(data, const [
      'audio_mime_type',
      'audioMimeType',
    ]).isEmpty) {
      throw StateError(
        'Listening section needs audio MIME type before publishing.',
      );
    }
    if (_stringValue(data, const ['transcript']).isEmpty) {
      throw StateError('Listening section needs transcript before publishing.');
    }
  }

  void _requireFields(
    Map<String, dynamic> data,
    List<String> fields,
    String label,
  ) {
    for (final field in fields) {
      if (_stringValue(data, [field]).isEmpty) {
        throw StateError('$label needs $field before publishing.');
      }
    }
  }

  bool _questionTypeRequiresOptions(String value) {
    return value == 'multiple_choice' ||
        value == 'multiple_select' ||
        value == 'matching';
  }

  String _stringValue(Map<String, dynamic> data, List<String> fields) {
    for (final field in fields) {
      final value = data[field];
      if (value is String) return value.trim();
      if (value != null) return value.toString().trim();
    }
    return '';
  }

  int _intValue(Map<String, dynamic> data, List<String> fields) {
    for (final field in fields) {
      final value = data[field];
      if (value is int) return value;
      if (value is num) return value.round();
      if (value is String) return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  List<String> _stringListValue(Object? value) {
    if (value is Iterable) {
      return value
          .whereType<Object>()
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
    }
    if (value is String && value.trim().isNotEmpty) {
      return value
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
    }
    return const [];
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
