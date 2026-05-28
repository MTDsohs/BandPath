import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/practice_passage_model.dart';
import 'package:bandpath/data/models/practice_set_model.dart';
import 'package:bandpath/data/repositories/practice_passage_repository.dart';
import 'package:bandpath/data/repositories/practice_set_repository.dart';

class AdminPracticePassagesController extends GetxController {
  AdminPracticePassagesController(
    this._practicePassageRepository,
    this._practiceSetRepository,
  );

  final PracticePassageRepository _practicePassageRepository;
  final PracticeSetRepository _practiceSetRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxList<PracticePassageModel> passages = <PracticePassageModel>[].obs;
  final RxList<PracticeSetModel> practiceSets = <PracticeSetModel>[].obs;

  List<String> get statusOptions => const ['', ...ContentStatus.values];

  List<PracticeSetModel> get readingPracticeSets {
    final items =
        practiceSets
            .where((item) => item.skill.toLowerCase() == 'reading')
            .toList();
    items.sort((a, b) => a.title.compareTo(b.title));
    return items;
  }

  List<PracticePassageModel> get filteredPassages {
    final query = searchQuery.value.trim().toLowerCase();
    return passages.where((item) {
      if (selectedStatus.value.isNotEmpty &&
          item.status != selectedStatus.value) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.practiceSetId.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query) ||
          item.passageText.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadPassages();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) => searchQuery.value = value;
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';

  Future<void> loadPassages() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      passages.assignAll(await _practicePassageRepository.getPassages());
      practiceSets.assignAll(await _practiceSetRepository.getPracticeSets());
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createPassage(PracticePassageModel model) async {
    await _runAction(
      () => _practicePassageRepository.createPassage(_normalizedModel(model)),
      'Reading passage created.',
    );
  }

  Future<void> updatePassage(PracticePassageModel model) async {
    await _runAction(
      () => _practicePassageRepository.updatePassage(
        model.id,
        _normalizedModel(model),
      ),
      'Reading passage updated.',
    );
  }

  Future<void> publishPassage(String id) async {
    await _runAction(
      () => _practicePassageRepository.publishPassage(id),
      'Reading passage published.',
    );
  }

  Future<void> archivePassage(String id) async {
    await _runAction(
      () => _practicePassageRepository.archivePassage(id),
      'Reading passage archived.',
    );
  }

  Future<void> deleteDraftPassage(String id) async {
    await _runAction(
      () => _practicePassageRepository.deleteDraftPassage(id),
      'Draft reading passage deleted.',
    );
  }

  PracticePassageModel _normalizedModel(PracticePassageModel model) {
    final paragraphs =
        model.paragraphs
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toList();
    return PracticePassageModel(
      id: model.id,
      practiceSetId: model.practiceSetId.trim(),
      title: model.title.trim(),
      passageText: model.passageText.trim(),
      paragraphs: paragraphs,
      status: model.status,
      validationStatus: model.validationStatus,
      orderIndex: model.orderIndex < 0 ? 0 : model.orderIndex,
      imageBase64: _emptyToNull(model.imageBase64),
      imageMimeType: _emptyToNull(model.imageMimeType),
      imageFileName: _emptyToNull(model.imageFileName),
      imageSizeBytes: model.imageSizeBytes,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }

  String practiceSetTitle(String id) {
    if (id.isEmpty) return 'Select reading set';
    for (final item in practiceSets) {
      if (item.id == id) return _practiceSetLabel(item);
    }
    return id;
  }

  String _practiceSetLabel(PracticeSetModel item) {
    final type = switch (item.setType) {
      PracticeSetTypes.miniDrill => 'Learn mini drill',
      PracticeSetTypes.partPractice => 'Part practice',
      PracticeSetTypes.fullTest => 'Full test',
      _ => item.setType,
    };
    final part = item.part.isEmpty ? '' : ' - ${_partLabel(item.part)}';
    final mode = _modeLabel(item.modeDefault);
    return '${item.title} ($type$part, $mode)';
  }

  String _partLabel(String value) {
    return switch (value) {
      PracticeSetParts.passage1 => 'Passage 1',
      PracticeSetParts.passage2 => 'Passage 2',
      PracticeSetParts.passage3 => 'Passage 3',
      PracticeSetParts.part1 => 'Part 1',
      PracticeSetParts.part2 => 'Part 2',
      PracticeSetParts.part3 => 'Part 3',
      PracticeSetParts.part4 => 'Part 4',
      _ => value,
    };
  }

  String _modeLabel(String value) {
    return switch (PracticeSetModes.normalize(value)) {
      PracticeSetModes.timed => 'Timed',
      PracticeSetModes.exam => 'Exam',
      _ => 'Guided',
    };
  }

  String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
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
      await loadPassages();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
