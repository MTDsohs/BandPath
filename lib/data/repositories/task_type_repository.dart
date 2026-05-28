import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/task_type_model.dart';
import '../services/firebase/firestore_service.dart';

class TaskTypeRepository {
  TaskTypeRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<TaskTypeModel>> getTaskTypes() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.taskTypes,
    );
    final items =
        docs
            .map(
              (doc) => TaskTypeModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    items.sort((a, b) => a.title.compareTo(b.title));
    return items;
  }

  Future<TaskTypeModel?> getTaskTypeById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.taskTypes,
      id: id,
    );
    if (data == null) return null;
    return TaskTypeModel.fromFirestore(id: id, data: data);
  }

  Future<void> createTaskType(TaskTypeModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'task_type');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.taskTypes,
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

  Future<void> updateTaskType(String id, TaskTypeModel model) {
    return updateTaskTypeFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> updateTaskTypeFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.taskTypes,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishTaskType(String id) async {
    final model = await getTaskTypeById(id);
    if (model == null) throw StateError('Task type not found.');
    _validatePublish(model);
    return updateTaskTypeFields(id, {
      'status': ContentStatus.published,
      'validation_status': 'valid',
    });
  }

  Future<void> archiveTaskType(String id) {
    return updateTaskTypeFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftTaskType(String id) async {
    final model = await getTaskTypeById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft task types can be deleted.');
    }
    return _firestoreService.deleteDocument(
      collection: FirestoreCollections.taskTypes,
      id: id,
    );
  }

  void _validatePublish(TaskTypeModel model) {
    if (model.title.trim().isEmpty || model.skill.trim().isEmpty) {
      throw StateError('Task type needs title and skill before publishing.');
    }
  }

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
