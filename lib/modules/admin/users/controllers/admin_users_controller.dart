import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_roles.dart';
import 'package:bandpath/data/models/user_model.dart';
import 'package:bandpath/data/repositories/admin_user_repository.dart';
import 'package:bandpath/data/repositories/auth_repository.dart';

class AdminUsersController extends GetxController {
  AdminUsersController(this._repository, this._authRepository);

  final AdminUserRepository _repository;
  final AuthRepository _authRepository;

  final TextEditingController searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionErrorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = ''.obs;
  final RxString updatingUserId = ''.obs;
  final RxList<UserModel> users = <UserModel>[].obs;

  Worker? _searchWorker;

  @override
  void onInit() {
    super.onInit();
    _searchWorker = debounce<String>(
      searchQuery,
      (_) => loadUsers(),
      time: const Duration(milliseconds: 300),
    );
    loadUsers();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void updateStatusFilter(String? value) {
    selectedStatus.value = value ?? '';
    loadUsers();
  }

  Future<void> loadUsers() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      users.assignAll(
        await _repository.getLearners(
          search: searchQuery.value,
          status: selectedStatus.value.isEmpty ? null : selectedStatus.value,
        ),
      );
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateUserStatus(String uid, String status) async {
    final index = users.indexWhere((item) => item.uid == uid);
    if (index == -1) return;

    final user = users[index];
    if (user.status == status) return;
    if (!AppUserStatus.values.contains(status)) {
      actionErrorMessage.value = 'Unsupported user status: $status.';
      return;
    }

    try {
      actionErrorMessage.value = '';
      successMessage.value = '';
      updatingUserId.value = user.uid;
      await _repository.updateUserStatus(
        user.uid,
        status,
        adminUid: _authRepository.currentUser?.uid,
      );
      final updatedUser = user.copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
      if (selectedStatus.value.isNotEmpty && selectedStatus.value != status) {
        users.removeAt(index);
      } else {
        users[index] = updatedUser;
      }
      successMessage.value = '${user.name} status updated to $status.';
    } catch (error) {
      actionErrorMessage.value = error.toString();
    } finally {
      updatingUserId.value = '';
    }
  }

  List<String> get statusFilterOptions => const ['', ...AppUserStatus.values];
}
