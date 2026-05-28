import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/lesson_resource_model.dart';
import 'package:bandpath/data/models/task_type_model.dart';
import 'package:bandpath/data/repositories/lesson_resource_repository.dart';
import 'package:bandpath/data/repositories/task_type_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminLessonResourcesController extends GetxController {
  AdminLessonResourcesController(
    this._resourceRepository,
    this._taskTypeRepository,
  );

  final LessonResourceRepository _resourceRepository;
  final TaskTypeRepository _taskTypeRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedTaskTypeId = ''.obs;
  final RxString selectedType = ''.obs;
  final RxString selectedStatus = ''.obs;
  final Rxn<LessonResourceModel> selectedItem = Rxn<LessonResourceModel>();
  final RxList<LessonResourceModel> items = <LessonResourceModel>[].obs;
  final RxList<TaskTypeModel> taskTypes = <TaskTypeModel>[].obs;

  Worker? _searchWorker;

  List<LessonResourceModel> get filteredItems {
    final query = searchQuery.value.trim().toLowerCase();
    return items.where((item) {
      if (selectedTaskTypeId.value.isNotEmpty &&
          item.taskTypeId != selectedTaskTypeId.value) {
        return false;
      }
      if (selectedType.value.isNotEmpty && item.type != selectedType.value) {
        return false;
      }
      if (selectedStatus.value.isNotEmpty &&
          item.status != selectedStatus.value) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.content.toLowerCase().contains(query) ||
          item.exampleQuestion.toLowerCase().contains(query);
    }).toList();
  }

  List<String> get typeOptions => const ['', ...LessonResourceType.values];
  List<String> get statusOptions => const ['', ...ContentStatus.values];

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
  void updateTypeFilter(String? value) => selectedType.value = value ?? '';
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';

  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedTaskTypes = await _taskTypeRepository.getTaskTypes();
      final loadedResources = await _resourceRepository.getResources();
      taskTypes.assignAll(loadedTaskTypes);
      items.assignAll(loadedResources);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createItem(LessonResourceModel model) async {
    await _runAction(
      () => _resourceRepository.createResource(model),
      'Resource created.',
    );
  }

  Future<void> createItemWithoutReload(LessonResourceModel model) {
    return _resourceRepository.createResource(model);
  }

  Future<void> updateItem(LessonResourceModel model) async {
    await _runAction(
      () => _resourceRepository.updateResource(model.id, model),
      'Resource updated.',
    );
  }

  Future<void> updateItemWithoutReload(LessonResourceModel model) {
    return _resourceRepository.updateResource(model.id, model);
  }

  Future<void> publishItem(String id) async {
    await _runAction(
      () => _resourceRepository.publishResource(id),
      'Resource published.',
    );
  }

  Future<void> archiveItem(String id) async {
    await _runAction(
      () => _resourceRepository.archiveResource(id),
      'Resource archived.',
    );
  }

  Future<void> deleteDraftItem(String id) async {
    await _runAction(
      () => _resourceRepository.deleteDraftResource(id),
      'Draft deleted.',
    );
  }

  String taskTypeTitle(String id) {
    for (final item in taskTypes) {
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
