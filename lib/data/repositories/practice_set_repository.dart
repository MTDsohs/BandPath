import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/practice_set_model.dart';
import '../models/practice_set_question_link_model.dart';
import '../services/firebase/firestore_service.dart';

class PracticeSetRepository {
  PracticeSetRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<PracticeSetModel>> getPracticeSets({
    String? skill,
    String? setType,
    String? taskTypeId,
    String? part,
    String? modeDefault,
    String? status,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.practiceSets,
      filters: [
        if (_hasValue(skill))
          FirestoreQueryFilter(field: 'skill', isEqualTo: skill),
        if (_hasValue(setType))
          FirestoreQueryFilter(field: 'set_type', isEqualTo: setType),
        if (_hasValue(taskTypeId))
          FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
        if (_hasValue(part))
          FirestoreQueryFilter(field: 'part', isEqualTo: part),
        if (_hasValue(modeDefault))
          FirestoreQueryFilter(field: 'mode_default', isEqualTo: modeDefault),
        if (_hasValue(status))
          FirestoreQueryFilter(field: 'status', isEqualTo: status),
      ],
    );
    final items =
        docs
            .map(
              (doc) =>
                  PracticeSetModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    items.sort((a, b) {
      final aDate =
          a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return items;
  }

  Future<PracticeSetModel?> getPracticeSetById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.practiceSets,
      id: id,
    );
    if (data == null) return null;
    return PracticeSetModel.fromFirestore(id: id, data: data);
  }

  Future<void> createPracticeSet(PracticeSetModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'practice_set');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.practiceSets,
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

  Future<void> updatePracticeSet(String id, PracticeSetModel model) {
    return updatePracticeSetFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> updatePracticeSetFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.practiceSets,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishPracticeSet(String id) async {
    final model = await getPracticeSetById(id);
    if (model == null) throw StateError('Practice set not found.');
    _validatePublish(model);
    return updatePracticeSetFields(id, {'status': ContentStatus.published});
  }

  Future<void> archivePracticeSet(String id) {
    return updatePracticeSetFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftPracticeSet(String id) async {
    final model = await getPracticeSetById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft practice sets can be deleted.');
    }
    final links = await getQuestionLinksBySet(id);
    await _firestoreService.commitBatch([
      for (final link in links)
        FirestoreBatchOperation.delete(
          collection: FirestoreCollections.practiceSetQuestionLinks,
          id: link.id,
        ),
      FirestoreBatchOperation.delete(
        collection: FirestoreCollections.practiceSets,
        id: id,
      ),
    ]);
  }

  Future<List<PracticeSetQuestionLinkModel>> getQuestionLinksBySet(
    String setId,
  ) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.practiceSetQuestionLinks,
      filters: [
        FirestoreQueryFilter(field: 'practice_set_id', isEqualTo: setId),
      ],
      orderBy: const [FirestoreOrderBy('order_index')],
    );
    return docs
        .map(
          (doc) => PracticeSetQuestionLinkModel.fromFirestore(
            id: doc.id,
            data: doc.data,
          ),
        )
        .toList();
  }

  Future<void> addQuestionToSet(PracticeSetQuestionLinkModel link) async {
    final links = await getQuestionLinksBySet(link.practiceSetId);
    if (links.any((item) => item.questionId == link.questionId)) {
      throw StateError('Question is already mapped to this practice set.');
    }
    final now = DateTime.now();
    final id = _idOrGenerated(link.id, 'practice_set_question_link');
    final normalized = link.copyWith(
      id: id,
      orderIndex: links.length,
      createdAt: link.createdAt ?? now,
      updatedAt: now,
    );
    await _firestoreService.commitBatch([
      FirestoreBatchOperation.set(
        collection: FirestoreCollections.practiceSetQuestionLinks,
        id: id,
        data: normalized.toFirestore(),
      ),
      FirestoreBatchOperation.update(
        collection: FirestoreCollections.practiceSets,
        id: link.practiceSetId,
        data: {
          'question_count': links.length + 1,
          'updated_at': now.toIso8601String(),
        },
      ),
    ]);
  }

  Future<void> removeQuestionFromSet(String linkId) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.practiceSetQuestionLinks,
      id: linkId,
    );
    if (data == null) return;
    final link = PracticeSetQuestionLinkModel.fromFirestore(
      id: linkId,
      data: data,
    );
    final remaining =
        (await getQuestionLinksBySet(
          link.practiceSetId,
        )).where((item) => item.id != linkId).toList();
    final now = DateTime.now().toIso8601String();
    await _firestoreService.commitBatch([
      FirestoreBatchOperation.delete(
        collection: FirestoreCollections.practiceSetQuestionLinks,
        id: linkId,
      ),
      for (var index = 0; index < remaining.length; index++)
        FirestoreBatchOperation.update(
          collection: FirestoreCollections.practiceSetQuestionLinks,
          id: remaining[index].id,
          data: {'order_index': index, 'updated_at': now},
        ),
      FirestoreBatchOperation.update(
        collection: FirestoreCollections.practiceSets,
        id: link.practiceSetId,
        data: {'question_count': remaining.length, 'updated_at': now},
      ),
    ]);
  }

  Future<void> reorderQuestions(
    String setId,
    List<PracticeSetQuestionLinkModel> links,
  ) async {
    final now = DateTime.now().toIso8601String();
    await _firestoreService.commitBatch([
      for (var index = 0; index < links.length; index++)
        FirestoreBatchOperation.update(
          collection: FirestoreCollections.practiceSetQuestionLinks,
          id: links[index].id,
          data: {'order_index': index, 'updated_at': now},
        ),
      FirestoreBatchOperation.update(
        collection: FirestoreCollections.practiceSets,
        id: setId,
        data: {'question_count': links.length, 'updated_at': now},
      ),
    ]);
  }

  Future<void> updateQuestionCount(String setId) async {
    final links = await getQuestionLinksBySet(setId);
    await updatePracticeSetFields(setId, {'question_count': links.length});
  }

  void _validatePublish(PracticeSetModel model) {
    if (model.questionCount == 0) {
      throw StateError(
        'Practice set needs at least one question before publishing.',
      );
    }
    if (model.skill.trim().isEmpty || model.setType.trim().isEmpty) {
      throw StateError(
        'Practice set needs skill and set type before publishing.',
      );
    }
    if (model.setType == PracticeSetTypes.partPractice &&
        model.part.trim().isEmpty) {
      throw StateError('Part practice sets need a part.');
    }
    if (model.setType == PracticeSetTypes.fullTest &&
        model.modeDefault != PracticeSetModes.exam) {
      throw StateError('Full test practice sets need exam mode.');
    }
    if (PracticeSetModes.requiresTimer(model.modeDefault) &&
        model.timerConfigId.trim().isEmpty &&
        model.durationSeconds <= 0) {
      throw StateError('Timed practice sets need a timer config or duration.');
    }
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
