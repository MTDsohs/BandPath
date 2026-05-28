import '../../core/constants/firestore_collections.dart';
import '../models/answer_detail_model.dart';
import '../models/question_model.dart';
import '../models/session_model.dart';
import '../services/firebase/firestore_service.dart';

class AdminSessionRepository {
  AdminSessionRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  Future<List<SessionModel>> getSessions({
    String? uid,
    String? skill,
    String? mode,
    String? status,
    int limit = 100,
  }) async {
    final filters = <FirestoreQueryFilter>[
      if (_hasValue(uid))
        FirestoreQueryFilter(field: 'user_id', isEqualTo: uid),
      if (_hasValue(skill))
        FirestoreQueryFilter(field: 'skill', isEqualTo: skill),
      if (_hasValue(mode)) FirestoreQueryFilter(field: 'mode', isEqualTo: mode),
      if (_hasValue(status))
        FirestoreQueryFilter(field: 'status', isEqualTo: status),
    ];

    List<FirestoreDocument> docs;
    try {
      docs = await _firestoreService.queryDocuments(
        FirestoreCollections.sessions,
        filters: filters,
        orderBy: const [FirestoreOrderBy('completed_at', descending: true)],
        limit: limit,
      );
    } catch (_) {
      docs = await _firestoreService.queryDocuments(
        FirestoreCollections.sessions,
        filters: filters,
        orderBy: const [FirestoreOrderBy('updated_at', descending: true)],
        limit: limit,
      );
    }
    return docs
        .map((doc) => SessionModel.fromFirestore(id: doc.id, data: doc.data))
        .toList();
  }

  Future<SessionModel?> getSessionById(String sessionId) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.sessions,
      id: sessionId,
    );
    if (data == null) return null;
    return SessionModel.fromFirestore(id: sessionId, data: data);
  }

  Future<List<SessionModel>> getSessionsByUser(String uid) {
    return getSessions(uid: uid);
  }

  Future<List<AnswerDetailModel>> getSessionAnswers(String sessionId) async {
    final docs = await _firestoreService.queryDocuments(
      _answersPath(sessionId),
    );
    return docs
        .map(
          (doc) => AnswerDetailModel.fromFirestore(id: doc.id, data: doc.data),
        )
        .toList();
  }

  Future<QuestionModel?> getQuestionById(String questionId) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.questionBank,
      id: questionId,
    );
    if (data == null) return null;
    return QuestionModel.fromFirestore(id: questionId, data: data);
  }

  Future<void> updateAnswerFlag(
    String sessionId,
    String answerId,
    bool flagged,
  ) {
    return _firestoreService.updateDocumentByPath(
      path: '${_answersPath(sessionId)}/$answerId',
      data: {
        'flagged': flagged,
        'updated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  Future<void> updateSessionFields(
    String sessionId,
    Map<String, dynamic> data,
  ) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.sessions,
      id: sessionId,
      data: {...data, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  String _answersPath(String sessionId) {
    return '${FirestoreCollections.sessions}/$sessionId/answers';
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
