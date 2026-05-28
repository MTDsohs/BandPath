import '../../core/constants/firestore_collections.dart';
import '../models/user_model.dart';
import '../services/firebase/firestore_service.dart';

class UserRepository {
  UserRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<void> createUser(UserModel user) {
    return _firestoreService.setDocument(
      collection: FirestoreCollections.users,
      id: user.uid,
      data: {
        ...user.toMap(),
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<UserModel?> getUser(String uid) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.users,
      id: uid,
    );
    if (data == null) return null;
    return UserModel.fromMap(data);
  }

  Future<void> saveGoal({
    required String uid,
    required double targetBand,
    required String focusSkill,
    required int studyMinutesPerDay,
  }) {
    return _firestoreService.setDocument(
      collection: FirestoreCollections.users,
      id: uid,
      data: {
        'targetBand': targetBand,
        'focusSkill': focusSkill,
        'studyMinutesPerDay': studyMinutesPerDay,
        'onboardingCompleted': true,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<Map<String, dynamic>> getNotificationSettings(String uid) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.users,
      id: uid,
    );
    final settings = data?['notificationSettings'];
    if (settings is Map) return Map<String, dynamic>.from(settings);
    return const {
      'dailyReminder': true,
      'weeklySummary': true,
      'practiceReminder': true,
      'reviewReminder': false,
    };
  }

  Future<void> updateNotificationSettings(
    String uid,
    Map<String, dynamic> settings,
  ) {
    return _firestoreService.setDocument(
      collection: FirestoreCollections.users,
      id: uid,
      data: {
        'notificationSettings': {
          ...settings,
          'updatedAt': DateTime.now().toIso8601String(),
        },
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<void> submitQaIssue({
    required String uid,
    required String email,
    required String issueType,
    required String details,
  }) {
    final now = DateTime.now().toIso8601String();
    final id = '${uid}_${DateTime.now().microsecondsSinceEpoch}';
    return _firestoreService.setDocument(
      collection: FirestoreCollections.qaIssues,
      id: id,
      data: {
        'id': id,
        'user_id': uid,
        'user_email': email,
        'issue_type': issueType,
        'details': details,
        'status': 'open',
        'source': 'learner_app',
        'createdAt': now,
        'updatedAt': now,
      },
    );
  }
}
