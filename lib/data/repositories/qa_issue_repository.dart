import '../../core/constants/firestore_collections.dart';
import '../models/qa_issue_model.dart';
import '../services/firebase/firestore_service.dart';

class QaIssueRepository {
  QaIssueRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<QaIssueModel>> getQaIssues({
    String? status,
    String? severity,
    String? entityType,
    int limit = 100,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.qaIssues,
      filters: [
        if (_hasValue(status))
          FirestoreQueryFilter(field: 'status', isEqualTo: status),
        if (_hasValue(severity))
          FirestoreQueryFilter(field: 'severity', isEqualTo: severity),
        if (_hasValue(entityType))
          FirestoreQueryFilter(field: 'entity_type', isEqualTo: entityType),
      ],
      orderBy: const [FirestoreOrderBy('created_at', descending: true)],
      limit: limit,
    );
    return docs
        .map((doc) => QaIssueModel.fromFirestore(id: doc.id, data: doc.data))
        .toList();
  }

  Future<QaIssueModel?> getQaIssueById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.qaIssues,
      id: id,
    );
    if (data == null) return null;
    return QaIssueModel.fromFirestore(id: id, data: data);
  }

  Future<void> createQaIssue(QaIssueModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'qa_issue');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.qaIssues,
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

  Future<void> updateQaIssue(String id, QaIssueModel model) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.qaIssues,
      id: id,
      data: model.copyWith(id: id, updatedAt: DateTime.now()).toFirestore(),
    );
  }

  Future<void> resolveQaIssue(String id) {
    return _updateQaIssueStatus(id, QaIssueStatus.resolved, resolved: true);
  }

  Future<void> ignoreQaIssue(String id) {
    return _updateQaIssueStatus(id, QaIssueStatus.ignored, resolved: true);
  }

  Future<void> archiveQaIssue(String id) {
    return _updateQaIssueStatus(id, QaIssueStatus.archived);
  }

  Future<void> _updateQaIssueStatus(
    String id,
    String status, {
    bool resolved = false,
  }) {
    final now = DateTime.now().toIso8601String();
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.qaIssues,
      id: id,
      data: {
        'status': status,
        'updated_at': now,
        if (resolved) 'resolved_at': now,
      },
    );
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
