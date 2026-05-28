import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/listening_section_model.dart';
import 'package:bandpath/data/models/practice_set_model.dart';
import 'package:bandpath/data/repositories/audio_asset_repository.dart';
import 'package:bandpath/data/repositories/listening_section_repository.dart';
import 'package:bandpath/data/repositories/practice_set_repository.dart';
import 'package:bandpath/data/services/local/audio_service.dart';

class AdminListeningSectionsController extends GetxController {
  AdminListeningSectionsController(
    this._listeningSectionRepository,
    this._practiceSetRepository,
    this._audioService,
    this._audioAssetRepository,
  );

  final ListeningSectionRepository _listeningSectionRepository;
  final PracticeSetRepository _practiceSetRepository;
  final AudioService _audioService;
  final AudioAssetRepository _audioAssetRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxBool isLoadingAudioAssets = false.obs;
  final RxString audioAssetError = ''.obs;
  final RxnString selectedAudioAssetPath = RxnString();
  final RxList<ListeningSectionModel> sections = <ListeningSectionModel>[].obs;
  final RxList<PracticeSetModel> practiceSets = <PracticeSetModel>[].obs;
  final RxList<String> audioAssetPaths = <String>[].obs;

  List<String> get statusOptions => const ['', ...ContentStatus.values];

  List<PracticeSetModel> get listeningPracticeSets {
    final items =
        practiceSets
            .where((item) => item.skill.toLowerCase() == 'listening')
            .toList();
    items.sort((a, b) => a.title.compareTo(b.title));
    return items;
  }

  List<ListeningSectionModel> get filteredSections {
    final query = searchQuery.value.trim().toLowerCase();
    return sections.where((item) {
      if (selectedStatus.value.isNotEmpty &&
          item.status != selectedStatus.value) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.practiceSetId.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query) ||
          item.transcript.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadListeningSections();
    loadAudioAssets();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) => searchQuery.value = value;
  void updateStatusFilter(String? value) => selectedStatus.value = value ?? '';

  Future<void> loadListeningSections() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      sections.assignAll(
        await _listeningSectionRepository.getListeningSections(),
      );
      practiceSets.assignAll(await _practiceSetRepository.getPracticeSets());
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAudioAssets() async {
    try {
      isLoadingAudioAssets.value = true;
      audioAssetError.value = '';
      final paths = await _audioAssetRepository.getAudioAssetPaths();
      audioAssetPaths.assignAll(paths);
    } catch (_) {
      audioAssetError.value =
          'Cannot load audio assets. Please check assets/audio and pubspec.yaml.';
    } finally {
      isLoadingAudioAssets.value = false;
    }
  }

  void selectAudioAsset(String path) {
    selectedAudioAssetPath.value = path;
    audioAssetError.value = '';
  }

  String audioFileNameOf(String assetPath) {
    return _audioAssetRepository.fileNameOf(assetPath);
  }

  String audioMimeTypeOf(String assetPath) {
    return _audioAssetRepository.mimeTypeOf(assetPath);
  }

  Future<void> playAudio(String? assetPath) async {
    await previewSelectedAudio(fallbackPath: assetPath);
  }

  Future<void> pauseAudio() async {
    await _audioService.pause();
  }

  Future<void> previewSelectedAudio({String? fallbackPath}) async {
    final fallback = fallbackPath?.trim() ?? '';
    final path =
        fallback.isNotEmpty ? fallback : selectedAudioAssetPath.value ?? '';
    if (path.isEmpty) {
      audioAssetError.value = 'Please select an audio asset.';
      return;
    }
    try {
      validateAudioAssetPath(path);
      await _audioService.playAsset(path);
      audioAssetError.value = '';
    } catch (_) {
      audioAssetError.value = AudioService.unavailableMessage;
    }
  }

  void validateAudioAssetPath(String? assetPath) {
    final path = assetPath?.trim().replaceAll('\\', '/');
    if (!_audioAssetRepository.isValidAudioAssetPath(path)) {
      throw StateError('Audio asset path must start with assets/audio/.');
    }
    if (!audioAssetPaths.contains(path)) {
      throw StateError(AudioService.unavailableMessage);
    }
  }

  Future<void> createListeningSection(ListeningSectionModel model) async {
    await _runAction(
      () => _listeningSectionRepository.createListeningSection(
        _normalizedModel(model),
      ),
      'Listening section created.',
    );
  }

  Future<void> updateListeningSection(ListeningSectionModel model) async {
    await _runAction(
      () => _listeningSectionRepository.updateListeningSection(
        model.id,
        _normalizedModel(model),
      ),
      'Listening section updated.',
    );
  }

  Future<void> publishListeningSection(String id) async {
    await _runAction(
      () => _listeningSectionRepository.publishListeningSection(id),
      'Listening section published.',
    );
  }

  Future<void> archiveListeningSection(String id) async {
    await _runAction(
      () => _listeningSectionRepository.archiveListeningSection(id),
      'Listening section archived.',
    );
  }

  Future<void> deleteDraftListeningSection(String id) async {
    await _runAction(
      () => _listeningSectionRepository.deleteDraftListeningSection(id),
      'Draft listening section deleted.',
    );
  }

  ListeningSectionModel _normalizedModel(ListeningSectionModel model) {
    if (_emptyToNull(model.audioAssetPath) != null) {
      validateAudioAssetPath(model.audioAssetPath);
    }
    return ListeningSectionModel(
      id: model.id,
      practiceSetId: model.practiceSetId.trim(),
      title: model.title.trim(),
      transcript: model.transcript.trim(),
      durationSeconds: model.durationSeconds < 0 ? 0 : model.durationSeconds,
      audioAssetPath: _emptyToNull(model.audioAssetPath),
      audioMimeType: _emptyToNull(model.audioMimeType),
      audioFileName: _emptyToNull(model.audioFileName),
      audioSizeBytes: model.audioSizeBytes ?? 0,
      audioDurationMs: model.audioDurationMs,
      audioSource: _emptyToNull(model.audioAssetPath) == null ? '' : 'asset',
      hasLegacyAudioLocalPath: model.hasLegacyAudioLocalPath,
      hasLegacyAudioBase64: model.hasLegacyAudioBase64,
      imageBase64: _emptyToNull(model.imageBase64),
      imageMimeType: _emptyToNull(model.imageMimeType),
      imageFileName: _emptyToNull(model.imageFileName),
      imageSizeBytes: model.imageSizeBytes,
      status: model.status,
      validationStatus: model.validationStatus,
      orderIndex: model.orderIndex < 0 ? 0 : model.orderIndex,
      createdAt: model.createdAt,
      updatedAt: model.updatedAt,
    );
  }

  String practiceSetTitle(String id) {
    if (id.isEmpty) return 'Select listening set';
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
      await loadListeningSections();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
