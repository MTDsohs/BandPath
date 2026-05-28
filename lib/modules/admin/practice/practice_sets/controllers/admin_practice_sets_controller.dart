import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/practice_set_model.dart';
import 'package:bandpath/data/models/task_type_model.dart';
import 'package:bandpath/data/models/timer_config_model.dart';
import 'package:bandpath/data/repositories/practice_set_repository.dart';
import 'package:bandpath/data/repositories/task_type_repository.dart';
import 'package:bandpath/data/repositories/timer_config_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminPracticeSetsController extends GetxController {
  AdminPracticeSetsController(
    this._practiceSetRepository,
    this._timerConfigRepository,
    this._taskTypeRepository,
  );

  final PracticeSetRepository _practiceSetRepository;
  final TimerConfigRepository _timerConfigRepository;
  final TaskTypeRepository _taskTypeRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedSkill = ''.obs;
  final RxString selectedSetType = ''.obs;
  final RxString selectedTaskTypeId = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxList<PracticeSetModel> practiceSets = <PracticeSetModel>[].obs;
  final RxList<TimerConfigModel> timerConfigs = <TimerConfigModel>[].obs;
  final RxList<TaskTypeModel> taskTypes = <TaskTypeModel>[].obs;

  List<String> get skillOptions => const ['', 'Reading', 'Listening'];
  List<String> get setTypeOptions => const ['', ...PracticeSetTypes.values];
  List<String> get statusOptions => const ['', ...ContentStatus.values];

  List<PracticeSetModel> get filteredPracticeSets {
    final query = searchQuery.value.trim().toLowerCase();
    return practiceSets.where((item) {
      if (selectedSkill.value.isNotEmpty && item.skill != selectedSkill.value) {
        return false;
      }
      if (selectedSetType.value.isNotEmpty &&
          item.setType != selectedSetType.value) {
        return false;
      }
      if (selectedTaskTypeId.value.isNotEmpty &&
          item.taskTypeId != selectedTaskTypeId.value) {
        return false;
      }
      if (selectedStatus.value.isNotEmpty &&
          item.status != selectedStatus.value) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadPracticeSets();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) => searchQuery.value = value;
  void updateSkillFilter(String? value) => selectedSkill.value = value ?? '';
  void updateSetTypeFilter(String? value) =>
      selectedSetType.value = value ?? '';
  void updateTaskTypeFilter(String? value) =>
      selectedTaskTypeId.value = value ?? '';
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';

  Future<void> loadPracticeSets() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedPracticeSets = await _practiceSetRepository.getPracticeSets();
      final loadedTimers = await _timerConfigRepository.getTimerConfigs();
      final loadedTaskTypes = await _taskTypeRepository.getTaskTypes();
      practiceSets.assignAll(loadedPracticeSets);
      timerConfigs.assignAll(loadedTimers);
      taskTypes.assignAll(loadedTaskTypes);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createPracticeSet(PracticeSetModel model) async {
    await _runAction(
      () => _practiceSetRepository.createPracticeSet(_normalizedModel(model)),
      'Practice set created.',
    );
  }

  Future<void> updatePracticeSet(PracticeSetModel model) async {
    await _runAction(
      () => _practiceSetRepository.updatePracticeSet(
        model.id,
        _normalizedModel(model),
      ),
      'Practice set updated.',
    );
  }

  Future<void> publishPracticeSet(String id) async {
    await _runAction(
      () => _practiceSetRepository.publishPracticeSet(id),
      'Practice set published.',
    );
  }

  Future<void> archivePracticeSet(String id) async {
    await _runAction(
      () => _practiceSetRepository.archivePracticeSet(id),
      'Practice set archived.',
    );
  }

  Future<void> deleteDraftPracticeSet(String id) async {
    await _runAction(
      () => _practiceSetRepository.deleteDraftPracticeSet(id),
      'Draft practice set deleted.',
    );
  }

  String taskTypeTitle(String id) {
    if (id.isEmpty) return 'Any task type';
    for (final item in taskTypes) {
      if (item.id == id) return item.title;
    }
    return id;
  }

  String timerConfigName(String id) {
    if (id.isEmpty) return 'Custom duration';
    for (final item in timerConfigs) {
      if (item.id == id) return item.name;
    }
    return id;
  }

  List<TaskTypeModel> taskTypesForSkill(String skill) {
    return taskTypes
        .where((item) => item.skill.toLowerCase() == skill.toLowerCase())
        .toList();
  }

  PracticeSetModel _normalizedModel(PracticeSetModel model) {
    final setType = PracticeSetTypes.normalize(model.setType);
    final modeDefault =
        setType == PracticeSetTypes.fullTest
            ? PracticeSetModes.exam
            : setType == PracticeSetTypes.miniDrill
            ? PracticeSetModes.guided
            : PracticeSetModes.normalize(model.modeDefault);
    final part =
        setType == PracticeSetTypes.miniDrill
            ? ''
            : PracticeSetParts.normalize(model.part);

    return model.copyWith(
      title: model.title.trim(),
      skill: model.skill.trim(),
      setType: setType,
      taskTypeId:
          setType == PracticeSetTypes.fullTest ? '' : model.taskTypeId.trim(),
      part: part,
      description: model.description.trim(),
      modeDefault: modeDefault,
      timerConfigId: model.timerConfigId.trim(),
      durationSeconds: model.durationSeconds < 0 ? 0 : model.durationSeconds,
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
      await loadPracticeSets();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
