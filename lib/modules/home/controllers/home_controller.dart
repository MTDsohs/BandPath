import 'package:get/get.dart';

import '../../../data/models/progress_model.dart';
import '../../../data/models/session_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/lesson_repository.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/repositories/user_repository.dart';

class HomeController extends GetxController {
  HomeController(
    this._lessonRepository,
    this._progressRepository,
    this._authRepository,
    this._userRepository,
  );

  final LessonRepository _lessonRepository;
  final ProgressRepository _progressRepository;
  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  static const double _needsAttentionThreshold = 0.7;

  final isLoading = true.obs;
  final progress = Rxn<ProgressModel>();
  final taskTypes = <TaskModel>[].obs;
  final focusSkill = 'Reading'.obs;
  final continueTask = Rxn<TaskModel>();
  final recommendedTasks = <TaskModel>[].obs;
  final needAttentionTask = Rxn<TaskModel>();

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    try {
      progress.value = await _progressRepository.getProgress();
      await _loadFocusSkill();
      final loadedTaskTypes = await _lessonRepository.getTaskTypes();
      final summaries = await _loadTaskMasterySummaries(loadedTaskTypes);
      final personalizedTaskTypes = _withPersonalMastery(
        loadedTaskTypes,
        summaries,
      );
      taskTypes.value = personalizedTaskTypes;
      await _loadContinueTask(personalizedTaskTypes);
      _loadNeedAttention(personalizedTaskTypes, summaries);
      recommendedTasks.value = _buildRecommendedTasks(
        personalizedTaskTypes,
        summaries,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<Map<String, TaskMasterySummary>> _loadTaskMasterySummaries(
    List<TaskModel> loadedTaskTypes,
  ) async {
    try {
      return await _progressRepository.getTaskTypeMasterySummaries(
        loadedTaskTypes.map((task) => task.id),
      );
    } catch (_) {
      return const {};
    }
  }

  Future<void> _loadFocusSkill() async {
    focusSkill.value = 'Reading';
    final uid = _authRepository.currentUser?.uid;
    if (uid == null || uid.trim().isEmpty) return;
    try {
      final profile = await _userRepository.getUser(uid);
      focusSkill.value = _normalizedSkill(profile?.focusSkill);
    } catch (_) {}
  }

  Future<void> _loadContinueTask(List<TaskModel> loadedTaskTypes) async {
    try {
      final session = await _progressRepository.getLatestActiveTaskSession();
      continueTask.value = await _taskForSession(session, loadedTaskTypes);
    } catch (_) {
      continueTask.value = null;
    }
  }

  void _loadNeedAttention(
    List<TaskModel> loadedTaskTypes,
    Map<String, TaskMasterySummary> summaries,
  ) {
    TaskModel? selected;
    TaskMasterySummary? selectedSummary;

    for (final task in loadedTaskTypes) {
      final summary = summaries[task.id];
      if (summary == null || !summary.hasMeasuredAttempts) continue;
      if (summary.mastery >= _needsAttentionThreshold) continue;
      if (selectedSummary == null ||
          summary.mastery < selectedSummary.mastery) {
        selected = task;
        selectedSummary = summary;
      }
    }

    needAttentionTask.value = selected;
  }

  Future<TaskModel?> _taskForSession(
    SessionModel? session,
    List<TaskModel> loadedTaskTypes,
  ) async {
    if (session == null || session.taskTypeId.trim().isEmpty) return null;
    for (final task in loadedTaskTypes) {
      if (task.id == session.taskTypeId) return task;
    }
    return _lessonRepository.getPublishedTaskTypeById(session.taskTypeId);
  }

  List<TaskModel> _withPersonalMastery(
    List<TaskModel> tasks,
    Map<String, TaskMasterySummary> summaries,
  ) {
    if (tasks.isEmpty) return tasks;
    return tasks
        .map((task) => task.copyWith(mastery: summaries[task.id]?.mastery ?? 0))
        .toList();
  }

  List<TaskModel> _buildRecommendedTasks(
    List<TaskModel> loadedTaskTypes,
    Map<String, TaskMasterySummary> summaries,
  ) {
    final selected = <TaskModel>[];
    final excludedIds = <String>{
      if (continueTask.value != null) continueTask.value!.id,
      if (needAttentionTask.value != null) needAttentionTask.value!.id,
    };

    for (final skill in _preferredSkills()) {
      final candidate = _firstUnattemptedTask(
        loadedTaskTypes,
        summaries,
        skill: skill,
        excludedIds: excludedIds,
      );
      _addRecommendedTask(candidate, selected, excludedIds);
    }

    for (final skill in _preferredSkills()) {
      if (selected.length >= 2) break;
      final candidate = _lowestMasteryTask(
        loadedTaskTypes,
        summaries,
        skill: skill,
        excludedIds: excludedIds,
      );
      _addRecommendedTask(candidate, selected, excludedIds);
    }

    if (selected.length < 2) {
      _addRecommendedTask(
        _firstUnattemptedTask(
          loadedTaskTypes,
          summaries,
          excludedIds: excludedIds,
        ),
        selected,
        excludedIds,
      );
    }

    if (selected.length < 2) {
      _addRecommendedTask(
        _lowestMasteryTask(
          loadedTaskTypes,
          summaries,
          excludedIds: excludedIds,
        ),
        selected,
        excludedIds,
      );
    }

    return selected;
  }

  TaskModel? _firstUnattemptedTask(
    List<TaskModel> tasks,
    Map<String, TaskMasterySummary> summaries, {
    String? skill,
    required Set<String> excludedIds,
  }) {
    for (final task in tasks) {
      if (excludedIds.contains(task.id)) continue;
      if (skill != null && _normalizedSkill(task.skill) != skill) continue;
      final summary = summaries[task.id];
      if (summary == null || !summary.hasMeasuredAttempts) return task;
    }
    return null;
  }

  TaskModel? _lowestMasteryTask(
    List<TaskModel> tasks,
    Map<String, TaskMasterySummary> summaries, {
    String? skill,
    required Set<String> excludedIds,
  }) {
    TaskModel? selected;
    TaskMasterySummary? selectedSummary;

    for (final task in tasks) {
      if (excludedIds.contains(task.id)) continue;
      if (skill != null && _normalizedSkill(task.skill) != skill) continue;
      final summary = summaries[task.id];
      if (summary == null || !summary.hasMeasuredAttempts) continue;
      if (selectedSummary == null ||
          summary.mastery < selectedSummary.mastery) {
        selected = task;
        selectedSummary = summary;
      }
    }

    return selected;
  }

  void _addRecommendedTask(
    TaskModel? task,
    List<TaskModel> selected,
    Set<String> excludedIds,
  ) {
    if (task == null || selected.length >= 2 || excludedIds.contains(task.id)) {
      return;
    }
    selected.add(task);
    excludedIds.add(task.id);
  }

  List<String> _preferredSkills() {
    final primary = _normalizedSkill(focusSkill.value);
    final secondary = primary == 'Reading' ? 'Listening' : 'Reading';
    return [primary, secondary];
  }

  String _normalizedSkill(String? value) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == 'listening') return 'Listening';
    return 'Reading';
  }
}
