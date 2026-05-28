import '../../core/constants/app_roles.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/user_model.dart';
import '../services/firebase/firestore_service.dart';

class AdminDashboardSummary {
  const AdminDashboardSummary({
    required this.totalUsers,
    required this.activeUsers,
    this.completedSessions,
    this.averageAccuracy,
    this.openQaIssues,
  });

  final int totalUsers;
  final int activeUsers;
  final int? completedSessions;
  final double? averageAccuracy;
  final int? openQaIssues;
}

class AdminDashboardRepository {
  AdminDashboardRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<AdminDashboardSummary> getDashboardSummary() async {
    try {
      return await _getSummaryFromCollections();
    } catch (_) {
      final snapshotSummary = await _getLatestDashboardSnapshot();
      if (snapshotSummary != null) return snapshotSummary;
      rethrow;
    }
  }

  Future<AdminDashboardSummary> getSummary() {
    return getDashboardSummary();
  }

  Future<AdminDashboardSummary?> _getLatestDashboardSnapshot() async {
    final latestDocument = await _latestSnapshotDocument();
    if (latestDocument != null) {
      final summary = _summaryFromMap(latestDocument.data);
      if (summary != null) return summary;
    }

    try {
      final latest = await _firestoreService.getDocument(
        collection: FirestoreCollections.dashboardSnapshots,
        id: 'latest',
      );
      return latest == null ? null : _summaryFromMap(latest);
    } catch (_) {
      return null;
    }
  }

  Future<FirestoreDocument?> _latestSnapshotDocument() async {
    try {
      final docs = await _firestoreService.queryDocuments(
        FirestoreCollections.dashboardSnapshots,
        orderBy: const [FirestoreOrderBy('createdAt', descending: true)],
        limit: 1,
      );
      return docs.isEmpty ? null : docs.first;
    } catch (_) {
      return null;
    }
  }

  Future<AdminDashboardSummary> _getSummaryFromCollections() async {
    final userDocs = await _firestoreService.queryDocuments(
      FirestoreCollections.users,
    );

    final learners =
        userDocs
            .map((doc) => UserModel.fromMap({...doc.data, 'uid': doc.id}))
            .where((user) => AppRoles.isUser(user.role))
            .toList();

    return AdminDashboardSummary(
      totalUsers: learners.length,
      activeUsers:
          learners.where((user) => AppUserStatus.isActive(user.status)).length,
      completedSessions: await _countCompletedSessions(),
      averageAccuracy: await _averageAccuracy(),
      openQaIssues: await _countOpenQaIssues(),
    );
  }

  AdminDashboardSummary? _summaryFromMap(Map<String, dynamic> data) {
    final totalUsers = _intFrom(data, const ['totalUsers', 'total_users']);
    final activeUsers = _intFrom(data, const ['activeUsers', 'active_users']);
    if (totalUsers == null || activeUsers == null) return null;

    return AdminDashboardSummary(
      totalUsers: totalUsers,
      activeUsers: activeUsers,
      completedSessions: _intFrom(data, const [
        'completedSessions',
        'completed_sessions',
      ]),
      averageAccuracy: _doubleFrom(data, const [
        'averageAccuracy',
        'average_accuracy',
        'avgAccuracy',
      ]),
      openQaIssues: _intFrom(data, const ['openQaIssues', 'open_qa_issues']),
    );
  }

  Future<int?> _countCompletedSessions() async {
    try {
      final sessions = await _firestoreService.queryDocuments(
        FirestoreCollections.sessions,
        filters: const [
          FirestoreQueryFilter(field: 'status', isEqualTo: 'completed'),
        ],
      );
      return sessions.length;
    } catch (_) {
      return null;
    }
  }

  Future<double?> _averageAccuracy() async {
    try {
      final progressDocs = await _firestoreService.getCollection(
        FirestoreCollections.userProgress,
      );
      final values = progressDocs
          .map(_accuracyValue)
          .whereType<double>()
          .toList(growable: false);
      if (values.isEmpty) return null;
      return values.reduce((sum, value) => sum + value) / values.length;
    } catch (_) {
      return null;
    }
  }

  Future<int?> _countOpenQaIssues() async {
    try {
      final issues = await _firestoreService.getCollection(
        FirestoreCollections.qaIssues,
      );
      return issues.where((issue) {
        final status = (issue['status'] as String? ?? '').toLowerCase();
        return status == 'open' || status == 'pending' || status == 'in_review';
      }).length;
    } catch (_) {
      return null;
    }
  }

  double? _accuracyValue(Map<String, dynamic> data) {
    const fields = [
      'averageAccuracy',
      'avgAccuracy',
      'accuracy',
      'overallAccuracy',
    ];
    for (final field in fields) {
      final value = data[field];
      if (value is num) return value.toDouble();
    }
    return null;
  }

  int? _intFrom(Map<String, dynamic> data, List<String> fields) {
    for (final field in fields) {
      final value = data[field];
      if (value is int) return value;
      if (value is num) return value.round();
      if (value is String) return int.tryParse(value);
    }
    return null;
  }

  double? _doubleFrom(Map<String, dynamic> data, List<String> fields) {
    for (final field in fields) {
      final value = data[field];
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value);
    }
    return null;
  }
}
