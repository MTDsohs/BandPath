import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/timer_config_model.dart';
import '../services/firebase/firestore_service.dart';

class TimerConfigRepository {
  TimerConfigRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<TimerConfigModel>> getTimerConfigs() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.timerConfigs,
    );
    final items =
        docs
            .map(
              (doc) =>
                  TimerConfigModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  Future<TimerConfigModel?> getTimerConfigById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.timerConfigs,
      id: id,
    );
    if (data == null) return null;
    return TimerConfigModel.fromFirestore(id: id, data: data);
  }

  Future<void> createTimerConfig(TimerConfigModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'timer_config');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.timerConfigs,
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

  Future<void> updateTimerConfig(String id, TimerConfigModel model) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.timerConfigs,
      id: id,
      data: {
        ...model.copyWith(id: id).toFirestore(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<void> toggleTimerConfigActive(String id, bool isActive) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.timerConfigs,
      id: id,
      data: {
        'id': id,
        'is_active': isActive,
        'updated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<void> archiveTimerConfig(String id) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.timerConfigs,
      id: id,
      data: {
        'id': id,
        'status': ContentStatus.archived,
        'is_active': false,
        'updated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }
}
