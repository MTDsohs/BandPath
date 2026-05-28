import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/lesson_model.dart';
import '../../../data/models/lesson_resource_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/repositories/lesson_repository.dart';
import '../../../data/repositories/progress_repository.dart';

class LearnController extends GetxController {
  LearnController(this._lessonRepository, this._progressRepository);

  final LessonRepository _lessonRepository;
  final ProgressRepository _progressRepository;

  final taskTypes = <TaskModel>[].obs;
  final lessons = <LessonModel>[].obs;
  final resources = <LessonResourceModel>[].obs;
  final isLoading = true.obs;

  // Tabs & Search & Filter
  final selectedTab = 0.obs; // 0: Reading, 1: Listening
  final isSearchVisible = false.obs;
  final searchText = ''.obs;
  final searchController = TextEditingController();
  final selectedDifficulty = 'All levels'.obs;

  final allTasks = <TaskModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadLearnHub();
    loadTasks();

    searchController.addListener(() {
      searchText.value = searchController.text;
    });
  }

  void toggleSearch() {
    isSearchVisible.value = !isSearchVisible.value;
    if (!isSearchVisible.value) {
      searchController.clear();
    }
  }

  List<TaskModel> get filteredTasks {
    final currentSkill = selectedTab.value == 0 ? 'Reading' : 'Listening';

    return allTasks.where((task) {
      final matchSkill = task.skill == currentSkill;
      final matchSearch = task.title.toLowerCase().contains(
        searchText.value.toLowerCase(),
      );
      final matchFilter =
          selectedDifficulty.value == 'All levels' ||
          task.level == selectedDifficulty.value;

      return matchSkill && matchSearch && matchFilter;
    }).toList();
  }

  Future<void> loadTasks() async {
    isLoading.value = true;
    try {
      final loadedTasks = await _lessonRepository.getTaskTypes();
      allTasks.value = await _withPersonalMastery(loadedTasks);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadLearnHub() async {
    isLoading.value = true;
    final loadedTaskTypes = await _lessonRepository.getTaskTypes();
    taskTypes.value = await _withPersonalMastery(loadedTaskTypes);
    lessons.value = await _lessonRepository.getLessons();
    resources.value = await _lessonRepository.getLessonResources();
    isLoading.value = false;
  }

  List<LessonResourceModel> resourcesForTaskType(String taskTypeId) {
    return resources.where((item) => item.taskTypeId == taskTypeId).toList();
  }

  Future<List<TaskModel>> _withPersonalMastery(List<TaskModel> tasks) async {
    if (tasks.isEmpty) return tasks;
    try {
      final masteryByTaskType = await _progressRepository.getTaskTypeMasteries(
        tasks.map((task) => task.id),
      );
      return tasks
          .map(
            (task) => task.copyWith(mastery: masteryByTaskType[task.id] ?? 0),
          )
          .toList();
    } catch (_) {
      return tasks;
    }
  }
}
