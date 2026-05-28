import 'package:bandpath/data/models/session_model.dart';
import 'package:bandpath/data/repositories/admin_session_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminSessionsController extends GetxController {
  AdminSessionsController(this._repository);

  final AdminSessionRepository _repository;

  final userIdController = TextEditingController();
  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString userIdFilter = ''.obs;
  final RxString selectedSkill = ''.obs;
  final RxString selectedMode = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxList<SessionModel> sessions = <SessionModel>[].obs;

  Worker? _filterWorker;

  List<String> get skillOptions => const [
    '',
    'Reading',
    'Listening',
    'Writing',
    'Speaking',
  ];
  List<String> get modeOptions => const ['', 'guided', 'timed', 'exam'];
  List<String> get statusOptions => const ['', 'started', 'completed', 'saved'];

  List<SessionModel> get filteredSessions {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return sessions;
    return sessions.where((session) {
      return session.id.toLowerCase().contains(query) ||
          session.uid.toLowerCase().contains(query) ||
          session.skill.toLowerCase().contains(query) ||
          session.mode.toLowerCase().contains(query) ||
          session.status.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _filterWorker = debounce<String>(
      userIdFilter,
      (_) => loadSessions(),
      time: const Duration(milliseconds: 350),
    );
    loadSessions();
  }

  @override
  void onClose() {
    _filterWorker?.dispose();
    userIdController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void updateUserIdFilter(String value) => userIdFilter.value = value.trim();
  void updateSearch(String value) => searchQuery.value = value;

  void updateSkillFilter(String? value) {
    selectedSkill.value = value ?? '';
    loadSessions();
  }

  void updateModeFilter(String? value) {
    selectedMode.value = value ?? '';
    loadSessions();
  }

  void updateStatusFilter(String? value) {
    selectedStatus.value = value ?? '';
    loadSessions();
  }

  void clearFilters() {
    userIdController.clear();
    searchController.clear();
    userIdFilter.value = '';
    searchQuery.value = '';
    selectedSkill.value = '';
    selectedMode.value = '';
    selectedStatus.value = '';
    loadSessions();
  }

  Future<void> loadSessions() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loaded = await _repository.getSessions(
        uid: userIdFilter.value,
        skill: selectedSkill.value,
        mode: selectedMode.value,
        status: selectedStatus.value,
      );
      sessions.assignAll(loaded);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
