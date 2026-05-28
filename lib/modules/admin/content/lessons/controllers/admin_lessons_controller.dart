import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/lesson_model.dart';
import 'package:bandpath/data/models/practice_set_model.dart';
import 'package:bandpath/data/models/task_type_model.dart';
import 'package:bandpath/data/repositories/lesson_repository.dart';
import 'package:bandpath/data/repositories/practice_set_repository.dart';
import 'package:bandpath/data/repositories/task_type_repository.dart';

class AdminLessonsController extends GetxController {
  AdminLessonsController(
    this._lessonRepository,
    this._taskTypeRepository,
    this._practiceSetRepository,
  );

  final LessonRepository _lessonRepository;
  final TaskTypeRepository _taskTypeRepository;
  final PracticeSetRepository _practiceSetRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedTaskTypeId = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxString selectedValidationStatus = ''.obs;
  final Rxn<LessonModel> selectedItem = Rxn<LessonModel>();
  final RxList<LessonModel> items = <LessonModel>[].obs;
  final RxList<TaskTypeModel> taskTypes = <TaskTypeModel>[].obs;
  final RxList<PracticeSetModel> miniDrills = <PracticeSetModel>[].obs;

  Worker? _searchWorker;

  List<LessonModel> get filteredItems {
    final query = searchQuery.value.trim().toLowerCase();
    return items.where((item) {
      if (selectedTaskTypeId.value.isNotEmpty &&
          item.taskTypeId != selectedTaskTypeId.value) {
        return false;
      }
      if (selectedStatus.value.isNotEmpty &&
          item.status != selectedStatus.value) {
        return false;
      }
      if (selectedValidationStatus.value.isNotEmpty &&
          (item.validationStatus ?? '') != selectedValidationStatus.value) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.objective.toLowerCase().contains(query);
    }).toList();
  }

  List<String> get statusOptions => const ['', ...ContentStatus.values];
  List<String> get validationStatusOptions {
    final values =
        items
            .map((item) => item.validationStatus ?? '')
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList();
    values.sort();
    return ['', ...values];
  }

  @override
  void onInit() {
    super.onInit();
    _searchWorker = debounce<String>(
      searchQuery,
      (_) => items.refresh(),
      time: const Duration(milliseconds: 250),
    );
    loadItems();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) => searchQuery.value = value;
  void updateTaskTypeFilter(String? value) =>
      selectedTaskTypeId.value = value ?? '';
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';
  void updateValidationStatusFilter(String? value) =>
      selectedValidationStatus.value = value ?? '';

  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedTaskTypes = await _taskTypeRepository.getTaskTypes();
      final loadedLessons = await _lessonRepository.getAdminLessons();
      final loadedPracticeSets = await _practiceSetRepository.getPracticeSets();
      taskTypes.assignAll(loadedTaskTypes);
      items.assignAll(loadedLessons);
      miniDrills.assignAll(
        loadedPracticeSets
            .where((item) => item.setType == PracticeSetTypes.miniDrill)
            .toList(),
      );
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createItem(LessonModel model) async {
    await _runAction(
      () => _lessonRepository.createLesson(model),
      'Lesson created.',
    );
  }

  Future<void> updateItem(LessonModel model) async {
    await _runAction(
      () => _lessonRepository.updateLesson(model.id, model),
      'Lesson updated.',
    );
  }

  Future<void> publishItem(String id) async {
    await _runAction(
      () => _lessonRepository.publishLesson(id),
      'Lesson published.',
    );
  }

  Future<void> archiveItem(String id) async {
    await _runAction(
      () => _lessonRepository.archiveLesson(id),
      'Lesson archived.',
    );
  }

  Future<void> deleteDraftItem(String id) async {
    await _runAction(
      () => _lessonRepository.deleteDraftLesson(id),
      'Draft deleted.',
    );
  }

  String taskTypeTitle(String id) {
    for (final item in taskTypes) {
      if (item.id == id) return item.title;
    }
    return id;
  }

  List<PracticeSetModel> miniDrillsForTaskType(String taskTypeId) {
    final filtered =
        miniDrills
            .where(
              (item) =>
                  taskTypeId.trim().isEmpty || item.taskTypeId == taskTypeId,
            )
            .toList();
    filtered.sort((a, b) => a.title.compareTo(b.title));
    return filtered;
  }

  String miniDrillTitle(String id) {
    if (id.isEmpty) return 'No linked mini drill';
    for (final item in miniDrills) {
      if (item.id == id) return item.title;
    }
    return id;
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String message,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      actionMessage.value = '';
      await action();
      actionMessage.value = message;
      await loadItems();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
