import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/error_label_model.dart';
import '../models/error_lesson_mapping_model.dart';
import '../models/review_template_model.dart';
import '../services/firebase/firestore_service.dart';

class AdminReviewRepository {
  AdminReviewRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<ErrorLabelModel>> getErrorLabels() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.errorLabels,
    );
    final items =
        docs
            .map(
              (doc) =>
                  ErrorLabelModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  Future<ErrorLabelModel?> getErrorLabelById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.errorLabels,
      id: id,
    );
    if (data == null) return null;
    return ErrorLabelModel.fromFirestore(id: id, data: data);
  }

  Future<void> createErrorLabel(ErrorLabelModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'error_label');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.errorLabels,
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

  Future<void> updateErrorLabel(String id, ErrorLabelModel model) {
    return _updateErrorLabelFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> toggleErrorLabelActive(String id, bool isActive) {
    return _updateErrorLabelFields(id, {'is_active': isActive});
  }

  Future<void> archiveErrorLabel(String id) {
    return _updateErrorLabelFields(id, {
      'status': ContentStatus.archived,
      'is_active': false,
    });
  }

  Future<List<ReviewTemplateModel>> getReviewTemplates() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.reviewTemplates,
    );
    final items =
        docs
            .map(
              (doc) =>
                  ReviewTemplateModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    items.sort((a, b) => a.title.compareTo(b.title));
    return items;
  }

  Future<ReviewTemplateModel?> getReviewTemplateById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.reviewTemplates,
      id: id,
    );
    if (data == null) return null;
    return ReviewTemplateModel.fromFirestore(id: id, data: data);
  }

  Future<void> createReviewTemplate(ReviewTemplateModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'review_template');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.reviewTemplates,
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

  Future<void> updateReviewTemplate(String id, ReviewTemplateModel model) {
    return _updateReviewTemplateFields(
      id,
      model.copyWith(id: id).toFirestore(),
    );
  }

  Future<void> archiveReviewTemplate(String id) {
    return _updateReviewTemplateFields(id, {'status': ContentStatus.archived});
  }

  Future<List<ErrorLessonMappingModel>> getErrorLessonMappings() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.errorLessonMappings,
    );
    final items =
        docs
            .map(
              (doc) => ErrorLessonMappingModel.fromFirestore(
                id: doc.id,
                data: doc.data,
              ),
            )
            .toList();
    items.sort((a, b) => a.priority.compareTo(b.priority));
    return items;
  }

  Future<ErrorLessonMappingModel?> getMappingById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.errorLessonMappings,
      id: id,
    );
    if (data == null) return null;
    return ErrorLessonMappingModel.fromFirestore(id: id, data: data);
  }

  Future<void> createMapping(ErrorLessonMappingModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'error_lesson_mapping');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.errorLessonMappings,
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

  Future<void> updateMapping(String id, ErrorLessonMappingModel model) {
    return _updateMappingFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> toggleMappingActive(String id, bool isActive) {
    return _updateMappingFields(id, {'is_active': isActive});
  }

  Future<void> archiveMapping(String id) {
    return _updateMappingFields(id, {
      'status': ContentStatus.archived,
      'is_active': false,
    });
  }

  Future<void> _updateErrorLabelFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.errorLabels,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> _updateReviewTemplateFields(
    String id,
    Map<String, dynamic> data,
  ) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.reviewTemplates,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> _updateMappingFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.errorLessonMappings,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
