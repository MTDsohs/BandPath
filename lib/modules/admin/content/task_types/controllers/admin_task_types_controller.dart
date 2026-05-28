import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/constants/skill_types.dart';
import 'package:bandpath/data/models/task_type_model.dart';
import 'package:bandpath/data/repositories/task_type_repository.dart';

class AdminTaskTypesController extends GetxController {
  AdminTaskTypesController(this._repository);

  final TaskTypeRepository _repository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedSkill = ''.obs;
  final RxString selectedLevel = ''.obs;
  final RxString selectedStatus = ''.obs;
  final Rxn<TaskTypeModel> selectedItem = Rxn<TaskTypeModel>();
  final RxList<TaskTypeModel> items = <TaskTypeModel>[].obs;

  Worker? _searchWorker;

  List<TaskTypeModel> get filteredItems {
    final query = searchQuery.value.trim().toLowerCase();
    return items.where((item) {
      if (selectedSkill.value.isNotEmpty && item.skill != selectedSkill.value) {
        return false;
      }
      if (selectedLevel.value.isNotEmpty && item.level != selectedLevel.value) {
        return false;
      }
      if (selectedStatus.value.isNotEmpty &&
          item.status != selectedStatus.value) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
    }).toList();
  }

  List<String> get skillOptions => const ['', ...SkillTypes.values];
  List<String> get statusOptions => const ['', ...ContentStatus.values];
  List<String> get levelOptions {
    final levels =
        items
            .map((item) => item.level)
            .where((level) => level.isNotEmpty)
            .toSet()
            .toList();
    levels.sort();
    return ['', ...levels];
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
  void updateSkillFilter(String? value) => selectedSkill.value = value ?? '';
  void updateLevelFilter(String? value) => selectedLevel.value = value ?? '';
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';

  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      items.assignAll(await _repository.getTaskTypes());
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createItem(TaskTypeModel model) async {
    await _runAction(
      () => _repository.createTaskType(model),
      'Task type created.',
    );
  }

  Future<void> updateItem(TaskTypeModel model) async {
    await _runAction(
      () => _repository.updateTaskType(model.id, model),
      'Task type updated.',
    );
  }

  Future<void> publishItem(String id) async {
    await _runAction(
      () => _repository.publishTaskType(id),
      'Task type published.',
    );
  }

  Future<void> archiveItem(String id) async {
    await _runAction(
      () => _repository.archiveTaskType(id),
      'Task type archived.',
    );
  }

  Future<void> deleteDraftItem(String id) async {
    await _runAction(
      () => _repository.deleteDraftTaskType(id),
      'Draft deleted.',
    );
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
