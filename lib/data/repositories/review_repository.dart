import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/answer_detail_model.dart';
import '../models/practice_passage_model.dart';
import '../models/review_result_model.dart';
import '../models/session_model.dart';
import '../services/firebase/firestore_service.dart';
import 'auth_repository.dart';

class ReviewRepository {
  ReviewRepository(this._firestoreService, this._authRepository);

  final FirestoreService _firestoreService;
  final AuthRepository _authRepository;

  static const bool _enableMockFallback = false;

  Future<List<Map<String, String>>> getReviewMistakes({
    String? sessionId,
  }) async {
    final result =
        _hasValue(sessionId)
            ? await getReviewResultBySessionId(sessionId!)
            : await getLatestReviewResultForUser(
              _authRepository.currentUser?.uid ?? '',
            );

    if (result == null) return const [];

    return result.questions
        .where((question) => !question.isCorrect)
        .map(
          (question) => {
            'title': question.text,
            'subtitle':
                question.whyWrong.isNotEmpty
                    ? question.whyWrong
                    : 'Review the explanation for this item.',
          },
        )
        .toList();
  }

  Future<ReviewResultModel?> getReviewResultBySessionId(
    String sessionId,
  ) async {
    if (!_hasValue(sessionId)) return null;

    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.sessions,
      id: sessionId,
    );

    if (data == null) return null;

    final session = SessionModel.fromFirestore(id: sessionId, data: data);
    final answers = await _answersForSession(sessionId);

    return await buildResultFromSession(session, answers);
  }

  Future<List<ReviewResultModel>> getReviewResultsBySessionIds(
    List<String> sessionIds,
  ) async {
    final results = <ReviewResultModel>[];

    for (final sessionId in sessionIds) {
      final result = await getReviewResultBySessionId(sessionId);
      if (result != null) results.add(result);
    }

    return results;
  }

  Future<ReviewResultModel?> getLatestReviewResultForUser(String uid) async {
    final effectiveUid =
        _hasValue(uid) ? uid : _authRepository.currentUser?.uid;

    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.sessions,
      filters: [
        if (_hasValue(effectiveUid))
          FirestoreQueryFilter(field: 'user_id', isEqualTo: effectiveUid),
        const FirestoreQueryFilter(field: 'status', isEqualTo: 'completed'),
      ],
    );

    final sessions =
        docs
            .map(
              (doc) => SessionModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();

    sessions.sort((a, b) {
      final aDate = a.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.sortDate ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    if (sessions.isEmpty) return null;

    final answers = await _answersForSession(sessions.first.id);

    return await buildResultFromSession(sessions.first, answers);
  }

  Future<List<AnswerDetailModel>> _answersForSession(String sessionId) async {
    final docs = await _firestoreService.queryDocuments(
      '${FirestoreCollections.sessions}/$sessionId/answers',
    );

    final answers =
        docs
            .map(
              (doc) =>
                  AnswerDetailModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();

    answers.sort((a, b) => a.id.compareTo(b.id));

    return answers;
  }

  Future<ReviewResultModel> buildResultFromSession(
    SessionModel session,
    List<AnswerDetailModel> answers,
  ) async {
    final passage = await _passageForSession(session);
    final passageTitle = passage?.title.trim() ?? '';
    final passageContent = _passageContent(passage);

    return ReviewResultModel(
      id: session.id,
      exerciseId:
          _hasValue(session.practiceSetId) ? session.practiceSetId : session.id,
      taskTypeId: session.taskTypeId,
      title:
          session.mode.isEmpty
              ? 'Practice result'
              : '${session.skill} ${session.mode}',
      skill: session.skill,
      passageTitle:
          passageTitle.isNotEmpty
              ? passageTitle
              : _firstValue(answers.map((answer) => answer.passageTitle)),
      passageContent:
          passageContent.isNotEmpty
              ? passageContent
              : _firstValue(
                answers.map(
                  (answer) =>
                      answer.passageContent ??
                      answer.passageExcerpt ??
                      answer.transcriptExcerpt,
                ),
              ),
      timeTakenSeconds: session.timeSpentSeconds ?? 0,
      questions: [
        for (var index = 0; index < answers.length; index++)
          ReviewQuestionResultModel(
            id: index + 1,
            answerId: answers[index].id,
            sessionId: session.id,
            text: answers[index].questionText,
            userAnswer: answers[index].userAnswer,
            correctAnswer: answers[index].correctAnswer,
            isCorrectOverride: answers[index].isCorrect,
            whyWrong:
                answers[index].whyWrong.isNotEmpty
                    ? answers[index].whyWrong
                    : answers[index].explanation,
            cluePhrase: answers[index].cluePhrase,
            clueEvidence:
                answers[index].clueEvidence.isNotEmpty
                    ? answers[index].clueEvidence
                    : answers[index].clueMapping,
            clueExplanation: '',
            aiReviewStatus: answers[index].aiReviewStatus,
            aiReview: answers[index].aiReview,
            aiReviewError: answers[index].aiReviewError,
          ),
      ],
    );
  }

  Future<PracticePassageModel?> _passageForSession(SessionModel session) async {
    if (session.skill.trim().toLowerCase() != 'reading') return null;
    if (!_hasValue(session.practiceSetId)) return null;

    try {
      final docs = await _firestoreService.queryDocuments(
        FirestoreCollections.practicePassages,
        filters: [
          FirestoreQueryFilter(
            field: 'practice_set_id',
            isEqualTo: session.practiceSetId,
          ),
          const FirestoreQueryFilter(
            field: 'status',
            isEqualTo: ContentStatus.published,
          ),
        ],
      );

      final passages =
          docs
              .map(
                (doc) => PracticePassageModel.fromFirestore(
                  id: doc.id,
                  data: doc.data,
                ),
              )
              .toList();

      passages.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

      return passages.isEmpty ? null : passages.first;
    } catch (_) {
      return null;
    }
  }

  String _passageContent(PracticePassageModel? passage) {
    if (passage == null) return '';

    final passageText = passage.passageText.trim();
    if (passageText.isNotEmpty) return passageText;

    return passage.paragraphs
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .join('\n\n');
  }

  Future<ReviewResultModel?> buildResult({
    required String exerciseId,
    required Map<int, String> answers,
    required int timeTakenSeconds,
  }) async {
    if (!_enableMockFallback) return null;
    return null;
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  String _firstValue(Iterable<String?> values) {
    for (final value in values) {
      if (_hasValue(value)) return value!.trim();
    }

    return '';
  }
}
