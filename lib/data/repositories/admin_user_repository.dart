import '../../core/constants/app_roles.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/activity_log_model.dart';
import '../models/user_model.dart';
import '../services/firebase/firestore_service.dart';

class AdminUserDetailData {
  const AdminUserDetailData({
    required this.user,
    this.learningGoals = const [],
    this.userProgress,
    this.recentSessions = const [],
  });

  final UserModel user;
  final List<Map<String, dynamic>> learningGoals;
  final Map<String, dynamic>? userProgress;
  final List<Map<String, dynamic>> recentSessions;
}

class AdminUserRepository {
  AdminUserRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<UserModel>> getLearners({
    String search = '',
    String? status,
  }) async {
    final docs = await _queryLearnerDocuments();
    final query = search.trim().toLowerCase();
    final users =
        docs.map(_userFromDocument).where(_isLearnerUser).where((user) {
          if (status != null && status.isNotEmpty) {
            if (user.status != status) return false;
          }
          if (query.isEmpty) return true;
          return user.email.toLowerCase().contains(query) ||
              (user.displayName ?? '').toLowerCase().contains(query) ||
              (user.fullName ?? '').toLowerCase().contains(query);
        }).toList();

    users.sort((a, b) {
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return users;
  }

  Future<AdminUserDetailData?> getLearnerDetail(String uid) async {
    final user = await getUserById(uid);
    if (user == null) return null;

    return AdminUserDetailData(
      user: user,
      learningGoals: await getLearningGoalsByUser(uid),
      userProgress: await getUserProgress(uid),
      recentSessions: await getRecentSessionsByUser(uid),
    );
  }

  Future<UserModel?> getUserById(String uid) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.users,
      id: uid,
    );
    if (data == null) return null;
    final user = UserModel.fromMap({...data, 'uid': uid});
    return AppRoles.isUser(user.role) ? user : null;
  }

  Future<void> updateUserStatus(
    String uid,
    String status, {
    String? adminUid,
  }) async {
    await updateUserFields(uid, {'status': status}, adminUid: adminUid);
  }

  Future<void> updateUserFields(
    String uid,
    Map<String, dynamic> data, {
    String? adminUid,
  }) async {
    _assertUserFieldUpdateAllowed(data);

    final now = DateTime.now();
    final updateData = {...data, 'updatedAt': now.toIso8601String()};

    await _firestoreService.commitBatch([
      FirestoreBatchOperation.update(
        collection: FirestoreCollections.users,
        id: uid,
        data: updateData,
      ),
      FirestoreBatchOperation.set(
        collection: FirestoreCollections.activityLogs,
        id: '${now.microsecondsSinceEpoch}_$uid',
        data: _activityLogData(
          action:
              data.keys.length == 1 && data.containsKey('status')
                  ? 'admin_update_user_status'
                  : 'admin_update_user_fields',
          targetId: uid,
          adminUid: adminUid,
          metadata: updateData,
          createdAt: now,
        ),
      ),
    ]);
  }

  Future<void> writeActivityLog({
    required String action,
    required String targetId,
    String? adminUid,
    Map<String, dynamic> metadata = const {},
  }) {
    final now = DateTime.now();
    return _firestoreService.setDocument(
      collection: FirestoreCollections.activityLogs,
      id: '${now.microsecondsSinceEpoch}_$targetId',
      data: _activityLogData(
        action: action,
        targetId: targetId,
        adminUid: adminUid,
        metadata: metadata,
        createdAt: now,
      ),
    );
  }

  Future<List<Map<String, dynamic>>> getLearningGoalsByUser(String uid) async {
    final userIdFields = const ['user_id', 'userId', 'uid'];
    for (final field in userIdFields) {
      final docs = await _safeQuery(
        FirestoreCollections.learningGoals,
        field,
        uid,
      );
      if (docs.isNotEmpty) return docs;
    }

    return _safeQuery(
      '${FirestoreCollections.users}/$uid/${FirestoreCollections.learningGoals}',
      null,
      null,
    );
  }

