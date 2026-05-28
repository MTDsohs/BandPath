import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../../core/constants/media_limits.dart';
import '../../core/utils/base64_media_helper.dart';
import '../models/listening_section_model.dart';
import '../services/firebase/firestore_service.dart';

class ListeningSectionRepository {
  ListeningSectionRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<ListeningSectionModel>> getListeningSections({
    String? practiceSetId,
    String? status,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.listeningSections,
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
    final sections =
        docs
            .map(
              (doc) => ListeningSectionModel.fromFirestore(
                id: doc.id,
                data: doc.data,
              ),
            )
            .toList();
    sections.sort(_sortBySetOrderUpdated);
    return sections;
  }

  Future<ListeningSectionModel?> getListeningSectionById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.listeningSections,
      id: id,
    );
    if (data == null) return null;
    return ListeningSectionModel.fromFirestore(id: id, data: data);
  }

  Future<List<ListeningSectionModel>> getSectionsByPracticeSet(
    String practiceSetId,
  ) {
    return getListeningSections(practiceSetId: practiceSetId);
  }

  Future<void> createListeningSection(ListeningSectionModel model) {
    _validateMediaSize(model);
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'listening_section');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.listeningSections,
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

  Future<void> updateListeningSection(String id, ListeningSectionModel model) {
    _validateMediaSize(model);
    return updateListeningSectionFields(
      id,
      model.copyWith(id: id).toFirestore(),
    );
  }

  Future<void> updateListeningSectionFields(
    String id,
    Map<String, dynamic> data,
  ) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.listeningSections,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishListeningSection(String id) async {
    final model = await getListeningSectionById(id);
    if (model == null) throw StateError('Listening section not found.');
    _validatePublish(model);
    return updateListeningSectionFields(id, {
      'status': ContentStatus.published,
      'validation_status': 'valid',
    });
  }

  Future<void> archiveListeningSection(String id) {
    return updateListeningSectionFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftListeningSection(String id) async {
    final model = await getListeningSectionById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft listening sections can be deleted.');
    }
    return _firestoreService.deleteDocument(
      collection: FirestoreCollections.listeningSections,
      id: id,
    );
  }

  void _validatePublish(ListeningSectionModel model) {
    if ((model.hasLegacyAudioBase64 || model.hasLegacyAudioLocalPath) &&
        model.audioAssetPath?.isNotEmpty != true) {
      throw StateError(
        'This listening section uses legacy audio storage. Migrate it to an asset audio path before publishing.',
      );
    }
    if (model.audioAssetPath?.trim().isNotEmpty != true) {
      throw StateError(
        'Listening section needs an audio file before publishing.',
      );
    }
    if (model.audioMimeType?.trim().isNotEmpty != true) {
      throw StateError(
        'Listening section needs audio MIME type before publishing.',
      );
    }
    if (model.transcript.trim().isEmpty) {
      throw StateError('Listening section needs transcript before publishing.');
    }
    _validateMediaSize(model);
  }

  void _validateMediaSize(ListeningSectionModel model) {
    Base64MediaHelper.validateMediaSize(
      label: 'Audio',
      maxBytes: MediaLimits.firestoreBase64MaxBytes,
      sizeBytes: model.audioSizeBytes,
    );
    Base64MediaHelper.validateMediaSize(
      label: 'Image',
      maxBytes: MediaLimits.firestoreBase64MaxBytes,
      base64Data: model.imageBase64,
      sizeBytes: model.imageSizeBytes,
    );
  }

  int _sortBySetOrderUpdated(ListeningSectionModel a, ListeningSectionModel b) {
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
