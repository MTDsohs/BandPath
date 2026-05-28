// WARNING: This script writes demo data into Cloud Firestore.
// Run it only against a Firebase dev/test project.
// Do not run it against production unless the target project is explicitly confirmed.
// The script does not delete existing data and uses set(merge: true) for all writes.
// ignore_for_file: avoid_print

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/constants/firestore_collections.dart';
import 'package:bandpath/core/constants/media_limits.dart';
import 'package:bandpath/core/utils/base64_media_helper.dart';
import 'package:bandpath/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

const _adminUid = 'demo_admin_uid';
const _activeLearnerUid = 'demo_learner_active_uid';
const _inactiveLearnerUid = 'demo_learner_inactive_uid';

const _placeholderPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII=';

const _placeholderWavBase64 =
    'UklGRiQAAABXQVZFZm10IBAAAAABAAEAESsAACJWAAACABAAZGF0YQAAAAA=';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  final seeder = AdminDemoDataSeeder(FirebaseFirestore.instance);
  await seeder.seed();
}

class AdminDemoDataSeeder {
  AdminDemoDataSeeder(this._db);

  final FirebaseFirestore _db;
  final Map<String, int> _writeCounts = <String, int>{};

  String timestamp() => DateTime.now().toUtc().toIso8601String();

  Future<void> writeDoc({
    required String collection,
    required String id,
    required Map<String, dynamic> data,
  }) async {
    _assertDemoId(id);
    await _db.collection(collection).doc(id).set(data, SetOptions(merge: true));
    _writeCounts.update(collection, (value) => value + 1, ifAbsent: () => 1);
  }

