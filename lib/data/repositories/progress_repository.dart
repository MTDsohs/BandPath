import '../../core/constants/firestore_collections.dart';
import '../../core/constants/firestore_paths.dart';
import '../models/progress_model.dart';
import '../models/session_model.dart';
import '../services/firebase/firestore_service.dart';
import 'auth_repository.dart';

class TaskMasterySummary {
  const TaskMasterySummary({
    required this.mastery,
    required this.attempts,
    required this.totalCorrect,
    required this.totalQuestions,
  });

  final double mastery;
  final int attempts;
  final int totalCorrect;
  final int totalQuestions;

  bool get hasMeasuredAttempts => attempts > 0 && totalQuestions > 0;
}

class ProgressRepository {
  ProgressRepository(this._firestoreService, this._authRepository);

  final FirestoreService _firestoreService;
  final AuthRepository _authRepository;

  static const bool _enableMockFallback = false;

  Future<ProgressModel> getProgress() async {
    final uid = _authRepository.currentUser?.uid;
    try {
      if (_hasValue(uid)) {
        final data = await _firestoreService.getDocument(
          collection: FirestoreCollections.userProgress,
          id: uid!,
        );
        if (data != null && data.isNotEmpty) return _progressFromMap(data);
      }
      final aggregate = await _aggregateSessions(uid);
      if (aggregate != null) return aggregate;
    } catch (_) {}
    if (_enableMockFallback) return _emptyProgress;
    return _emptyProgress;
  }

  Future<Map<String, double>> getTaskTypeMasteries(
    Iterable<String> taskTypeIds,
  ) async {
    final summaries = await getTaskTypeMasterySummaries(taskTypeIds);
    return summaries.map((id, summary) => MapEntry(id, summary.mastery));
  }

  Future<Map<String, TaskMasterySummary>> getTaskTypeMasterySummaries(
    Iterable<String> taskTypeIds,
  ) async {
    final uid = _authRepository.currentUser?.uid;
    if (!_hasValue(uid)) return const {};
    final userId = uid!;
    final ids =
        taskTypeIds.map((id) => id.trim()).where((id) => _hasValue(id)).toSet();
    if (ids.isEmpty) return const {};

    final summariesByTaskType = <String, TaskMasterySummary>{};
    for (final taskTypeId in ids) {
      final data = await _firestoreService.getDocumentByPath(
        FirestorePaths.userTaskMastery(userId, taskTypeId),
      );
      if (data == null || data.isEmpty) continue;
      summariesByTaskType[taskTypeId] = TaskMasterySummary(
        mastery: _normalizedProgress(data['mastery']),
        attempts: _intFrom(data['attempts'] ?? data['attempt_count']),
        totalCorrect: _intFrom(data['total_correct'] ?? data['totalCorrect']),
        totalQuestions: _intFrom(
          data['total_questions'] ?? data['totalQuestions'],
        ),
      );
    }
    return summariesByTaskType;
  }

  Future<double?> getTaskTypeMastery(String taskTypeId) async {
    final uid = _authRepository.currentUser?.uid;
    if (!_hasValue(uid) || !_hasValue(taskTypeId)) return null;
    final data = await _firestoreService.getDocumentByPath(
      FirestorePaths.userTaskMastery(uid!, taskTypeId.trim()),
    );
    if (data == null || data.isEmpty) return null;
    return _normalizedProgress(data['mastery']);
  }

  Future<List<SessionModel>> getRecentSessions({int limit = 20}) async {
    final sessions = await _sessionsForCurrentUser();
    sessions.sort(_sortSessionsByDateDesc);
    if (limit <= 0 || sessions.length <= limit) return sessions;
    return sessions.take(limit).toList(growable: false);
  }

  Future<SessionModel?> getLatestActiveTaskSession() async {
    final sessions =
        (await _sessionsForCurrentUser())
            .where(
              (session) =>
                  _hasValue(session.taskTypeId) &&
                  _isActiveSessionStatus(session.status),
            )
            .toList();
    sessions.sort(_sortSessionsByDateDesc);
    if (sessions.isEmpty) return null;
    return sessions.first;
  }

  Future<SessionModel?> getNeedAttentionFromMiniDrills() async {
    final sessions = await _sessionsForCurrentUser();
    SessionModel? weakest;

    for (final session in sessions) {
      if (!session.isCompleted ||
          !session.isMiniDrill ||
          !_hasValue(session.taskTypeId) ||
          session.normalizedAccuracy == null) {
        continue;
      }

      if (weakest == null ||
          _isBetterNeedAttentionCandidate(session, weakest)) {
        weakest = session;
      }
    }

    return weakest;
  }

