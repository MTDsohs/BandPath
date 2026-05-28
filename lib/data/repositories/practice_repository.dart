import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../../core/constants/firestore_paths.dart';
import '../models/answer_model.dart';
import '../models/exercise_model.dart';
import '../models/listening_section_model.dart';
import '../models/practice_passage_model.dart';
import '../models/practice_session_model.dart';
import '../models/practice_set_model.dart';
import '../models/question_model.dart';
import '../services/firebase/firestore_service.dart';
import 'auth_repository.dart';

class PracticeRepositoryException implements Exception {
  const PracticeRepositoryException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

class PracticeRepository {
  PracticeRepository(this._firestoreService, this._authRepository);

  final FirestoreService _firestoreService;
  final AuthRepository _authRepository;

  Future<List<String>> getModes() async {
    final sets = await getPracticeSets();
    final modes =
        sets
            .map((item) => PracticeSetModes.normalize(item.modeDefault))
            .where((item) => item.trim().isNotEmpty)
            .toSet()
            .toList();
    modes.sort();
    return modes;
  }

  Future<List<PracticeSetModel>> getPracticeSets({
    String? skill,
    String? setType,
    String? part,
    String? modeDefault,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.practiceSets,
      filters: [
        const FirestoreQueryFilter(
          field: 'status',
          isEqualTo: ContentStatus.published,
        ),
        if (_hasValue(skill))
          FirestoreQueryFilter(field: 'skill', isEqualTo: skill),
        if (_hasValue(setType))
          FirestoreQueryFilter(field: 'set_type', isEqualTo: setType),
        if (_hasValue(part))
          FirestoreQueryFilter(field: 'part', isEqualTo: part),
        if (_hasValue(modeDefault))
          FirestoreQueryFilter(field: 'mode_default', isEqualTo: modeDefault),
      ],
    );
    var sets =
        docs
            .map(
              (doc) =>
                  PracticeSetModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();

    if (sets.isEmpty) {
      sets = await _getLegacyPracticeSets(
        skill: skill,
        setType: setType,
        part: part,
        modeDefault: modeDefault,
      );
    }

    sets.sort((a, b) => a.title.compareTo(b.title));
    return sets;
  }

  Future<ExerciseSetModel?> getLearnerExerciseSet({
    String? practiceSetId,
    String? taskTypeId,
    String? skill,
    String? setType,
    String? part,
  }) async {
    PracticeSetModel? set;
    if (_hasValue(practiceSetId)) {
      final data = await _firestoreService.getDocument(
        collection: FirestoreCollections.practiceSets,
        id: practiceSetId!,
      );
      if (data != null) {
        final candidate = PracticeSetModel.fromFirestore(
          id: practiceSetId,
          data: data,
        );
        if (candidate.status == ContentStatus.published) set = candidate;
      }
    }

    if (set == null) {
      final sets = await getPracticeSets(
        skill: skill,
        setType: setType,
        part: part,
      );
      if (sets.isEmpty) return null;
      set = sets.firstWhere(
        (item) => !_hasValue(taskTypeId) || item.taskTypeId == taskTypeId,
        orElse: () => sets.first,
      );
    }
    return _exerciseFromPracticeSet(set);
  }

  Future<List<PracticeSetModel>> _getLegacyPracticeSets({
    String? skill,
    String? setType,
    String? part,
    String? modeDefault,
  }) async {
    try {
      final docs = await _firestoreService.queryDocuments(
        FirestoreCollections.practiceSets,
        filters: [
          const FirestoreQueryFilter(
            field: 'status',
            isEqualTo: ContentStatus.published,
          ),
          if (_hasValue(skill))
            FirestoreQueryFilter(field: 'skill', isEqualTo: skill),
        ],
      );
      return docs
          .map(
            (doc) => PracticeSetModel.fromFirestore(id: doc.id, data: doc.data),
          )
          .where(
            (item) => _matchesPracticeSetFilter(
              item,
              skill: skill,
              setType: setType,
              part: part,
              modeDefault: modeDefault,
              allowMissingPart: true,
            ),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  bool _matchesPracticeSetFilter(
    PracticeSetModel item, {
    String? skill,
    String? setType,
    String? part,
    String? modeDefault,
    bool allowMissingPart = false,
  }) {
    if (_hasValue(skill) && item.skill != skill) return false;
    if (_hasValue(setType) && item.setType != setType) return false;
    if (_hasValue(part) &&
        item.part != part &&
        !(allowMissingPart && item.part.isEmpty)) {
      return false;
    }
    if (_hasValue(modeDefault) &&
        PracticeSetModes.normalize(item.modeDefault) !=
            PracticeSetModes.normalize(modeDefault)) {
      return false;
    }
    return true;
  }

  Future<List<QuestionModel>> getQuestionsForSet(String practiceSetId) async {
    if (!_hasValue(practiceSetId)) return const [];
    final links = await _firestoreService.queryDocuments(
      FirestoreCollections.practiceSetQuestionLinks,
      filters: [
        FirestoreQueryFilter(
          field: 'practice_set_id',
          isEqualTo: practiceSetId,
        ),
      ],
      orderBy: const [FirestoreOrderBy('order_index')],
    );
    final questions = <QuestionModel>[];
    for (final link in links) {
      final questionId = link.data['question_id'] as String?;
      if (!_hasValue(questionId)) continue;
      final data = await _firestoreService.getDocument(
        collection: FirestoreCollections.questionBank,
        id: questionId!,
      );
      if (data == null) continue;
      final question = QuestionModel.fromFirestore(id: questionId, data: data);
      if (question.status == ContentStatus.published) questions.add(question);
    }
    return questions;
  }

  Future<List<PracticePassageModel>> getReadingPassagesForSet(
    String practiceSetId,
  ) async {
    try {
      final docs = await _firestoreService.queryDocuments(
        FirestoreCollections.practicePassages,
        filters: [
          const FirestoreQueryFilter(
            field: 'status',
            isEqualTo: ContentStatus.published,
          ),
          FirestoreQueryFilter(
            field: 'practice_set_id',
            isEqualTo: practiceSetId,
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
      return passages;
    } catch (_) {
      return const [];
    }
  }

  Future<List<ListeningSectionModel>> getListeningSectionsForSet(
    String practiceSetId,
  ) async {
    try {
      final docs = await _firestoreService.queryDocuments(
        FirestoreCollections.listeningSections,
        filters: [
          const FirestoreQueryFilter(
            field: 'status',
            isEqualTo: ContentStatus.published,
          ),
          FirestoreQueryFilter(
            field: 'practice_set_id',
            isEqualTo: practiceSetId,
          ),
        ],
      );
      final sections =
          docs
              .map(
                (doc) => ListeningSectionModel.fromFirestore(
                  id: doc.id,
                  data: doc.data,
                ),
              )
              .toList();
      sections.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      return sections;
    } catch (_) {
      return const [];
    }
  }

  Future<PracticeSessionModel> createSession({
    required String skill,
    required String mode,
    required String title,
    String? practiceSetId,
    String? taskTypeId,
    String? setType,
    String scope = 'Part practice',
    String? part,
    List<QuestionModel> questions = const [],
    int timeSpentSeconds = 0,
  }) async {
    final uid = _currentUidOrThrow();
    final id = 'session_${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now().toIso8601String();
    final sessionSetType = _sessionSetType(setType: setType, scope: scope);

    try {
      await _firestoreService.setDocument(
        collection: FirestoreCollections.sessions,
        id: id,
        data: {
          'id': id,
          'user_id': uid,
          'practice_set_id': practiceSetId ?? '',
          'task_type_id': taskTypeId ?? '',
          'set_type': sessionSetType,
          'skill': skill,
          'mode': mode,
          'scope': scope,
          'part': part ?? '',
          'title': title,
          'status': 'started',
          'total_questions': questions.length,
          'time_spent_seconds': timeSpentSeconds,
          'started_at': now,
          'updated_at': now,
        },
      );
    } catch (error) {
      throw PracticeRepositoryException(
        'Could not create practice session in Firestore.',
        error,
      );
    }

    return PracticeSessionModel(
      id: id,
      skill: skill,
      scope: scope,
      mode: mode,
      title: title,
      taskTypeId: taskTypeId,
      part: part,
      progress: 0,
    );
  }

  Future<void> submitSession({
    required PracticeSessionModel session,
    required List<QuestionModel> questions,
    required Map<String, String> answers,
    Map<String, bool> flags = const {},
    int timeSpentSeconds = 0,
    String? practiceSetId,
    String? passageId,
    String? passageTitle,
    String? passageContent,
    String? listeningSectionId,
    String? transcriptExcerpt,
    String? audioAssetPath,
    String? audioMimeType,
    String? audioFileName,
    int? audioSizeBytes,
    int audioDurationMs = 0,
    String audioSource = '',
  }) async {
    final uid = _currentUidOrThrow();
    final now = DateTime.now().toIso8601String();
    final answerModels = <AnswerModel>[];
    var correctCount = 0;
    for (final question in questions) {
      final value = answers[question.id] ?? '';
      final isCorrect = _isCorrectAnswer(question, value);
      if (isCorrect) correctCount++;
      answerModels.add(
        AnswerModel(
          questionId: question.id,
          value: value,
          isCorrect: isCorrect,
        ),
      );
    }

    final accuracy = questions.isEmpty ? 0.0 : correctCount / questions.length;

    try {
      final progressOperation = await _buildProgressOperation(
        uid: uid,
        skill: session.skill,
        correctCount: correctCount,
        totalQuestions: questions.length,
        timeSpentSeconds: timeSpentSeconds,
        updatedAt: now,
      );
      final taskMasteryOperation = await _buildTaskMasteryOperation(
        uid: uid,
        sessionId: session.id,
        taskTypeId: session.taskTypeId,
        skill: session.skill,
        correctCount: correctCount,
        totalQuestions: questions.length,
        accuracy: accuracy,
        updatedAt: now,
      );

      await _firestoreService.commitBatch([
        FirestoreBatchOperation.update(
          collection: FirestoreCollections.sessions,
          id: session.id,
          data: {
            'status': 'completed',
            'completed_at': now,
            'updated_at': now,
            'total_questions': questions.length,
            'correct_count': correctCount,
            'answered_count':
                answers.values.where((value) => value.trim().isNotEmpty).length,
            'accuracy': accuracy,
            'time_spent_seconds': timeSpentSeconds,
          },
        ),
        for (final answer in answerModels)
          FirestoreBatchOperation.setPath(
            path:
                '${FirestoreCollections.sessions}/${session.id}/answers/${answer.questionId}',
            data: {
              'skill': session.skill,
              'task_type_id': session.taskTypeId ?? '',
              'practice_set_id': practiceSetId ?? '',
              'passage_id': passageId ?? '',
              'passage_title': passageTitle ?? '',
              'passage_content': passageContent ?? '',
              'passage_excerpt': _excerpt(passageContent),
              'listening_section_id': listeningSectionId ?? '',
              'transcript_excerpt': _excerpt(transcriptExcerpt),
              'audio_asset_path': audioAssetPath ?? '',
              'audio_mime_type': audioMimeType ?? '',
              'audio_file_name': audioFileName ?? '',
              'audio_size_bytes': audioSizeBytes,
              'audio_duration_ms': audioDurationMs,
              'audio_source': audioSource,
              'question_id': answer.questionId,
              'question_text':
                  _questionById(questions, answer.questionId)?.text ?? '',
              'user_answer': answer.value,
              'correct_answer':
                  _questionById(questions, answer.questionId)?.correctAnswer ??
                  '',
              'is_correct': answer.isCorrect,
              'explanation':
                  _questionById(questions, answer.questionId)?.explanation ??
                  '',
              'why_wrong':
                  _questionById(questions, answer.questionId)?.explanation ??
                  '',
              'clue_phrase':
                  _questionById(questions, answer.questionId)?.cluePhrase ?? '',
              'clue_evidence':
                  _questionById(questions, answer.questionId)?.clue ?? '',
              'clue_mapping':
                  _questionById(questions, answer.questionId)?.clue ?? '',
              'flagged': flags[answer.questionId] ?? false,
              'ai_review_status': 'not_requested',
              'ai_review': null,
              'ai_review_error': null,
              'ai_review_updated_at': null,
              'created_at': now,
              'updated_at': now,
            },
          ),
        progressOperation,
        if (taskMasteryOperation != null) taskMasteryOperation,
      ]);
    } catch (error) {
      throw PracticeRepositoryException(
        'Could not submit practice session to Firestore.',
        error,
      );
    }
  }

  Future<String> submitExerciseAttempt({
    required ExerciseSetModel exercise,
    required Map<int, String> answers,
    Map<int, bool> flags = const {},
    required int timeSpentSeconds,
    String mode = PracticeSetModes.guided,
    String scope = 'Learn',
    String? setType,
    String? part,
  }) async {
    final questions = exercise.questions
        .map(
          (question) => QuestionModel(
            id: question.firestoreQuestionId,
            skill: exercise.skill,
            taskTypeId: exercise.taskTypeId,
            questionType: question.questionType,
            difficulty: QuestionDifficulties.medium,
            text: question.text,
            status: ContentStatus.published,
            options: question.options,
            correctAnswer: question.correctAnswer,
            acceptableAnswers: question.acceptableAnswers,
            wordLimit: question.wordLimit,
            hint: question.hint,
            cluePhrase: question.cluePhrase,
            clue: question.clueEvidence,
            explanation: question.whyWrong,
          ),
        )
        .toList(growable: false);

    final session = await createSession(
      skill: exercise.skill,
      mode: mode,
      title: exercise.title,
      practiceSetId: exercise.id,
      taskTypeId: exercise.taskTypeId,
      setType: setType,
      scope: scope,
      part: part,
      questions: questions,
      timeSpentSeconds: timeSpentSeconds,
    );

    await submitSession(
      session: session,
      questions: questions,
      answers: {
        for (final question in exercise.questions)
          question.firestoreQuestionId: answers[question.id] ?? '',
      },
      flags: {
        for (final question in exercise.questions)
          question.firestoreQuestionId: flags[question.id] ?? false,
      },
      timeSpentSeconds: timeSpentSeconds,
      practiceSetId: exercise.id,
      passageId: exercise.passageId,
      passageTitle: exercise.passageTitle,
      passageContent: exercise.passageContent,
      listeningSectionId: exercise.listeningSectionId,
      transcriptExcerpt: exercise.transcriptExcerpt,
      audioAssetPath: exercise.audioAssetPath,
      audioMimeType: exercise.audioMimeType,
      audioFileName: exercise.audioFileName,
      audioSizeBytes: exercise.audioSizeBytes,
      audioDurationMs: exercise.audioDurationMs,
      audioSource: exercise.audioSource,
    );

    return session.id;
  }

  Future<List<ExerciseSetModel>> getFullTestParts(String skill) async {
    var sets = await getPracticeSets(
      skill: skill,
      setType: PracticeSetTypes.fullTest,
      modeDefault: PracticeSetModes.exam,
    );

    final normalizedSkill = skill.trim().toLowerCase();

    if (normalizedSkill == 'reading') {
      sets =
          sets
              .where((set) => PracticeSetParts.reading.contains(set.part))
              .toList();
    }

    sets.sort(_compareFullTestPartSets);

    final firestoreParts = <ExerciseSetModel>[];
    for (final set in sets) {
      final exercise = await _exerciseFromPracticeSet(set);
      if (exercise != null) {
        firestoreParts.add(exercise);
      }
    }
    return firestoreParts;
  }

  int _compareFullTestPartSets(PracticeSetModel a, PracticeSetModel b) {
    final partOrder = _fullTestPartOrder(
      a.part,
    ).compareTo(_fullTestPartOrder(b.part));
    if (partOrder != 0) return partOrder;

    final titleOrder = a.title.compareTo(b.title);
    if (titleOrder != 0) return titleOrder;

    return a.id.compareTo(b.id);
  }

  int _fullTestPartOrder(String part) {
    return switch (PracticeSetParts.normalize(part)) {
      PracticeSetParts.passage1 => 1,
      PracticeSetParts.passage2 => 2,
      PracticeSetParts.passage3 => 3,
      PracticeSetParts.part1 => 1,
      PracticeSetParts.part2 => 2,
      PracticeSetParts.part3 => 3,
      PracticeSetParts.part4 => 4,
      _ => 999,
    };
  }

  Future<ExerciseSetModel?> _exerciseFromPracticeSet(
    PracticeSetModel set,
  ) async {
    final questions = await getQuestionsForSet(set.id);
    if (questions.isEmpty) return null;

    final readingPassages = await getReadingPassagesForSet(set.id);
    final listeningSections = await getListeningSectionsForSet(set.id);
    final passage = readingPassages.isEmpty ? null : readingPassages.first;
    final section = listeningSections.isEmpty ? null : listeningSections.first;

    return ExerciseSetModel(
      id: set.id,
      taskTypeId: set.taskTypeId,
      lessonId: '',
      title: set.title,
      skill: set.skill,
      questionType: set.setType,
      part: set.part,
      passageTitle: passage?.title ?? section?.title ?? set.title,
      passageContent:
          passage?.passageText ?? section?.transcript ?? set.description,
      passageId: passage?.id,
      listeningSectionId: section?.id,
      transcriptExcerpt: section?.transcript,
      audioAssetPath: section?.audioAssetPath,
      audioMimeType: section?.audioMimeType,
      audioFileName: section?.audioFileName,
      audioSizeBytes: section?.audioSizeBytes,
      audioDurationMs: section?.audioDurationMs ?? 0,
      audioSource: section?.audioSource ?? '',
      hasLegacyAudioLocalPath: section?.hasLegacyAudioLocalPath ?? false,
      hasLegacyAudioBase64: section?.hasLegacyAudioBase64 ?? false,
      durationMinutes:
          set.durationSeconds <= 0 ? 20 : (set.durationSeconds / 60).round(),
      questions: [
        for (var index = 0; index < questions.length; index++)
          ExerciseQuestionModel(
            id: index + 1,
            questionId: questions[index].id,
            questionType: questions[index].questionType,
            text: questions[index].text,
            hint: questions[index].hint,
            options: _optionsForQuestion(questions[index]),
            correctAnswer: questions[index].correctAnswer,
            acceptableAnswers: questions[index].acceptableAnswers,
            wordLimit: questions[index].wordLimit,
            whyWrong: questions[index].explanation,
            cluePhrase: questions[index].cluePhrase,
            clueEvidence: questions[index].clue,
            clueExplanation: '',
          ),
      ],
    );
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;

  bool _isCorrectAnswer(QuestionModel question, String value) {
    final normalizedValue = _normalizedAnswer(value);
    if (normalizedValue.isEmpty) return false;

    if (question.questionType == QuestionTypes.shortAnswer) {
      if (_exceedsWordLimit(value, question.wordLimit)) return false;
      final accepted =
          question.acceptableAnswers.isEmpty
              ? [question.correctAnswer]
              : question.acceptableAnswers;
      return accepted.any((answer) {
        return _normalizedAnswer(answer) == normalizedValue;
      });
    }
    return normalizedValue == _normalizedAnswer(question.correctAnswer);
  }

  bool _exceedsWordLimit(String value, int? wordLimit) {
    if (wordLimit == null || wordLimit <= 0) return false;
    final words =
        value
            .trim()
            .split(RegExp(r'\s+'))
            .where((item) => item.trim().isNotEmpty)
            .length;
    return words > wordLimit;
  }

  String _normalizedAnswer(String value) {
    return value
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((item) => item.isNotEmpty)
        .join(' ');
  }

  List<String> _optionsForQuestion(QuestionModel question) {
    if (question.options.isNotEmpty) return question.options;
    if (question.questionType == QuestionTypes.trueFalse) {
      return const ['True', 'False', 'Not Given'];
    }
    return const [];
  }

  String _excerpt(String? value) {
    final text = value?.trim() ?? '';
    if (text.length <= 6000) return text;
    return text.substring(0, 6000);
  }

  String _currentUidOrThrow() {
    final uid = _authRepository.currentUser?.uid;
    if (!_hasValue(uid)) {
      throw const PracticeRepositoryException(
        'Please log in before starting practice.',
      );
    }
    return uid!;
  }

  QuestionModel? _questionById(List<QuestionModel> questions, String id) {
    for (final question in questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  String _sessionSetType({String? setType, required String scope}) {
    if (_hasValue(setType)) return PracticeSetTypes.normalize(setType);
    final normalizedScope = scope.trim().toLowerCase();
    if (normalizedScope == 'learn') return PracticeSetTypes.miniDrill;
    if (normalizedScope == 'full test') return PracticeSetTypes.fullTest;
    return PracticeSetTypes.partPractice;
  }

  Future<FirestoreBatchOperation> _buildProgressOperation({
    required String uid,
    required String skill,
    required int correctCount,
    required int totalQuestions,
    required int timeSpentSeconds,
    required String updatedAt,
  }) async {
    final existing =
        await _firestoreService.getDocument(
          collection: FirestoreCollections.userProgress,
          id: uid,
        ) ??
        const <String, dynamic>{};

    final previousCompleted = _intFrom(
      existing['completed_sessions'] ?? existing['completedSessions'],
    );
    final completedSessions = previousCompleted + 1;
    var readingTotalCorrect = _intFrom(
      existing['reading_total_correct'] ?? existing['readingTotalCorrect'],
    );
    var readingTotalQuestions = _intFrom(
      existing['reading_total_questions'] ?? existing['readingTotalQuestions'],
    );
    var listeningTotalCorrect = _intFrom(
      existing['listening_total_correct'] ?? existing['listeningTotalCorrect'],
    );
    var listeningTotalQuestions = _intFrom(
      existing['listening_total_questions'] ??
          existing['listeningTotalQuestions'],
    );

    final normalizedSkill = skill.trim().toLowerCase();
    if (normalizedSkill == 'reading') {
      readingTotalCorrect += correctCount;
      readingTotalQuestions += totalQuestions;
    } else if (normalizedSkill == 'listening') {
      listeningTotalCorrect += correctCount;
      listeningTotalQuestions += totalQuestions;
    }

    final readingMastery =
        readingTotalQuestions > 0
            ? _ratio(readingTotalCorrect, readingTotalQuestions)
            : _normalizedProgress(
              existing['reading_mastery'] ?? existing['readingMastery'],
            );
    final listeningMastery =
        listeningTotalQuestions > 0
            ? _ratio(listeningTotalCorrect, listeningTotalQuestions)
            : _normalizedProgress(
              existing['listening_mastery'] ?? existing['listeningMastery'],
            );
    final totalSkillQuestions = readingTotalQuestions + listeningTotalQuestions;
    final overallMastery =
        totalSkillQuestions > 0
            ? _ratio(
              readingTotalCorrect + listeningTotalCorrect,
              totalSkillQuestions,
            )
            : _normalizedProgress(
              existing['overall_mastery'] ??
                  existing['overallMastery'] ??
                  existing['mastery'],
            );
    final existingMinutes = _intFrom(
      existing['minutes_this_week'] ?? existing['minutesThisWeek'],
    );
    final minutesThisWeek = existingMinutes + (timeSpentSeconds / 60).round();

    final data = <String, dynamic>{
      'uid': uid,
      'overall_mastery': overallMastery,
      'reading_mastery': readingMastery,
      'listening_mastery': listeningMastery,
      'reading_total_correct': readingTotalCorrect,
      'reading_total_questions': readingTotalQuestions,
      'listening_total_correct': listeningTotalCorrect,
      'listening_total_questions': listeningTotalQuestions,
      'completed_sessions': completedSessions,
      'minutes_this_week': minutesThisWeek,
      'study_streak':
          _intFrom(existing['study_streak'] ?? existing['studyStreak']) == 0
              ? 1
              : _intFrom(existing['study_streak'] ?? existing['studyStreak']),
      'weekly_target_hours':
          _intFrom(
                    existing['weekly_target_hours'] ??
                        existing['weeklyTargetHours'],
                  ) ==
                  0
              ? 5
              : _intFrom(
                existing['weekly_target_hours'] ??
                    existing['weeklyTargetHours'],
              ),
      'updated_at': updatedAt,
    };

    return FirestoreBatchOperation.set(
      collection: FirestoreCollections.userProgress,
      id: uid,
      data: data,
    );
  }

  Future<FirestoreBatchOperation?> _buildTaskMasteryOperation({
    required String uid,
    required String sessionId,
    required String? taskTypeId,
    required String skill,
    required int correctCount,
    required int totalQuestions,
    required double accuracy,
    required String updatedAt,
  }) async {
    final normalizedTaskTypeId = taskTypeId?.trim() ?? '';
    if (!_hasValue(normalizedTaskTypeId) || totalQuestions <= 0) return null;

    final existing =
        await _firestoreService.getDocumentByPath(
          FirestorePaths.userTaskMastery(uid, normalizedTaskTypeId),
        ) ??
        const <String, dynamic>{};

    final previousCorrect = _intFrom(
      existing['total_correct'] ?? existing['totalCorrect'],
    );
    final previousQuestions = _intFrom(
      existing['total_questions'] ?? existing['totalQuestions'],
    );
    final totalCorrect = previousCorrect + correctCount;
    final updatedTotalQuestions = previousQuestions + totalQuestions;
    final mastery =
        updatedTotalQuestions == 0 ? 0.0 : totalCorrect / updatedTotalQuestions;
    final attempts =
        _intFrom(existing['attempts'] ?? existing['attempt_count']) + 1;

    return FirestoreBatchOperation.setPath(
      path: FirestorePaths.userTaskMastery(uid, normalizedTaskTypeId),
      data: {
        'uid': uid,
        'task_type_id': normalizedTaskTypeId,
        'skill': skill,
        'mastery': mastery.clamp(0.0, 1.0),
        'attempts': attempts,
        'total_correct': totalCorrect,
        'total_questions': updatedTotalQuestions,
        'last_accuracy': accuracy.clamp(0.0, 1.0),
        'last_session_id': sessionId,
        'updated_at': updatedAt,
      },
    );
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

  double _ratio(int correct, int questions) {
    if (questions <= 0) return 0;
    return (correct / questions).clamp(0.0, 1.0).toDouble();
  }
}
