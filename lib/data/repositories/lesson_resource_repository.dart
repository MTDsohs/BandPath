import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/lesson_resource_model.dart';
import '../services/firebase/firestore_service.dart';

class LessonResourceRepository {
  LessonResourceRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<LessonResourceModel>> getResources() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessonResources,
    );
    return _sorted(docs.map(_fromDoc).toList());
  }

  Future<List<LessonResourceModel>> getResourcesByLesson(
    String lessonId,
  ) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessonResources,
      filters: [FirestoreQueryFilter(field: 'lesson_id', isEqualTo: lessonId)],
    );
    return _sorted(docs.map(_fromDoc).toList());
  }

  Future<List<LessonResourceModel>> getResourcesByTaskType(
    String taskTypeId,
  ) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessonResources,
      filters: [
        FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
      ],
    );
    return _sorted(docs.map(_fromDoc).toList());
  }

  Future<LessonResourceModel?> getResourceById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.lessonResources,
      id: id,
    );
    if (data == null) return null;
    return LessonResourceModel.fromFirestore(id: id, data: data);
  }

  Future<void> createResource(LessonResourceModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'resource');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.lessonResources,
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

  Future<void> updateResource(String id, LessonResourceModel model) {
    return updateResourceFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> updateResourceFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.lessonResources,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishResource(String id) async {
    final model = await getResourceById(id);
    if (model == null) throw StateError('Lesson resource not found.');
    _validatePublish(model);
    return updateResourceFields(id, {
      'status': ContentStatus.published,
      'validation_status': 'valid',
    });
  }

  Future<void> archiveResource(String id) {
    return updateResourceFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftResource(String id) async {
    final model = await getResourceById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft lesson resources can be deleted.');
    }
    return _firestoreService.deleteDocument(
      collection: FirestoreCollections.lessonResources,
      id: id,
    );
  }

  LessonResourceModel _fromDoc(FirestoreDocument doc) {
    return LessonResourceModel.fromFirestore(id: doc.id, data: doc.data);
  }

  List<LessonResourceModel> _sorted(List<LessonResourceModel> items) {
    items.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return items;
  }

  void _validatePublish(LessonResourceModel model) {
    if (model.taskTypeId.trim().isEmpty) {
      throw StateError('Resource needs a task type before publishing.');
    }
    if (model.title.trim().isEmpty) {
      throw StateError('Resource needs a title before publishing.');
    }
    if (model.content.trim().isEmpty) {
      throw StateError('Resource needs content before publishing.');
    }
    if (model.type == LessonResourceType.workedExample) {
      if (model.exampleQuestion.trim().isEmpty ||
          model.explanation.trim().isEmpty ||
          model.correctAnswer.trim().isEmpty) {
        throw StateError(
          'Worked example needs question, explanation, and correct answer before publishing.',
        );
      }
    }
  }

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
