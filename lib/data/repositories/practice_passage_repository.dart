import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../../core/constants/media_limits.dart';
import '../../core/utils/base64_media_helper.dart';
import '../models/practice_passage_model.dart';
import '../services/firebase/firestore_service.dart';

class PracticePassageRepository {
  PracticePassageRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<PracticePassageModel>> getPassages({
    String? practiceSetId,
    String? status,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.practicePassages,
      filters: [
        if (_hasValue(practiceSetId))
          FirestoreQueryFilter(
            field: 'practice_set_id',
            isEqualTo: practiceSetId,
          ),
        if (_hasValue(status))
          FirestoreQueryFilter(field: 'status', isEqualTo: status),
      ],
    );
    final passages =
        docs
            .map(
              (doc) => PracticePassageModel.fromFirestore(
                id: doc.id,
                data: doc.data,
              ),
            )
            .toList();
    passages.sort(_sortBySetOrderUpdated);
    return passages;
  }

  Future<PracticePassageModel?> getPassageById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.practicePassages,
      id: id,
    );
    if (data == null) return null;
    return PracticePassageModel.fromFirestore(id: id, data: data);
  }

  Future<List<PracticePassageModel>> getPassagesByPracticeSet(
    String practiceSetId,
  ) {
    return getPassages(practiceSetId: practiceSetId);
  }

  Future<void> createPassage(PracticePassageModel model) {
    _validateMediaSize(model);
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'practice_passage');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.practicePassages,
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

  Future<void> updatePassage(String id, PracticePassageModel model) {
    _validateMediaSize(model);
    return updatePassageFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> updatePassageFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.practicePassages,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishPassage(String id) async {
    final model = await getPassageById(id);
    if (model == null) throw StateError('Reading passage not found.');
    _validatePublish(model);
    return updatePassageFields(id, {
      'status': ContentStatus.published,
      'validation_status': 'valid',
    });
  }

  Future<void> archivePassage(String id) {
    return updatePassageFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftPassage(String id) async {
    final model = await getPassageById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft reading passages can be deleted.');
    }
    return _firestoreService.deleteDocument(
      collection: FirestoreCollections.practicePassages,
      id: id,
    );
  }

  void _validatePublish(PracticePassageModel model) {
    final hasText = model.passageText.trim().isNotEmpty;
    final hasParagraphs = model.paragraphs.any(
      (item) => item.trim().isNotEmpty,
    );
    if (!hasText && !hasParagraphs) {
      throw StateError('Reading passage needs passage text before publishing.');
    }
    _validateMediaSize(model);
  }

  void _validateMediaSize(PracticePassageModel model) {
    Base64MediaHelper.validateMediaSize(
      label: 'Image',
      maxBytes: MediaLimits.firestoreBase64MaxBytes,
      base64Data: model.imageBase64,
      sizeBytes: model.imageSizeBytes,
    );
  }

  int _sortBySetOrderUpdated(PracticePassageModel a, PracticePassageModel b) {
    final setCompare = a.practiceSetId.compareTo(b.practiceSetId);
    if (setCompare != 0) return setCompare;
    final orderCompare = a.orderIndex.compareTo(b.orderIndex);
    if (orderCompare != 0) return orderCompare;
    final aDate =
        a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bDate =
        b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bDate.compareTo(aDate);
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
