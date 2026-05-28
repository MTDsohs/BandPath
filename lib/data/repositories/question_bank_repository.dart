import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../../core/constants/media_limits.dart';
import '../../core/utils/base64_media_helper.dart';
import '../models/question_model.dart';
import '../services/firebase/firestore_service.dart';

class QuestionBankRepository {
  QuestionBankRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<QuestionModel>> getQuestions({
    String? skill,
    String? taskTypeId,
    String? questionType,
    String? difficulty,
    String? status,
  }) async {
    final filters = <FirestoreQueryFilter>[
      if (_hasValue(skill))
        FirestoreQueryFilter(field: 'skill', isEqualTo: skill),
      if (_hasValue(taskTypeId))
        FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
      if (_hasValue(questionType))
        FirestoreQueryFilter(field: 'question_type', isEqualTo: questionType),
      if (_hasValue(difficulty))
        FirestoreQueryFilter(field: 'difficulty', isEqualTo: difficulty),
      if (_hasValue(status))
        FirestoreQueryFilter(field: 'status', isEqualTo: status),
    ];

    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.questionBank,
      filters: filters,
    );
    final questions =
        docs
            .map(
              (doc) => QuestionModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    questions.sort((a, b) {
      final aDate =
          a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return questions;
  }

  Future<QuestionModel?> getQuestionById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.questionBank,
      id: id,
    );
    if (data == null) return null;
    return QuestionModel.fromFirestore(id: id, data: data);
  }

  Future<void> createQuestion(QuestionModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'question');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.questionBank,
      id: id,
      data:
          model
              .copyWith(
                id: id,
                createdAt: model.createdAt ?? now,
                updatedAt: now,
              )
              .toFirestore(),
    );
  }

  Future<void> updateQuestion(String id, QuestionModel model) {
    return updateQuestionFields(id, {
      ...model.copyWith(id: id).toFirestore(),
      'image_base64': null,
      'image_mime_type': null,
      'image_file_name': null,
      'image_size_bytes': null,
    });
  }

  Future<void> updateQuestionFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.questionBank,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishQuestion(String id) async {
    final model = await getQuestionById(id);
    if (model == null) throw StateError('Question not found.');
    _validatePublish(model);
    return updateQuestionFields(id, {
      'status': ContentStatus.published,
      'validation_status': 'valid',
    });
  }

  Future<void> archiveQuestion(String id) {
    return updateQuestionFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftQuestion(String id) async {
    final model = await getQuestionById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft questions can be deleted.');
    }
    return _firestoreService.deleteDocument(
      collection: FirestoreCollections.questionBank,
      id: id,
    );
  }

  void _validatePublish(QuestionModel model) {
    if (model.text.trim().isEmpty) {
      throw StateError('Question needs text before publishing.');
    }
    if (model.correctAnswer.trim().isEmpty) {
      throw StateError('Question needs a correct answer before publishing.');
    }
    if (QuestionTypes.requiresOptions(model.questionType) &&
        model.options.where((item) => item.trim().isNotEmpty).isEmpty) {
      throw StateError('This question type needs at least one option.');
    }
    if (model.explanation.trim().isEmpty) {
      throw StateError('Question needs an explanation before publishing.');
    }
    _validateAudioMetadata(model);
  }

  void _validateAudioMetadata(QuestionModel model) {
    if ((model.hasLegacyAudioBase64 || model.hasLegacyAudioLocalPath) &&
        model.audioAssetPath?.isNotEmpty != true) {
      throw StateError(
        'This question uses legacy audio storage. Migrate it to an asset audio path before publishing.',
      );
    }
    Base64MediaHelper.validateMediaSize(
      label: 'Audio media',
      maxBytes: MediaLimits.firestoreBase64MaxBytes,
      sizeBytes: model.audioSizeBytes,
    );
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
