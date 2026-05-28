import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_roles.dart';
import 'package:bandpath/data/repositories/admin_user_repository.dart';
import 'package:bandpath/data/repositories/auth_repository.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';

class AdminUserDetailController extends GetxController {
  AdminUserDetailController(this._repository, this._authRepository);

  final AdminUserRepository _repository;
  final AuthRepository _authRepository;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionErrorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final RxString updatingStatus = ''.obs;
  final Rxn<AdminUserDetailData> detail = Rxn<AdminUserDetailData>();
  String _loadedUid = '';

  String get uid {
    final shellUid =
        Get.isRegistered<AdminShellController>()
            ? Get.find<AdminShellController>().selectedUserId.value
            : '';
    return shellUid.isNotEmpty ? shellUid : Get.parameters['uid'] ?? '';
  }

  @override
  void onInit() {
    super.onInit();
    loadUser();
  }

  Future<void> loadUser() async {
    await loadUserDetail(uid);
  }

  Future<void> loadUserDetail(String uid) async {
    if (uid.isEmpty) {
      errorMessage.value = 'Missing user id.';
      return;
    }
    if (_loadedUid == uid && detail.value != null) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';
      detail.value = await _repository.getLearnerDetail(uid);
      _loadedUid = uid;
      if (detail.value == null) {
        errorMessage.value = 'Learner not found.';
      }
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateUserStatus(String uid, String status) async {
    final current = detail.value;
    if (current == null) return;
    if (current.user.uid != uid) return;
    if (current.user.status == status) return;
    if (!AppUserStatus.values.contains(status)) {
      actionErrorMessage.value = 'Unsupported user status: $status.';
      return;
    }

    try {
      actionErrorMessage.value = '';
      successMessage.value = '';
      updatingStatus.value = status;
      await _repository.updateUserStatus(
        current.user.uid,
        status,
        adminUid: _authRepository.currentUser?.uid,
      );
      detail.value = AdminUserDetailData(
        user: current.user.copyWith(status: status, updatedAt: DateTime.now()),
        learningGoals: current.learningGoals,
        userProgress: current.userProgress,
        recentSessions: current.recentSessions,
      );
      successMessage.value = 'Learner status updated to $status.';
    } catch (error) {
      actionErrorMessage.value = error.toString();
    } finally {
      updatingStatus.value = '';
    }
  }

  Future<void> updateStatus(String status) {
    return updateUserStatus(uid, status);
  }

  List<String> get statusOptions => AppUserStatus.values;
}