  Future<void> writeDocPath({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    final id = path.split('/').last;
    _assertDemoId(id);
    await _db.doc(path).set(data, SetOptions(merge: true));
    _writeCounts.update(
      path.split('/').take(2).join('/'),
      (value) => value + 1,
      ifAbsent: () => 1,
    );
  }

  Future<void> seed() async {
    _printWarning();
    _validateMedia();

    final now = timestamp();
    final startedAt =
        DateTime.now()
            .toUtc()
            .subtract(const Duration(minutes: 15))
            .toIso8601String();

    await _seedUsers(now);
    await _seedTaskTypes(now);
    await _seedTimerConfigs(now);
    await _seedPracticeSets(now);
    await _seedLessons(now);
    await _seedLessonResources(now);
    await _seedPracticePassages(now);
    await _seedListeningSections(now);
    await _seedQuestionBank(now);
    await _seedPracticeSetQuestionLinks(now);
    await _seedErrorLabels(now);
    await _seedReviewTemplates(now);
    await _seedErrorLessonMappings(now);
    await _seedSessions(now: now, startedAt: startedAt);
    await _seedSessionAnswers(now);
    await _seedUserProgress(now);
    await _seedQaIssues(now);
    await _seedPublishingRecords(now);
    await _seedActivityLogs(now);
    await _seedDashboardSnapshots(now);

    _printSummary();
  }

  void _printWarning() {
    print('WARNING: This script writes demo data to Firestore.');
    print('Use only on Firebase dev/test projects. Do not run on production.');
    print('All writes use set(merge: true); no deletes are performed.');
  }

  void _printSummary() {
    final total = _writeCounts.values.fold<int>(
      0,
      (currentTotal, collectionCount) => currentTotal + collectionCount,
    );
    print('Seed complete. Demo documents written: $total');
    for (final entry in _writeCounts.entries) {
      print('- ${entry.key}: ${entry.value}');
    }
  }

  void _validateMedia() {
    Base64MediaHelper.validateMediaSize(
      label: 'demo passage image',
      maxBytes: MediaLimits.firestoreBase64MaxBytes,
      base64Data: _placeholderPngBase64,
      sizeBytes: 68,
    );
    Base64MediaHelper.validateMediaSize(
      label: 'demo listening audio',
      maxBytes: MediaLimits.firestoreBase64MaxBytes,
      base64Data: _placeholderWavBase64,
      sizeBytes: 128,
    );
  }

  void _assertDemoId(String id) {
    if (!id.startsWith('demo_')) {
      throw StateError('Refusing to write non-demo document id: $id');
    }
  }

  Future<void> _seedUsers(String now) async {
    await writeDoc(
      collection: FirestoreCollections.users,
      id: _adminUid,
      data: {
        'uid': _adminUid,
        'email': 'admin@bandpath.demo',
        'displayName': 'Admin Demo',
        'fullName': null,
        'role': 'admin',
        'status': 'active',
        'targetBand': null,
        'focusSkill': null,
        'studyMinutesPerDay': null,
        'onboardingCompleted': true,
        'createdAt': now,
        'updatedAt': now,
        'lastActiveAt': now,
      },
    );

    await writeDoc(
      collection: FirestoreCollections.users,
      id: _activeLearnerUid,
      data: {
        'uid': _activeLearnerUid,
        'email': 'learner@bandpath.demo',
        'displayName': 'Alex Learner',
        'fullName': null,
        'role': 'user',
        'status': 'active',
        'targetBand': 7.0,
        'focusSkill': 'Reading',
        'studyMinutesPerDay': 45,
        'onboardingCompleted': true,
        'createdAt': now,
        'updatedAt': now,
        'lastActiveAt': now,
      },
    );

    await writeDoc(
      collection: FirestoreCollections.users,
      id: _inactiveLearnerUid,
      data: {
        'uid': _inactiveLearnerUid,
        'email': 'inactive@bandpath.demo',
        'displayName': 'Inactive Learner',
        'fullName': null,
        'role': 'user',
        'status': 'inactive',
        'targetBand': null,
        'focusSkill': null,
        'studyMinutesPerDay': null,
        'onboardingCompleted': false,
        'createdAt': now,
        'updatedAt': now,
        'lastActiveAt': now,
      },
    );
  }

  Future<void> _seedTaskTypes(String now) async {
    final items = [
      {
        'id': 'demo_task_type_tfng',
        'title': 'True / False / Not Given',
        'skill': 'Reading',
        'level': 'Intermediate',
        'lesson_count': 12,
        'mastery': 0.42,
        'description':
            'Determine whether statements agree with, contradict, or are not mentioned in the passage.',
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_task_type_mh',
        'title': 'Matching Headings',
        'skill': 'Reading',
        'level': 'Advanced',
        'lesson_count': 8,
        'mastery': 0.69,
        'description':
            'Select the most suitable heading for each paragraph from a list of options.',
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_task_type_mc',
        'title': 'Multiple Choice',
        'skill': 'Reading',
        'level': 'Core',
        'lesson_count': 6,
        'mastery': 0.60,
        'description':
            'Choose the correct answer from options based on the passage.',
        'status': ContentStatus.draft,
      },
      {
        'id': 'demo_task_type_fc',
        'title': 'Form / Note Completion',
        'skill': 'Listening',
        'level': 'Core',
        'lesson_count': 10,
        'mastery': 0.71,
        'description':
            'Fill in missing information in a form or notes while listening to a conversation.',
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_task_type_lmc',
        'title': 'Listening Multiple Choice',
        'skill': 'Listening',
        'level': 'Intermediate',
        'lesson_count': 8,
        'mastery': 0.54,
        'description':
            'Choose the correct answer from options based on a recorded conversation or monologue.',
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_task_type_ml',
        'title': 'Map / Plan Labelling',
        'skill': 'Listening',
        'level': 'Core',
        'lesson_count': 5,
        'mastery': 0.32,
        'description':
            'Label a map or plan by matching locations to descriptions heard in the recording.',
        'status': ContentStatus.archived,
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.taskTypes,
        id: item['id']! as String,
        data: {
          ...item,
          'validation_status': null,
          'created_at': now,
          'updated_at': now,
        },
      );
    }
  }

  Future<void> _seedLessons(String now) async {
    final items = [
      {
        'id': 'demo_lesson_tfng_01',
        'task_type_id': 'demo_task_type_tfng',
        'title': 'Understanding True vs. False',
        'subtitle': 'Core concept',
        'duration_label': '8 min',
        'duration_minutes': 8,
        'objective': 'Distinguish between True and False with confidence.',
        'exercise_id': 'demo_learn_drill_reading_tfng',
        'order_index': 1,
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_lesson_tfng_02',
        'task_type_id': 'demo_task_type_tfng',
        'title': 'Mastering Not Given',
        'subtitle': 'Core concept',
        'duration_label': '10 min',
        'duration_minutes': 10,
        'objective': 'Identify when information is absent from the passage.',
        'exercise_id': 'demo_learn_drill_reading_tfng',
        'order_index': 2,
        'status': ContentStatus.draft,
      },
      {
        'id': 'demo_lesson_fc_01',
        'task_type_id': 'demo_task_type_fc',
        'title': 'Predicting Answer Types',
        'subtitle': 'Core strategy',
        'duration_label': '8 min',
        'duration_minutes': 8,
        'objective':
            'Predict whether the answer is a name, number, date, place, or descriptive word.',
        'exercise_id': 'demo_learn_drill_listening_fc',
        'order_index': 1,
        'status': ContentStatus.published,
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.lessons,
        id: item['id']! as String,
        data: {
          ...item,
          'validation_status': null,
          'created_at': now,
          'updated_at': now,
          'progress': 0,
          'completed': false,
        },
      );
    }
  }

  Future<void> _seedLessonResources(String now) async {
    final items = [
      _resource(
        id: 'demo_resource_tfng_strategy_statement_first',
        taskTypeId: 'demo_task_type_tfng',
        type: 'strategy',
        title: 'Read the statement first',
        content:
            'Understand what the statement claims before scanning the passage.',
        orderIndex: 1,
      ),
      _resource(
        id: 'demo_resource_tfng_strategy_locate_section',
        taskTypeId: 'demo_task_type_tfng',
        type: 'strategy',
        title: 'Locate the relevant section',
        content:
            'Use keywords from the statement to find the matching paragraph.',
        orderIndex: 2,
      ),
      _resource(
        id: 'demo_resource_tfng_trap_false_not_given',
        taskTypeId: 'demo_task_type_tfng',
        type: 'trap',
        title: 'Confusing False with Not Given',
        content:
            'False means contradiction; Not Given means the passage does not address it.',
        orderIndex: 3,
      ),
      _resource(
        id: 'demo_resource_tfng_trap_over_interpreting',
        taskTypeId: 'demo_task_type_tfng',
        type: 'trap',
        title: 'Over-interpreting',
        content: 'Do not use outside knowledge.',
        orderIndex: 4,
      ),
      _resource(
        id: 'demo_resource_tfng_worked_example_01',
        taskTypeId: 'demo_task_type_tfng',
        type: 'worked_example',
        title: 'Exercise and stress',
        content:
            'Research shows that moderate exercise three times a week significantly reduces stress levels.',
        exampleQuestion: 'Regular physical activity has no impact on stress.',
        correctAnswer: 'False',
        explanation:
            'The passage says exercise reduces stress, which contradicts no impact.',
        orderIndex: 5,
      ),
      _resource(
        id: 'demo_resource_fc_strategy_preview_form',
        taskTypeId: 'demo_task_type_fc',
        type: 'strategy',
        title: 'Preview the form',
        content: 'Read through the form to predict what information is needed.',
        orderIndex: 1,
      ),
      _resource(
        id: 'demo_resource_fc_trap_speaker_corrections',
        taskTypeId: 'demo_task_type_fc',
        type: 'trap',
        title: 'Speaker corrections',
        content: 'The speaker may say one answer and then correct themselves.',
        orderIndex: 2,
      ),
      _resource(
        id: 'demo_resource_fc_worked_example_01',
        taskTypeId: 'demo_task_type_fc',
        type: 'worked_example',
        title: 'Corrected booking date',
        content: 'Audio says: make that the 16th of March.',
        exampleQuestion: 'Date of booking: ___',
        correctAnswer: '16th March',
        explanation:
            'The speaker initially says the 15th but corrects it to the 16th.',
        orderIndex: 3,
      ),
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.lessonResources,
        id: item['id']!,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Map<String, dynamic> _resource({
    required String id,
    required String taskTypeId,
    required String type,
    required String title,
    required String content,
    required int orderIndex,
    String exampleQuestion = '',
    String explanation = '',
    String correctAnswer = '',
  }) {
    return {
      'id': id,
      'lesson_id': '',
      'task_type_id': taskTypeId,
      'type': type,
      'title': title,
      'content': content,
      'example_question': exampleQuestion,
      'explanation': explanation,
      'correct_answer': correctAnswer,
      'order_index': orderIndex,
      'status': ContentStatus.published,
      'validation_status': null,
      'image_base64': null,
    };
  }

  Future<void> _seedPracticePassages(String now) async {
    final paragraphs = [
      'Urban farming has evolved from a fringe concept to a mainstream movement reshaping how cities think about food production. Across the globe, rooftops, abandoned lots, and vertical structures are being transformed into productive agricultural spaces.',
      'The economics of urban farming are compelling. Transportation costs drop dramatically when food is grown within city limits. A study by the Urban Agriculture Institute found that locally grown produce can reduce food miles by up to 96%, significantly cutting carbon emissions associated with food distribution.',
      'However, critics argue that urban farming cannot scale to feed entire cities. Professor Maria Chen notes that urban farms excel at supplementary production but are unlikely to replace rural farmland for staple crops.',
      'Technology is changing these limitations. Vertical farming companies use controlled-environment agriculture to grow crops year-round, using 95% less water than conventional farming. LED lighting reduces energy costs by 40% compared to earlier systems.',
      'Community benefits extend beyond food production. Urban farms create green spaces, provide educational opportunities, and strengthen neighbourhood bonds.',
      'The regulatory landscape remains complex. Some cities have begun updating planning frameworks to accommodate urban agriculture, but progress is uneven globally.',
    ];

    const readingSetIds = [
      'demo_learn_drill_reading_tfng',
      'demo_practice_reading_passage_1_guided',
      'demo_practice_reading_passage_1_timed',
      'demo_full_test_reading_exam',
    ];

    // Reading passage content is linked through practice_set_id for both
    // Learn mini drills and Practice sets. Do not put passage text in
    // practice_sets.description.
    for (final setId in readingSetIds) {
      await writeDoc(
        collection: FirestoreCollections.practicePassages,
        id: 'demo_passage_urban_farming_$setId',
        data: {
          'id': 'demo_passage_urban_farming_$setId',
          'practice_set_id': setId,
          'title': 'The Future of Urban Farming',
          'passage_text': paragraphs.join('\n\n'),
          'paragraphs': paragraphs,
          'status': ContentStatus.published,
          'validation_status': null,
          'order_index': 1,
          'image_base64': _placeholderPngBase64,
          'image_mime_type': 'image/png',
          'image_file_name': 'demo-urban-farming.png',
          'image_size_bytes': 68,
          'created_at': now,
          'updated_at': now,
        },
      );
    }
  }

  Future<void> _seedQuestionBank(String now) async {
    final items = [
      _question(
        id: 'demo_question_rq1',
        skill: 'Reading',
        taskTypeId: 'demo_task_type_tfng',
        questionType: 'true_false',
        difficulty: 'medium',
        text:
            'Urban farming is still considered a fringe concept by most cities.',
        options: ['True', 'False', 'Not Given'],
        correctAnswer: 'False',
        hint: 'Look at the opening sentence of the passage.',
        cluePhrase: 'still considered a fringe concept',
        clue: 'The first paragraph describes how urban farming has evolved.',
        explanation:
            'The passage states urban farming has evolved from a fringe concept to a mainstream movement.',
        tags: ['demo', 'tfng', 'urban_farming'],
      ),
      _question(
        id: 'demo_question_rq2',
        skill: 'Reading',
        taskTypeId: 'demo_task_type_tfng',
        questionType: 'true_false',
        difficulty: 'easy',
        text: 'Locally grown produce can reduce food miles by up to 96%.',
        options: ['True', 'False', 'Not Given'],
        correctAnswer: 'True',
        hint: 'Check the second paragraph for statistics.',
        cluePhrase: 'reduce food miles by up to 96%',
        clue:
            'A study found locally grown produce can reduce food miles by up to 96%.',
        explanation: 'The passage directly states this statistic.',
        tags: ['demo', 'tfng', 'urban_farming'],
      ),
      _question(
        id: 'demo_question_rq3',
        skill: 'Reading',
        taskTypeId: 'demo_task_type_tfng',
        questionType: 'true_false',
        difficulty: 'medium',
        text:
            'Professor Chen believes urban farms will eventually replace rural farmland.',
        options: ['True', 'False', 'Not Given'],
        correctAnswer: 'False',
        hint: "Find Professor Chen's quote.",
        cluePhrase: 'replace rural farmland',
        clue:
            'Professor Chen notes urban farms are unlikely to replace rural farmland for staple crops.',
        explanation:
            'Professor Chen says urban farms are unlikely to replace rural farmland.',
        tags: ['demo', 'tfng', 'urban_farming'],
      ),
      _question(
        id: 'demo_question_rq4',
        skill: 'Reading',
        taskTypeId: 'demo_task_type_mc',
        questionType: 'multiple_choice',
        difficulty: 'medium',
        text:
            'According to the passage, vertical farming companies use how much less water than conventional farming?',
        options: ['40%', '75%', '95%', '96%'],
        correctAnswer: '95%',
        hint: 'This statistic appears in the technology paragraph.',
        cluePhrase: 'how much less water',
        clue:
            'Vertical farming companies grow crops using 95% less water than conventional farming.',
        explanation: 'The passage states vertical farming uses 95% less water.',
        tags: ['demo', 'multiple_choice', 'urban_farming'],
      ),
      _question(
        id: 'demo_question_invalid',
        skill: 'Reading',
        taskTypeId: 'demo_task_type_mc',
        questionType: 'multiple_choice',
        difficulty: 'easy',
        text: 'Invalid demo question missing explanation.',
        options: ['A', 'B', 'C'],
        correctAnswer: 'A',
        explanation: '',
        status: ContentStatus.draft,
        validationStatus: 'failed',
        tags: ['demo', 'invalid'],
      ),
      _question(
        id: 'demo_question_lq1',
        skill: 'Listening',
        taskTypeId: 'demo_task_type_fc',
        questionType: 'short_answer',
        difficulty: 'easy',
        text: "The caller's surname is ___.",
        correctAnswer: 'Fernandez',
        acceptableAnswers: ['Fernandez', 'Maria Fernandez'],
        wordLimit: 2,
        hint: 'Listen for the spelling of the name.',
        cluePhrase: "caller's surname",
        clue: "The caller says: it's Maria Fernandez.",
        explanation: 'The caller spells out F-E-R-N-A-N-D-E-Z.',
        tags: ['demo', 'listening', 'completion'],
      ),
      _question(
        id: 'demo_question_lq2',
        skill: 'Listening',
        taskTypeId: 'demo_task_type_fc',
        questionType: 'short_answer',
        difficulty: 'easy',
        text: r'The membership costs $___ per year.',
        correctAnswer: '45',
        acceptableAnswers: ['45', '45 dollars', r'$45'],
        wordLimit: 2,
        hint: 'Listen for the annual fee amount.',
        cluePhrase: 'membership costs',
        clue: 'The librarian says the annual membership is 45 dollars.',
        explanation:
            'The librarian says the annual membership fee is 45 dollars.',
        tags: ['demo', 'listening', 'completion'],
      ),
      _question(
        id: 'demo_question_lq3',
        skill: 'Listening',
        taskTypeId: 'demo_task_type_lmc',
        questionType: 'multiple_choice',
        difficulty: 'medium',
        text: 'What form of ID does the caller offer?',
        options: [
          'Passport',
          "Driver's licence",
          'Utility bill',
          'Student card',
        ],
        correctAnswer: "Driver's licence",
        hint: 'Listen for what the caller says they can bring.',
        cluePhrase: 'form of ID',
        clue: "The caller says they can bring their driver's licence.",
        explanation: "The caller offers to bring their driver's licence.",
        tags: ['demo', 'listening', 'multiple_choice'],
      ),
    ];

    for (final item in items) {
      _validateQuestion(item);
      await writeDoc(
        collection: FirestoreCollections.questionBank,
        id: item['id']!,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Map<String, dynamic> _question({
    required String id,
    required String skill,
    required String taskTypeId,
    required String questionType,
    required String difficulty,
    required String text,
    required String correctAnswer,
    String hint = '',
    String cluePhrase = '',
    String clue = '',
    String explanation = '',
    List<String> options = const [],
    List<String> acceptableAnswers = const [],
    int? wordLimit,
    List<String> tags = const [],
    String status = ContentStatus.published,
    String? validationStatus,
  }) {
    return {
      'id': id,
      'skill': skill,
      'task_type_id': taskTypeId,
      'question_type': questionType,
      'difficulty': difficulty,
      'status': status,
      'validation_status': validationStatus,
      'text': text,
      'options': options,
      'correct_answer': correctAnswer,
      'acceptable_answers': acceptableAnswers,
      'word_limit': wordLimit,
      'hint': hint,
      'clue_phrase': cluePhrase,
      'clue': clue,
      'explanation': explanation,
      'tags': tags,
      'audio_base64': null,
      'audio_mime_type': null,
      'audio_file_name': null,
      'audio_size_bytes': null,
    };
  }

  void _validateQuestion(Map<String, dynamic> question) {
    if (question['question_type'] == 'multiple_choice') {
      final options = (question['options'] as List<String>?) ?? const [];
      if (!options.contains(question['correct_answer'])) {
        throw StateError(
          'Multiple choice correct_answer must be in options: ${question['id']}',
        );
      }
    }
  }

  Future<void> _seedListeningSections(String now) async {
    const listeningSetIds = [
      'demo_learn_drill_listening_fc',
      'demo_practice_listening_part_1_guided',
      'demo_practice_listening_part_1_timed',
      'demo_full_test_listening_exam',
    ];

    // Listening section content is linked through practice_set_id for both
    // Learn mini drills and Practice sets.
    for (final setId in listeningSetIds) {
      await writeDoc(
        collection: FirestoreCollections.listeningSections,
        id: 'demo_listening_section_library_$setId',
        data: {
          'id': 'demo_listening_section_library_$setId',
          'practice_set_id': setId,
          'title': 'Section 1: Library Membership Enquiry',
          'transcript':
              "1. Librarian: Good morning, City Library. How can I help you?\n"
              "2. Caller: Hi, I'd like to enquire about getting a library membership.\n"
              '3. Librarian: Can I start with your name?\n'
              "4. Caller: Yes, it's Maria Fernandez. That's F-E-R-N-A-N-D-E-Z.\n"
              '5. Librarian: Our annual membership is 45 dollars.\n'
              "6. Caller: I can bring my driver's licence.",
          'duration_seconds': 222,
          'audio_base64': _placeholderWavBase64,
          'audio_mime_type': 'audio/wav',
          'audio_file_name': 'demo-library-enquiry.wav',
          'audio_size_bytes': 128,
          'image_base64': null,
          'image_mime_type': null,
          'image_file_name': null,
          'image_size_bytes': null,
          'status': ContentStatus.published,
          'validation_status': null,
          'order_index': 1,
          'created_at': now,
          'updated_at': now,
        },
      );
    }
  }

  Future<void> _seedTimerConfigs(String now) async {
    final items = [
      {
        'id': 'demo_timer_reading_exam',
        'name': 'Reading Exam Timer',
        'duration_minutes': 60,
        'duration_seconds': 0,
        'mode': 'countdown',
        'is_active': true,
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_timer_listening_exam',
        'name': 'Listening Exam Timer',
        'duration_minutes': 30,
        'duration_seconds': 0,
        'mode': 'countdown',
        'is_active': true,
        'status': ContentStatus.published,
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.timerConfigs,
        id: item['id']! as String,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Future<void> _seedPracticeSets(String now) async {
    final items = [
      {
        'id': 'demo_learn_drill_reading_tfng',
        'title': 'TFNG Learn Mini Drill',
        'skill': 'Reading',
        'set_type': 'mini_drill',
        'task_type_id': 'demo_task_type_tfng',
        'part': null,
        'description': 'Short Learn drill for True/False/Not Given lessons.',
        'status': ContentStatus.published,
        'mode_default': 'guided',
        'timer_config_id': '',
        'duration_seconds': 0,
        'question_count': 2,
        'image_base64': null,
      },
      {
        'id': 'demo_practice_set_empty',
        'title': 'Empty Practice Set Validation Demo',
        'skill': 'Reading',
        'set_type': 'part_practice',
        'task_type_id': 'demo_task_type_mc',
        'part': 'passage_2',
        'description': 'Draft practice set used to demonstrate empty-set QA.',
        'status': ContentStatus.draft,
        'mode_default': 'guided',
        'timer_config_id': '',
        'duration_seconds': 0,
        'question_count': 0,
        'image_base64': null,
      },
      {
        'id': 'demo_learn_drill_listening_fc',
        'title': 'Listening Form Completion Mini Drill',
        'skill': 'Listening',
        'set_type': 'mini_drill',
        'task_type_id': 'demo_task_type_fc',
        'part': null,
        'description': 'Short Learn drill for listening form completion.',
        'status': ContentStatus.published,
        'mode_default': 'guided',
        'timer_config_id': '',
        'duration_seconds': 0,
        'question_count': 2,
        'image_base64': null,
      },
      {
        'id': 'demo_practice_reading_passage_1_guided',
        'title': 'Urban Farming Passage 1 Guided Practice',
        'skill': 'Reading',
        'set_type': 'part_practice',
        'task_type_id': 'demo_task_type_tfng',
        'part': 'passage_1',
        'description': 'Guided Reading Passage 1 practice.',
        'status': ContentStatus.published,
        'mode_default': 'guided',
        'timer_config_id': '',
        'duration_seconds': 0,
        'question_count': 4,
        'image_base64': null,
      },
      {
        'id': 'demo_practice_reading_passage_1_timed',
        'title': 'Urban Farming Passage 1 Timed Practice',
        'skill': 'Reading',
        'set_type': 'part_practice',
        'task_type_id': 'demo_task_type_tfng',
        'part': 'passage_1',
        'description': 'Timed Reading Passage 1 practice.',
        'status': ContentStatus.published,
        'mode_default': 'timed',
        'timer_config_id': 'demo_timer_reading_exam',
        'duration_seconds': 20 * 60,
        'question_count': 4,
        'image_base64': null,
      },
      {
        'id': 'demo_practice_listening_part_1_guided',
        'title': 'Library Membership Part 1 Guided Practice',
        'skill': 'Listening',
        'set_type': 'part_practice',
        'task_type_id': 'demo_task_type_fc',
        'part': 'part_1',
        'description': 'Guided Listening Part 1 practice.',
        'status': ContentStatus.published,
        'mode_default': 'guided',
        'timer_config_id': '',
        'duration_seconds': 0,
        'question_count': 3,
        'image_base64': null,
      },
      {
        'id': 'demo_practice_listening_part_1_timed',
        'title': 'Library Membership Part 1 Timed Practice',
        'skill': 'Listening',
        'set_type': 'part_practice',
        'task_type_id': 'demo_task_type_fc',
        'part': 'part_1',
        'description': 'Timed Listening Part 1 practice.',
        'status': ContentStatus.published,
        'mode_default': 'timed',
        'timer_config_id': 'demo_timer_listening_exam',
        'duration_seconds': 10 * 60,
        'question_count': 3,
        'image_base64': null,
      },
      {
        'id': 'demo_full_test_reading_exam',
        'title': 'Reading Full Test Demo',
        'skill': 'Reading',
        'set_type': 'full_test',
        'task_type_id': '',
        'part': null,
        'description': 'Exam-mode Reading full test demo set.',
        'status': ContentStatus.published,
        'mode_default': 'exam',
        'timer_config_id': 'demo_timer_reading_exam',
        'duration_seconds': 60 * 60,
        'question_count': 4,
        'image_base64': null,
      },
      {
        'id': 'demo_full_test_listening_exam',
        'title': 'Listening Full Test Demo',
        'skill': 'Listening',
        'set_type': 'full_test',
        'task_type_id': '',
        'part': null,
        'description': 'Exam-mode Listening full test demo set.',
        'status': ContentStatus.published,
        'mode_default': 'exam',
        'timer_config_id': 'demo_timer_listening_exam',
        'duration_seconds': 30 * 60,
        'question_count': 3,
        'image_base64': null,
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.practiceSets,
        id: item['id']! as String,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Future<void> _seedPracticeSetQuestionLinks(String now) async {
    final items = <Map<String, dynamic>>[];

    void addReadingLinks(String setId, String prefix, {int count = 4}) {
      final links = [
        _link(
          'demo_link_${prefix}_rq1',
          setId,
          'demo_question_rq1',
          1,
          'Urban farming is still considered a fringe concept by most cities.',
          'Reading',
          'demo_task_type_tfng',
        ),
        _link(
          'demo_link_${prefix}_rq2',
          setId,
          'demo_question_rq2',
          2,
          'Locally grown produce can reduce food miles by up to 96%.',
          'Reading',
          'demo_task_type_tfng',
        ),
        _link(
          'demo_link_${prefix}_rq3',
          setId,
          'demo_question_rq3',
          3,
          'Professor Chen believes urban farms will eventually replace rural farmland.',
          'Reading',
          'demo_task_type_tfng',
        ),
        _link(
          'demo_link_${prefix}_rq4',
          setId,
          'demo_question_rq4',
          4,
          'According to the passage, vertical farming companies use how much less water than conventional farming?',
          'Reading',
          'demo_task_type_mc',
        ),
      ];
      items.addAll(links.take(count));
    }

    void addListeningLinks(String setId, String prefix, {int count = 3}) {
      final links = [
        _link(
          'demo_link_${prefix}_lq1',
          setId,
          'demo_question_lq1',
          1,
          "The caller's surname is ___.",
          'Listening',
          'demo_task_type_fc',
        ),
        _link(
          'demo_link_${prefix}_lq2',
          setId,
          'demo_question_lq2',
          2,
          r'The membership costs $___ per year.',
          'Listening',
          'demo_task_type_fc',
        ),
        _link(
          'demo_link_${prefix}_lq3',
          setId,
          'demo_question_lq3',
          3,
          'What form of ID does the caller offer?',
          'Listening',
          'demo_task_type_lmc',
        ),
      ];
      items.addAll(links.take(count));
    }

    addReadingLinks('demo_learn_drill_reading_tfng', 'learn_reading', count: 2);
    addListeningLinks(
      'demo_learn_drill_listening_fc',
      'learn_listening',
      count: 2,
    );
    addReadingLinks(
      'demo_practice_reading_passage_1_guided',
      'reading_p1_guided',
    );
    addReadingLinks(
      'demo_practice_reading_passage_1_timed',
      'reading_p1_timed',
    );
    addListeningLinks(
      'demo_practice_listening_part_1_guided',
      'listening_p1_guided',
    );
    addListeningLinks(
      'demo_practice_listening_part_1_timed',
      'listening_p1_timed',
    );
    addReadingLinks('demo_full_test_reading_exam', 'reading_full_exam');
    addListeningLinks('demo_full_test_listening_exam', 'listening_full_exam');

    _validatePracticeSetLinkCounts(items);

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.practiceSetQuestionLinks,
        id: item['id']! as String,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Map<String, dynamic> _link(
    String id,
    String practiceSetId,
    String questionId,
    int orderIndex,
    String questionText,
    String skill,
    String taskTypeId,
  ) {
    return {
      'id': id,
      'practice_set_id': practiceSetId,
      'question_id': questionId,
      'order_index': orderIndex,
      'question_text': questionText,
      'skill': skill,
      'task_type_id': taskTypeId,
    };
  }

  void _validatePracticeSetLinkCounts(List<Map<String, dynamic>> links) {
    final counts = <String, int>{};
    for (final link in links) {
      final setId = link['practice_set_id']! as String;
      counts.update(setId, (value) => value + 1, ifAbsent: () => 1);
    }
    const expectedCounts = {
      'demo_learn_drill_reading_tfng': 2,
      'demo_learn_drill_listening_fc': 2,
      'demo_practice_reading_passage_1_guided': 4,
      'demo_practice_reading_passage_1_timed': 4,
      'demo_practice_listening_part_1_guided': 3,
      'demo_practice_listening_part_1_timed': 3,
      'demo_full_test_reading_exam': 4,
      'demo_full_test_listening_exam': 3,
    };
    for (final entry in expectedCounts.entries) {
      if (counts[entry.key] != entry.value) {
        throw StateError('Practice set question counts do not match links.');
      }
    }
  }

  Future<void> _seedErrorLabels(String now) async {
    final items = [
      _errorLabel(
        'demo_error_paraphrase_miss',
        'Paraphrase miss',
        'Reading',
        'true_false',
      ),
      _errorLabel(
        'demo_error_assumption',
        'Assumption',
        'Reading',
        'true_false',
      ),
      _errorLabel(
        'demo_error_distractor_picked',
        'Distractor picked',
        'Reading',
        'multiple_choice',
      ),
      _errorLabel(
        'demo_error_spelling_error',
        'Spelling error',
        'Listening',
        'short_answer',
      ),
      _errorLabel(
        'demo_error_not_given_confusion',
        'Not Given confusion',
        'Reading',
        'true_false',
      ),
      _errorLabel(
        'demo_error_speaker_correction_missed',
        'Speaker correction missed',
        'Listening',
        'short_answer',
      ),
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.errorLabels,
        id: item['id']! as String,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Map<String, dynamic> _errorLabel(
    String id,
    String name,
    String skill,
    String questionType,
  ) {
    return {
      'id': id,
      'name': name,
      'description': 'Demo error label for $name.',
      'skill': skill,
      'question_type': questionType,
      'severity': 'medium',
      'is_active': true,
      'status': ContentStatus.published,
    };
  }

  Future<void> _seedReviewTemplates(String now) async {
    final items = [
      {
        'id': 'demo_review_template_tfng',
        'title': 'TFNG Review Template',
        'skill': 'Reading',
        'question_type': 'true_false',
        'prompt':
            'Check whether the passage agrees, contradicts, or does not mention the statement.',
        'rubric':
            'Identify exact evidence, compare meaning, avoid outside knowledge.',
        'feedback_format':
            'Mistake type, evidence sentence, corrected reasoning, next lesson.',
        'status': ContentStatus.published,
      },
      {
        'id': 'demo_review_template_listening',
        'title': 'Listening Completion Review Template',
        'skill': 'Listening',
        'question_type': 'short_answer',
        'prompt': 'Re-listen for spelling, corrections, and exact answer type.',
        'rubric': 'Check spelling, correction phrases, and answer type.',
        'feedback_format': 'Audio clue, corrected answer, next strategy.',
        'status': ContentStatus.published,
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.reviewTemplates,
        id: item['id']!,
        data: {...item, 'created_at': now, 'updated_at': now},
      );
    }
  }

  Future<void> _seedErrorLessonMappings(String now) async {
    final items = [
      {
        'id': 'demo_mapping_paraphrase_tfng',
        'error_label_id': 'demo_error_paraphrase_miss',
        'lesson_id': 'demo_lesson_tfng_01',
        'priority': 1,
        'reason':
            'TFNG paraphrase misses should route learners to the core True vs. False lesson.',
      },
      {
        'id': 'demo_mapping_not_given_tfng',
        'error_label_id': 'demo_error_not_given_confusion',
        'lesson_id': 'demo_lesson_tfng_02',
        'priority': 1,
        'reason':
            'Not Given confusion should route learners to the Not Given lesson.',
      },
      {
        'id': 'demo_mapping_spelling_fc',
        'error_label_id': 'demo_error_spelling_error',
        'lesson_id': 'demo_lesson_fc_01',
        'priority': 1,
        'reason':
            'Listening spelling errors should route learners to answer prediction.',
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.errorLessonMappings,
        id: item['id']! as String,
        data: {
          ...item,
          'is_active': true,
          'status': ContentStatus.published,
          'created_at': now,
          'updated_at': now,
        },
      );
    }
  }

  Future<void> _seedSessions({
    required String now,
    required String startedAt,
  }) async {
    await writeDoc(
      collection: FirestoreCollections.sessions,
      id: 'demo_session_completed',
      data: {
        'id': 'demo_session_completed',
        'user_id': _activeLearnerUid,
        'practice_set_id': 'demo_practice_reading_passage_1_guided',
        'task_type_id': 'demo_task_type_tfng',
        'set_type': 'part_practice',
        'skill': 'Reading',
        'mode': 'guided',
        'scope': 'Part practice',
        'part': 'passage_1',
        'title': 'The Future of Urban Farming',
        'passage_title': 'The Future of Urban Farming',
        'status': 'completed',
        'total_questions': 4,
        'answered_count': 4,
        'correct_count': 1,
        'accuracy': 0.25,
        'time_spent_seconds': 872,
        'weakest_area': 'True / False / Not Given',
        'weakest_area_accuracy': 33,
        'was_auto_submitted': false,
        'started_at': startedAt,
        'completed_at': now,
        'updated_at': now,
      },
    );

    await writeDoc(
      collection: FirestoreCollections.sessions,
      id: 'demo_session_mini_drill_attention',
      data: {
        'id': 'demo_session_mini_drill_attention',
        'user_id': _activeLearnerUid,
        'practice_set_id': 'demo_learn_drill_reading_tfng',
        'task_type_id': 'demo_task_type_tfng',
        'set_type': 'mini_drill',
        'skill': 'Reading',
        'mode': 'guided',
        'scope': 'Learn',
        'part': '',
        'title': 'TFNG Learn Mini Drill',
        'passage_title': 'The Future of Urban Farming',
        'status': 'completed',
        'total_questions': 2,
        'answered_count': 2,
        'correct_count': 0,
        'accuracy': 0.0,
        'time_spent_seconds': 240,
        'started_at': startedAt,
        'completed_at': now,
        'updated_at': now,
      },
    );

    await writeDoc(
      collection: FirestoreCollections.sessions,
      id: 'demo_session_saved',
      data: {
        'id': 'demo_session_saved',
        'user_id': _activeLearnerUid,
        'practice_set_id': 'demo_practice_listening_part_1_guided',
        'task_type_id': 'demo_task_type_fc',
        'set_type': 'part_practice',
        'skill': 'Listening',
        'mode': 'guided',
        'scope': 'Part practice',
        'part': 'part_1',
        'title': 'Library Membership Enquiry',
        'status': 'saved',
        'total_questions': 3,
        'answered_count': 1,
        'progress': 33,
        'started_at': startedAt,
        'updated_at': now,
      },
    );
  }

  Future<void> _seedSessionAnswers(String now) async {
    final basePath =
        '${FirestoreCollections.sessions}/demo_session_completed/answers';
    final items = [
      {
        'id': 'demo_answer_001',
        'question_id': 'demo_question_rq1',
        'question_text':
            'Urban farming is still considered a fringe concept by most cities.',
        'user_answer': 'True',
        'correct_answer': 'False',
        'is_correct': false,
        'explanation':
            'The passage states urban farming has evolved from a fringe concept to a mainstream movement.',
        'why_wrong':
            'The passage says urban farming has evolved from a fringe concept to a mainstream movement.',
        'clue_phrase': 'still considered a fringe concept',
        'clue_evidence':
            'Urban farming has evolved from a fringe concept to a mainstream movement.',
        'clue_mapping': 'evolved from a fringe concept means no longer fringe.',
        'recommendation': 'Practice identifying time-shift language.',
        'related_lesson_id': 'demo_lesson_tfng_01',
        'flagged': true,
      },
      {
        'id': 'demo_answer_002',
        'question_id': 'demo_question_rq2',
        'question_text':
            'Locally grown produce can reduce food miles by up to 96%.',
        'user_answer': 'True',
        'correct_answer': 'True',
        'is_correct': true,
        'explanation': 'The passage directly states this statistic.',
        'why_wrong': '',
        'clue_phrase': '',
        'clue_evidence': '',
        'clue_mapping': '',
        'recommendation': '',
        'related_lesson_id': '',
        'flagged': false,
      },
      {
        'id': 'demo_answer_003',
        'question_id': 'demo_question_rq3',
        'question_text':
            'Professor Chen believes urban farms will eventually replace rural farmland.',
        'user_answer': 'Not Given',
        'correct_answer': 'False',
        'is_correct': false,
        'explanation':
            'Professor Chen says urban farms are unlikely to replace rural farmland.',
        'why_wrong':
            'The passage explicitly says urban farms are unlikely to replace rural farmland.',
        'clue_phrase': 'replace rural farmland',
        'clue_evidence':
            'Urban farms are unlikely to replace rural farmland for staple crops.',
        'clue_mapping': '',
        'recommendation': 'Not Given means the topic is not addressed at all.',
        'related_lesson_id': 'demo_lesson_tfng_02',
        'flagged': false,
      },
      {
        'id': 'demo_answer_004',
        'question_id': 'demo_question_rq4',
        'question_text': 'Vertical farming companies use how much less water?',
        'user_answer': '96%',
        'correct_answer': '95%',
        'is_correct': false,
        'explanation':
            'The passage states vertical farming uses 95% less water.',
        'why_wrong':
            '96% refers to food miles, while 95% refers to water savings.',
        'clue_phrase': 'how much less water',
        'clue_evidence':
            'Vertical farming companies use 95% less water than conventional farming.',
        'clue_mapping': '',
        'recommendation': 'Match each statistic to its exact context.',
        'related_lesson_id': '',
        'flagged': true,
      },
    ];

    for (final item in items) {
      final id = item['id']! as String;
      await writeDocPath(
        path: '$basePath/$id',
        data: {...item..remove('id'), 'created_at': now, 'updated_at': now},
      );
    }

    final miniDrillBasePath =
        '${FirestoreCollections.sessions}/demo_session_mini_drill_attention/answers';
    final miniDrillItems = [
      {
        'id': 'demo_answer_mini_001',
        'question_id': 'demo_question_rq1',
        'question_text':
            'Urban farming is still considered a fringe concept by most cities.',
        'user_answer': 'True',
        'correct_answer': 'False',
        'is_correct': false,
        'explanation':
            'The passage says urban farming has evolved from a fringe concept to a mainstream movement.',
        'why_wrong':
            'The phrase "has evolved" shows it is no longer only a fringe concept.',
        'clue_phrase': 'still considered a fringe concept',
        'clue_evidence':
            'Urban farming has evolved from a fringe concept to a mainstream movement.',
        'clue_mapping': '',
        'recommendation': 'Review wording that changes over time.',
        'related_lesson_id': 'demo_lesson_tfng_01',
        'flagged': true,
      },
      {
        'id': 'demo_answer_mini_002',
        'question_id': 'demo_question_rq2',
        'question_text':
            'Locally grown produce can reduce food miles by up to 96%.',
        'user_answer': 'False',
        'correct_answer': 'True',
        'is_correct': false,
        'explanation': 'The passage directly states the 96% statistic.',
        'why_wrong':
            'The statement matches the statistic in the second paragraph.',
        'clue_phrase': 'reduce food miles by up to 96%',
        'clue_evidence':
            'Locally grown produce can reduce food miles by up to 96%.',
        'clue_mapping': '',
        'recommendation': 'Check exact number matches before answering.',
        'related_lesson_id': 'demo_lesson_tfng_01',
        'flagged': false,
      },
    ];

    for (final item in miniDrillItems) {
      final id = item['id']! as String;
      await writeDocPath(
        path: '$miniDrillBasePath/$id',
        data: {...item..remove('id'), 'created_at': now, 'updated_at': now},
      );
    }
  }

  Future<void> _seedUserProgress(String now) async {
    await writeDoc(
      collection: FirestoreCollections.userProgress,
      id: _activeLearnerUid,
      data: {
        'uid': _activeLearnerUid,
        'overall_mastery': 0.56,
        'reading_mastery': 0.575,
        'listening_mastery': 0.50,
        'reading_total_correct': 23,
        'reading_total_questions': 40,
        'listening_total_correct': 5,
        'listening_total_questions': 10,
        'study_streak': 4,
        'minutes_this_week': 46,
        'completed_sessions': 4,
        'averageAccuracy': 72,
        'updated_at': now,
      },
    );

    final taskMasteryItems = [
      {
        'task_type_id': 'demo_task_type_tfng',
        'skill': 'Reading',
        'mastery': 0.70,
        'attempts': 2,
        'total_correct': 14,
        'total_questions': 20,
        'last_accuracy': 0.80,
        'last_session_id': '',
      },
      {
        'task_type_id': 'demo_task_type_mh',
        'skill': 'Reading',
        'mastery': 0.45,
        'attempts': 1,
        'total_correct': 9,
        'total_questions': 20,
        'last_accuracy': 0.45,
        'last_session_id': '',
      },
      {
        'task_type_id': 'demo_task_type_fc',
        'skill': 'Listening',
        'mastery': 0.50,
        'attempts': 1,
        'total_correct': 5,
        'total_questions': 10,
        'last_accuracy': 0.50,
        'last_session_id': '',
      },
    ];

    for (final item in taskMasteryItems) {
      final taskTypeId = item['task_type_id'] as String;
      await writeDocPath(
        path:
            '${FirestoreCollections.userProgress}/$_activeLearnerUid/'
            '${FirestoreCollections.taskMastery}/$taskTypeId',
        data: {'uid': _activeLearnerUid, ...item, 'updated_at': now},
      );
    }
  }

  Future<void> _seedQaIssues(String now) async {
    await writeDoc(
      collection: FirestoreCollections.qaIssues,
      id: 'demo_qa_issue_question_missing_explanation',
      data: {
        'id': 'demo_qa_issue_question_missing_explanation',
        'entity_type': FirestoreCollections.questionBank,
        'entity_id': 'demo_question_invalid',
        'title': 'Question missing explanation',
        'description': 'Demo invalid question is missing explanation.',
        'status': 'open',
        'severity': 'high',
        'validation_status': 'failed',
        'created_by': _adminUid,
        'resolved_by': '',
        'created_at': now,
        'updated_at': now,
        'resolved_at': null,
      },
    );
  }

  Future<void> _seedPublishingRecords(String now) async {
    final items = [
      {
        'id': 'demo_publish_task_type_tfng',
        'entity_type': FirestoreCollections.taskTypes,
        'entity_id': 'demo_task_type_tfng',
        'action': 'publish',
        'target_status': ContentStatus.published,
        'previous_status': ContentStatus.ready,
        'validation_status': 'success',
        'actor_id': _adminUid,
        'actor_email': 'admin@bandpath.demo',
        'note': 'Published demo TFNG task type.',
      },
      {
        'id': 'demo_archive_task_type_ml',
        'entity_type': FirestoreCollections.taskTypes,
        'entity_id': 'demo_task_type_ml',
        'action': 'archive',
        'target_status': ContentStatus.archived,
        'previous_status': ContentStatus.published,
        'validation_status': 'success',
        'actor_id': _adminUid,
        'actor_email': 'admin@bandpath.demo',
        'note': 'Archived demo map labelling task type.',
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.publishingRecords,
        id: item['id']!,
        data: {...item, 'created_at': now},
      );
    }
  }

  Future<void> _seedActivityLogs(String now) async {
    final items = [
      {
        'id': 'demo_activity_update_user_status',
        'actor_id': _adminUid,
        'actor_email': 'admin@bandpath.demo',
        'action': 'update_user_status',
        'entity_type': FirestoreCollections.users,
        'entity_id': _inactiveLearnerUid,
        'message': 'Admin changed learner status for demo.',
        'metadata': {'from': 'active', 'to': 'inactive'},
      },
      {
        'id': 'demo_activity_create_question',
        'actor_id': _adminUid,
        'actor_email': 'admin@bandpath.demo',
        'action': 'create_question',
        'entity_type': FirestoreCollections.questionBank,
        'entity_id': 'demo_question_rq1',
        'message': 'Admin created demo reading question.',
        'metadata': {'skill': 'Reading', 'question_type': 'true_false'},
      },
    ];

    for (final item in items) {
      await writeDoc(
        collection: FirestoreCollections.activityLogs,
        id: item['id']! as String,
        data: {...item, 'created_at': now},
      );
    }
  }

  Future<void> _seedDashboardSnapshots(String now) async {
    await writeDoc(
      collection: FirestoreCollections.dashboardSnapshots,
      id: 'demo_dashboard_snapshot_today',
      data: {
        'id': 'demo_dashboard_snapshot_today',
        'total_users': 2,
        'active_users': 1,
        'completed_sessions': 3,
        'average_accuracy': 72,
        'open_qa_issues': 1,
        'weakest_skill': 'Listening',
        'weakest_task_type': 'Map / Plan Labelling',
        'createdAt': now,
        'created_at': now,
      },
    );
  }
}
