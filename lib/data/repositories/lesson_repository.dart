import '../../core/constants/content_status.dart';
import '../../core/constants/firestore_collections.dart';
import '../models/exercise_model.dart';
import '../models/lesson_model.dart';
import '../models/lesson_resource_model.dart';
import '../models/task_model.dart';
import '../models/task_type_detail_model.dart';
import '../services/firebase/firestore_service.dart';

class LessonRepository {
  LessonRepository(this._firestoreService);

  final FirestoreService _firestoreService;

  static const bool _enableMockFallback = false;

  Future<List<TaskModel>> getTaskTypes() => getPublishedTaskTypes();

  Future<List<TaskModel>> getPublishedTaskTypes() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.taskTypes,
      filters: const [
        FirestoreQueryFilter(
          field: 'status',
          isEqualTo: ContentStatus.published,
        ),
      ],
    );
    final publishedLessonCounts = await _publishedLessonCountsOrNull();
    final taskTypes =
        docs.map((doc) {
          final data = doc.data;
          final legacyLessonCount = _intFrom(
            data['lesson_count'] ?? data['lessonCount'],
          );
          return TaskModel(
            id: doc.id,
            title: data['title'] as String? ?? '',
            skill: data['skill'] as String? ?? '',
            lessonCount: publishedLessonCounts?[doc.id] ?? legacyLessonCount,
            level: data['level'] as String? ?? '',
            mastery: _normalizedMastery(data['mastery']),
            description: data['description'] as String? ?? '',
          );
        }).toList();
    taskTypes.sort((a, b) {
      final levelCompare = _difficultyRank(
        a.level,
      ).compareTo(_difficultyRank(b.level));
      if (levelCompare != 0) return levelCompare;
      return a.title.compareTo(b.title);
    });
    return taskTypes;
  }

  Future<TaskModel?> getPublishedTaskTypeById(String id) async {
    if (!_hasValue(id)) return null;
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.taskTypes,
      id: id,
    );
    if (data == null || data['status'] != ContentStatus.published) return null;
    final legacyLessonCount = _intFrom(
      data['lesson_count'] ?? data['lessonCount'],
    );
    return TaskModel(
      id: id,
      title: data['title'] as String? ?? '',
      skill: data['skill'] as String? ?? '',
      lessonCount: await _publishedLessonCountOrFallback(id, legacyLessonCount),
      level: data['level'] as String? ?? '',
      mastery: _normalizedMastery(data['mastery']),
      description: data['description'] as String? ?? '',
    );
  }

  Future<List<LessonModel>> getLessons({String? taskTypeId}) async {
    if (taskTypeId == null) return getAllLessons();
    return getPublishedLessonsByTaskType(taskTypeId);
  }

  Future<List<LessonModel>> getAdminLessons({String? taskTypeId}) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessons,
      filters: [
        if (_hasValue(taskTypeId))
          FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
      ],
    );
    final lessons =
        docs
            .map((doc) => LessonModel.fromFirestore(id: doc.id, data: doc.data))
            .toList();
    lessons.sort(_sortLessonsForAdmin);
    return lessons;
  }

  Future<List<LessonModel>> getAdminLessonsByTaskType(String taskTypeId) {
    return getAdminLessons(taskTypeId: taskTypeId);
  }

  Future<List<LessonModel>> getAllLessons() async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessons,
      filters: const [
        FirestoreQueryFilter(
          field: 'status',
          isEqualTo: ContentStatus.published,
        ),
      ],
    );
    final lessons =
        docs
            .map((doc) => LessonModel.fromFirestore(id: doc.id, data: doc.data))
            .toList();
    lessons.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return lessons;
  }

  Future<List<LessonModel>> getLessonsByTaskType(String taskTypeId) =>
      getPublishedLessonsByTaskType(taskTypeId);

  Future<List<LessonModel>> getPublishedLessonsByTaskType(
    String taskTypeId,
  ) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessons,
      filters: [
        const FirestoreQueryFilter(
          field: 'status',
          isEqualTo: ContentStatus.published,
        ),
        FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
      ],
    );
    final lessons =
        docs
            .map((doc) => LessonModel.fromFirestore(id: doc.id, data: doc.data))
            .toList();
    lessons.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return lessons;
  }

  Future<List<LessonResourceModel>> getLessonResources({
    String? lessonId,
    String? taskTypeId,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessonResources,
      filters: [
        const FirestoreQueryFilter(
          field: 'status',
          isEqualTo: ContentStatus.published,
        ),
        if (_hasValue(lessonId))
          FirestoreQueryFilter(field: 'lesson_id', isEqualTo: lessonId),
        if (_hasValue(taskTypeId))
          FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
      ],
    );
    final resources =
        docs
            .map(
              (doc) =>
                  LessonResourceModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    resources.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return resources;
  }

  Future<List<LessonResourceModel>> getPublishedResourcesByTaskType(
    String taskTypeId,
  ) {
    return getLessonResources(taskTypeId: taskTypeId);
  }

  Future<List<LessonResourceModel>> getPublishedResourcesByLesson(
    String lessonId,
  ) {
    return getLessonResources(lessonId: lessonId);
  }

  Future<List<LessonResourceModel>> getAdminLessonResources({
    String? lessonId,
    String? taskTypeId,
  }) async {
    final docs = await _firestoreService.queryDocuments(
      FirestoreCollections.lessonResources,
      filters: [
        if (_hasValue(lessonId))
          FirestoreQueryFilter(field: 'lesson_id', isEqualTo: lessonId),
        if (_hasValue(taskTypeId))
          FirestoreQueryFilter(field: 'task_type_id', isEqualTo: taskTypeId),
      ],
    );
    final resources =
        docs
            .map(
              (doc) =>
                  LessonResourceModel.fromFirestore(id: doc.id, data: doc.data),
            )
            .toList();
    resources.sort(_sortResourcesForAdmin);
    return resources;
  }

  Future<List<LessonResourceModel>> getAdminLessonResourcesByLesson(
    String lessonId,
  ) {
    return getAdminLessonResources(lessonId: lessonId);
  }

  Future<List<LessonResourceModel>> getAdminLessonResourcesByTaskType(
    String taskTypeId,
  ) {
    return getAdminLessonResources(taskTypeId: taskTypeId);
  }

  Future<LessonModel?> getLessonById(String id) async {
    final data = await _firestoreService.getDocument(
      collection: FirestoreCollections.lessons,
      id: id,
    );
    if (data == null) return null;
    return LessonModel.fromFirestore(id: id, data: data);
  }

  Future<LessonModel?> getPublishedLessonById(String id) async {
    final lesson = await getLessonById(id);
    if (lesson == null || lesson.status != ContentStatus.published) {
      return null;
    }
    return lesson;
  }

  Future<TaskTypeDetailModel?> getTaskTypeDetail(String taskTypeId) async {
    final task = await getPublishedTaskTypeById(taskTypeId);
    if (task == null) return null;
    final lessons = await getPublishedLessonsByTaskType(task.id);
    final resources = await getPublishedResourcesByTaskType(task.id);
    final strategy =
        resources
            .where((item) => item.type == LessonResourceType.strategy)
            .toList();
    final traps =
        resources
            .where((item) => item.type == LessonResourceType.trap)
            .toList();
    final example = resources.firstWhere(
      (item) => item.type == LessonResourceType.workedExample,
      orElse:
          () => const LessonResourceModel(
            id: '',
            lessonId: '',
            taskTypeId: '',
            type: LessonResourceType.workedExample,
            title: '',
          ),
    );

    return TaskTypeDetailModel(
      task: task,
      overview:
          task.description.isNotEmpty
              ? task.description
              : 'Practice this IELTS task type with guided lessons and examples.',
      strategySteps:
          strategy
              .asMap()
              .entries
              .map(
                (entry) => StudyStepModel(
                  number: '${entry.key + 1}',
                  title: entry.value.title,
                  description: entry.value.content,
                ),
              )
              .toList(),
      commonTraps:
          traps
              .map(
                (item) => CommonTrapModel(
                  title: item.title,
                  description: item.content,
                ),
              )
              .toList(),
      workedExample: WorkedExampleModel(
        passage: example.content,
        question:
            example.exampleQuestion.trim().isNotEmpty
                ? example.exampleQuestion
                : example.title,
        answer: example.correctAnswer,
        explanation: example.explanation,
      ),
      lessons: lessons,
    );
  }

  Future<ExerciseSetModel> getExerciseSet({
    String? exerciseId,
    String? lessonId,
    String? taskTypeId,
  }) async {
    if (!_enableMockFallback) {
      throw StateError(
        'Learner exercise data is loaded by PracticeRepository.',
      );
    }
    throw StateError('Mock fallback is disabled.');
  }

  Future<void> createLesson(LessonModel model) {
    final now = DateTime.now();
    final id = _idOrGenerated(model.id, 'lesson');
    return _firestoreService.setDocument(
      collection: FirestoreCollections.lessons,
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

  Future<void> updateLesson(String id, LessonModel model) {
    return updateLessonFields(id, model.copyWith(id: id).toFirestore());
  }

  Future<void> updateLessonFields(String id, Map<String, dynamic> data) {
    return _firestoreService.updateDocument(
      collection: FirestoreCollections.lessons,
      id: id,
      data: {...data, 'id': id, 'updated_at': DateTime.now().toIso8601String()},
    );
  }

  Future<void> publishLesson(String id) async {
    final model = await getLessonById(id);
    if (model == null) throw StateError('Lesson not found.');
    _validatePublish(model);
    return updateLessonFields(id, {
      'status': ContentStatus.published,
      'validation_status': 'valid',
    });
  }

  Future<void> archiveLesson(String id) {
    return updateLessonFields(id, {'status': ContentStatus.archived});
  }

  Future<void> deleteDraftLesson(String id) async {
    final model = await getLessonById(id);
    if (model == null) return;
    if (model.status != ContentStatus.draft) {
      throw StateError('Only draft lessons can be deleted.');
    }
    return _firestoreService.deleteDocument(
      collection: FirestoreCollections.lessons,
      id: id,
    );
  }

  void _validatePublish(LessonModel model) {
    if (model.taskTypeId.trim().isEmpty ||
        model.objective.trim().isEmpty ||
        (model.durationMinutes ?? 0) <= 0) {
      throw StateError(
        'Lesson needs task type, objective, and duration before publishing.',
      );
    }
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

  double _normalizedMastery(Object? value) {
    final parsed = _doubleFrom(value);
    if (parsed.isNaN || parsed.isInfinite) return 0;
    final normalized = parsed > 1 ? parsed / 100 : parsed;
    return normalized.clamp(0.0, 1.0).toDouble();
  }

  Future<Map<String, int>?> _publishedLessonCountsOrNull() async {
    try {
      final docs = await _firestoreService.queryDocuments(
        FirestoreCollections.lessons,
        filters: const [
          FirestoreQueryFilter(
            field: 'status',
            isEqualTo: ContentStatus.published,
          ),
        ],
      );
      final counts = <String, int>{};
      for (final doc in docs) {
        final taskTypeId = _stringFrom(
          doc.data['task_type_id'] ?? doc.data['taskTypeId'],
        );
        if (_hasValue(taskTypeId)) {
          counts.update(taskTypeId, (value) => value + 1, ifAbsent: () => 1);
        }
      }
      return counts;
    } catch (_) {
      return null;
    }
  }

  Future<int> _publishedLessonCountOrFallback(
    String taskTypeId,
    int fallback,
  ) async {
    try {
      return (await getPublishedLessonsByTaskType(taskTypeId)).length;
    } catch (_) {
      return fallback;
    }
  }

  String _stringFrom(Object? value) => value is String ? value : '';

  int _difficultyRank(String level) {
    switch (level.trim().toLowerCase()) {
      case 'beginner':
        return 0;
      case 'intermediate':
        return 1;
      case 'advanced':
        return 2;
      default:
        return 99;
    }
  }

  int _sortLessonsForAdmin(LessonModel a, LessonModel b) {
    final taskTypeCompare = a.taskTypeId.compareTo(b.taskTypeId);
    if (taskTypeCompare != 0) return taskTypeCompare;
    final orderCompare = a.orderIndex.compareTo(b.orderIndex);
    if (orderCompare != 0) return orderCompare;
    return _latestDate(b).compareTo(_latestDate(a));
  }

  int _sortResourcesForAdmin(LessonResourceModel a, LessonResourceModel b) {
    final taskTypeCompare = a.taskTypeId.compareTo(b.taskTypeId);
    if (taskTypeCompare != 0) return taskTypeCompare;
    final lessonCompare = a.lessonId.compareTo(b.lessonId);
    if (lessonCompare != 0) return lessonCompare;
    final orderCompare = a.orderIndex.compareTo(b.orderIndex);
    if (orderCompare != 0) return orderCompare;
    return _latestDate(b).compareTo(_latestDate(a));
  }

  DateTime _latestDate(dynamic model) {
    return model.updatedAt ??
        model.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  String _idOrGenerated(String id, String prefix) {
    final trimmed = id.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}';
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