  Future<Map<String, dynamic>?> getUserProgress(String uid) async {
    try {
      final doc = await _firestoreService.getDocument(
        collection: FirestoreCollections.userProgress,
        id: uid,
      );
      if (doc != null) return {'id': uid, ...doc};
    } catch (_) {}

    final userIdFields = const ['user_id', 'userId', 'uid'];
    for (final field in userIdFields) {
      final docs = await _safeQuery(
        FirestoreCollections.userProgress,
        field,
        uid,
      );
      if (docs.isNotEmpty) return docs.first;
    }

    final nested = await _safeQuery(
      '${FirestoreCollections.users}/$uid/${FirestoreCollections.userProgress}',
      null,
      null,
    );
    return nested.isEmpty ? null : nested.first;
  }

  Future<List<Map<String, dynamic>>> getRecentSessionsByUser(String uid) async {
    // The current mobile flow writes sessions.user_id. Keep userId/uid
    // fallback so older demo documents still render during graduation demos.
    final userIdFields = const ['user_id', 'userId', 'uid'];
    for (final field in userIdFields) {
      final sessions = await _safeQuery(
        FirestoreCollections.sessions,
        field,
        uid,
      );
      if (sessions.isNotEmpty) {
        sessions.sort((a, b) => _dateValue(b).compareTo(_dateValue(a)));
        return sessions.take(8).toList(growable: false);
      }
    }
    return const [];
  }

  Future<List<FirestoreDocument>> _queryLearnerDocuments() async {
    // Existing learner documents may predate role/status fields. Read users and
    // apply role/status rules locally so those learner accounts are still shown.
    return _firestoreService.queryDocuments(FirestoreCollections.users);
  }

  UserModel _userFromDocument(FirestoreDocument doc) {
    return UserModel.fromMap({...doc.data, 'uid': doc.id});
  }

  bool _isLearnerUser(UserModel user) {
    return AppRoles.isUser(user.role);
  }

  Map<String, dynamic> _activityLogData({
    required String action,
    required String targetId,
    required String? adminUid,
    required Map<String, dynamic> metadata,
    required DateTime createdAt,
  }) {
    return ActivityLogModel(
      id: '${createdAt.microsecondsSinceEpoch}_$targetId',
      actorId: adminUid ?? '',
      actorEmail: '',
      action: action,
      entityType: FirestoreCollections.users,
      entityId: targetId,
      message: '$action ${FirestoreCollections.users}/$targetId',
      metadata: metadata,
      createdAt: createdAt,
    ).toFirestore();
  }

  void _assertUserFieldUpdateAllowed(Map<String, dynamic> data) {
    final role = data['role'];
    if (role is String && !AppRoles.values.contains(role)) {
      throw ArgumentError.value(role, 'role', 'Unsupported user role.');
    }

    final status = data['status'];
    if (status is String && !AppUserStatus.values.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Unsupported user status.');
    }
  }

  Future<List<Map<String, dynamic>>> _safeQuery(
    String collection,
    String? field,
    String? value,
  ) async {
    try {
      final filters =
          field == null
              ? const <FirestoreQueryFilter>[]
              : [FirestoreQueryFilter(field: field, isEqualTo: value)];
      final docs = await _firestoreService.queryDocuments(
        collection,
        filters: filters,
      );
      return docs.map((doc) => {'id': doc.id, ...doc.data}).toList();
    } catch (_) {
      return const [];
    }
  }

  DateTime _dateValue(Map<String, dynamic> data) {
    for (final field in const [
      'completed_at',
      'completedAt',
      'last_active_at',
      'lastActiveAt',
      'updated_at',
      'updatedAt',
      'created_at',
      'createdAt',
    ]) {
      final value = data[field];
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value) ?? DateTime(0);
      try {
        final converted = (value as dynamic).toDate();
        if (converted is DateTime) return converted;
      } catch (_) {}
    }
    return DateTime(0);
  }
}