  Future<ProgressModel?> _aggregateSessions(String? uid) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.sessions,
      filters: [
        if (_hasValue(uid))
          FirestoreQueryFilter(field: 'user_id', isEqualTo: uid),
        const FirestoreQueryFilter(field: 'status', isEqualTo: 'completed'),
      ],
    );
    if (docs.isEmpty) return null;
    final sessions =
        docs
            .map(
              (doc) => SessionModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    final completed = sessions.length;
    var readingCorrect = 0.0;
    var readingQuestions = 0.0;
    var listeningCorrect = 0.0;
    var listeningQuestions = 0.0;

    for (final session in sessions) {
      final totalQuestions = session.totalQuestions;
      final correctCount = session.correctCount;
      final normalizedAccuracy = session.normalizedAccuracy;
      double correct;
      double questions;
      if (correctCount != null &&
          totalQuestions != null &&
          totalQuestions > 0) {
        correct = correctCount.toDouble();
        questions = totalQuestions.toDouble();
      } else if (normalizedAccuracy != null) {
        correct = normalizedAccuracy;
        questions = 1.0;
      } else {
        continue;
      }

      switch (session.skill.trim().toLowerCase()) {
        case 'reading':
          readingCorrect += correct;
          readingQuestions += questions;
          break;
        case 'listening':
          listeningCorrect += correct;
          listeningQuestions += questions;
          break;
      }
    }

    final readingMastery = _ratio(readingCorrect, readingQuestions);
    final listeningMastery = _ratio(listeningCorrect, listeningQuestions);
    final overallMastery = _ratio(
      readingCorrect + listeningCorrect,
      readingQuestions + listeningQuestions,
    );
    final minutes = sessions.fold<int>(
      0,
      (sum, session) => sum + ((session.timeSpentSeconds ?? 0) / 60).round(),
    );
    return ProgressModel(
      overallMastery: overallMastery,
      readingMastery: readingMastery,
      listeningMastery: listeningMastery,
      readingGrowth: 0,
      listeningGrowth: 0,
      studyStreak: _studyStreak(sessions),
      minutesThisWeek: minutes,
      weeklyTargetHours: 5,
      examDate: DateTime.now().add(const Duration(days: 60)),
      completedSessions: completed,
    );
  }

  Future<List<SessionModel>> _sessionsForCurrentUser() async {
    final uid = _authRepository.currentUser?.uid;
    if (!_hasValue(uid)) return const [];

    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.sessions,
      filters: [FirestoreQueryFilter(field: 'user_id', isEqualTo: uid)],
    );

    return docs
        .map((doc) => SessionModel.fromFirestore(id: doc.id, data: doc.data))
        .toList();
  }

  ProgressModel _progressFromMap(Map<String, dynamic> data) {
    return ProgressModel(
      overallMastery: _overallMasteryFromMap(data),
      readingMastery: _masteryFromTotalsOrField(
        data,
        correctField: 'reading_total_correct',
        correctCamelField: 'readingTotalCorrect',
        questionsField: 'reading_total_questions',
        questionsCamelField: 'readingTotalQuestions',
        fallback: data['readingMastery'] ?? data['reading_mastery'],
      ),
      listeningMastery: _masteryFromTotalsOrField(
        data,
        correctField: 'listening_total_correct',
        correctCamelField: 'listeningTotalCorrect',
        questionsField: 'listening_total_questions',
        questionsCamelField: 'listeningTotalQuestions',
        fallback: data['listeningMastery'] ?? data['listening_mastery'],
      ),
      readingGrowth: _doubleFrom(
        data['readingGrowth'] ?? data['reading_growth'],
      ),
      listeningGrowth: _doubleFrom(
        data['listeningGrowth'] ?? data['listening_growth'],
      ),
      studyStreak: _intFrom(data['study_streak'] ?? data['studyStreak']),
      minutesThisWeek: _intFrom(
        data['minutes_this_week'] ?? data['minutesThisWeek'],
      ),
      weeklyTargetHours:
          _intFrom(data['weeklyTargetHours'] ?? data['weekly_target_hours']) ==
                  0
              ? 5
              : _intFrom(
                data['weeklyTargetHours'] ?? data['weekly_target_hours'],
              ),
      examDate:
          _dateTimeFrom(data['examDate'] ?? data['exam_date']) ??
          DateTime.now().add(const Duration(days: 60)),
      completedSessions: _intFrom(
        data['completed_sessions'] ?? data['completedSessions'],
      ),
    );
  }

  double _overallMasteryFromMap(Map<String, dynamic> data) {
    final readingCorrect = _doubleFrom(
      data['reading_total_correct'] ?? data['readingTotalCorrect'],
    );
    final readingQuestions = _doubleFrom(
      data['reading_total_questions'] ?? data['readingTotalQuestions'],
    );
    final listeningCorrect = _doubleFrom(
      data['listening_total_correct'] ?? data['listeningTotalCorrect'],
    );
    final listeningQuestions = _doubleFrom(
      data['listening_total_questions'] ?? data['listeningTotalQuestions'],
    );
    final totalQuestions = readingQuestions + listeningQuestions;
    if (totalQuestions > 0) {
      return _ratio(readingCorrect + listeningCorrect, totalQuestions);
    }
    return _normalizedProgress(
      data['overall_mastery'] ?? data['overallMastery'] ?? data['mastery'],
    );
  }

  double _masteryFromTotalsOrField(
    Map<String, dynamic> data, {
    required String correctField,
    required String correctCamelField,
    required String questionsField,
    required String questionsCamelField,
    required Object? fallback,
  }) {
    final correct = _doubleFrom(data[correctField] ?? data[correctCamelField]);
    final questions = _doubleFrom(
      data[questionsField] ?? data[questionsCamelField],
    );
    if (questions > 0) return _ratio(correct, questions);
    return _normalizedProgress(fallback);
  }

  int _studyStreak(List<SessionModel> sessions) {
    final days =
        sessions
            .map((session) => session.completedAt ?? session.updatedAt)
            .whereType<DateTime>()
            .map((date) => DateTime(date.year, date.month, date.day))
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    var streak = 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    for (final day in days) {
      if (day == cursor.subtract(Duration(days: streak))) {
        streak++;
      }
    }
    return streak;
  }

  bool _isBetterNeedAttentionCandidate(
    SessionModel candidate,
    SessionModel current,
  ) {
    final candidateAccuracy = candidate.normalizedAccuracy;
    final currentAccuracy = current.normalizedAccuracy;
    if (candidateAccuracy == null) return false;
    if (currentAccuracy == null) return true;

    if (candidateAccuracy < currentAccuracy) return true;
    if (candidateAccuracy > currentAccuracy) return false;

    final dateCompare = _sortSessionsByDateDesc(candidate, current);
    if (dateCompare != 0) return dateCompare < 0;
    return candidate.taskTypeId.compareTo(current.taskTypeId) < 0;
  }

  int _sortSessionsByDateDesc(SessionModel a, SessionModel b) {
    final aDate = a.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bDate = b.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0);
    final dateCompare = bDate.compareTo(aDate);
    if (dateCompare != 0) return dateCompare;
    return a.displayTitle.compareTo(b.displayTitle);
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  bool _isActiveSessionStatus(String status) {
    final normalized = status.trim().toLowerCase();
    return normalized == 'saved' ||
        normalized == 'started' ||
        normalized == 'in_progress';
  }

  int _intFrom(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  double _doubleFrom(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  double _normalizedProgress(Object? value) {
    final parsed = _doubleFrom(value);
    final normalized = parsed > 1 ? parsed / 100 : parsed;
    return normalized.clamp(0.0, 1.0).toDouble();
  }

  double _ratio(double correct, double questions) {
    if (questions <= 0) return 0;
    return (correct / questions).clamp(0.0, 1.0).toDouble();
  }

  DateTime? _dateTimeFrom(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    try {
      final converted = (value as dynamic).toDate();
      if (converted is DateTime) return converted;
    } catch (_) {}
    return null;
  }

  static final ProgressModel _emptyProgress = ProgressModel(
    overallMastery: 0,
    readingMastery: 0,
    listeningMastery: 0,
    readingGrowth: 0,
    listeningGrowth: 0,
    studyStreak: 0,
    minutesThisWeek: 0,
    weeklyTargetHours: 5,
    examDate: DateTime.now().add(const Duration(days: 60)),
    completedSessions: 0,
  );
}
