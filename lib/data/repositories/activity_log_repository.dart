import '../../core/constants/firestore_collections.dart';
import '../models/activity_log_model.dart';
import '../services/firebase/firestore_service.dart';

class ActivityLogRepository {
  ActivityLogRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<ActivityLogModel>> getActivityLogs({
    String? actorId,
    String? action,
    String? entityType,
    int limit = 100,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.activityLogs,
      filters: [
        if (_hasValue(actorId))
          FirestoreQueryFilter(field: 'actor_id', isEqualTo: actorId),
        if (_hasValue(action))
          FirestoreQueryFilter(field: 'action', isEqualTo: action),
        if (_hasValue(entityType))
          FirestoreQueryFilter(field: 'entity_type', isEqualTo: entityType),
      ],
      orderBy: const [FirestoreOrderBy('created_at', descending: true)],
      limit: limit,
    );
    return docs
        .map(
          (doc) => ActivityLogModel.fromFirestore(id: doc.id, data: doc.data),
        )
        .toList();
  }

  Future<void> createActivityLog(ActivityLogModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'activity_log');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.activityLogs,
      id: id,
      data:
          model
              .copyWith(id: id, createdAt: model.createdAt ?? now)
              .toFirestore(),
    );
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
