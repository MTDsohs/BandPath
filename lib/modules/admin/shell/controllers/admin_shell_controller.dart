import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_roles.dart';
import 'package:bandpath/data/models/user_model.dart';
import 'package:bandpath/data/repositories/auth_repository.dart';
import 'package:bandpath/data/repositories/user_repository.dart';

class AdminShellController extends GetxController {
  AdminShellController(this._authRepository, this._userRepository);

  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  final RxBool isSidebarCollapsed = false.obs;
  final RxBool isCheckingAccess = true.obs;
  final RxBool isAuthorized = false.obs;
  final RxBool isLoggingOut = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString currentRoute = AppRoutes.adminDashboard.obs;
  final RxString selectedUserId = ''.obs;
  final RxString selectedSessionId = ''.obs;
  final RxString selectedPracticeSetId = ''.obs;
  final Rxn<UserModel> adminUser = Rxn<UserModel>();

  String get adminName {
    final profile = adminUser.value;
    if (profile?.displayName?.isNotEmpty == true) return profile!.displayName!;
    if (profile?.email.isNotEmpty == true) return profile!.email;
    return 'Admin';
  }

  String get adminEmail => adminUser.value?.email ?? '';

  @override
  void onReady() {
    super.onReady();
    initializeRoute(Get.currentRoute, Get.parameters);
    checkAccess();
  }

  void initializeRoute(String route, Map<String, String?> parameters) {
    if (!route.startsWith('/admin') || route == AppRoutes.adminNotAuthorized) {
      currentRoute.value = AppRoutes.adminDashboard;
      return;
    }

    if (route.startsWith('/admin/users/') && parameters['uid'] != null) {
      setDetailPage(AppRoutes.adminUserDetail, id: parameters['uid']);
      return;
    }

    if (route.startsWith('/admin/monitoring/sessions/') &&
        parameters['sessionId'] != null) {
      setDetailPage(AppRoutes.adminSessionDetail, id: parameters['sessionId']);
      return;
    }

    if (route.startsWith('/admin/content/practice-sets/') &&
        parameters['setId'] != null) {
      setDetailPage(
        AppRoutes.adminPracticeSetQuestions,
        id: parameters['setId'],
      );
      return;
    }

    setPage(route);
  }

  void toggleSidebar() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
  }

  void setPage(String route) {
    currentRoute.value = route;
    selectedUserId.value = '';
    selectedSessionId.value = '';
    selectedPracticeSetId.value = '';
  }

  void setDetailPage(String route, {String? id}) {
    currentRoute.value = route;

    switch (route) {
      case AppRoutes.adminUserDetail:
        selectedUserId.value = id ?? '';
        break;
      case AppRoutes.adminSessionDetail:
        selectedSessionId.value = id ?? '';
        break;
      case AppRoutes.adminPracticeSetQuestions:
        selectedPracticeSetId.value = id ?? '';
        break;
    }
  }

  bool isSelected(String route) {
    final current = currentRoute.value;
    return route == current ||
        (route == AppRoutes.adminUsers &&
            (current == AppRoutes.adminUserDetail ||
                current.startsWith(AppRoutes.adminUsers))) ||
        (route == AppRoutes.adminTaskTypes &&
            current.startsWith('/admin/content') &&
            current != AppRoutes.adminPracticeSets &&
            current != AppRoutes.adminPracticeSetQuestions) ||
        (route == AppRoutes.adminPracticeSets &&
            (current == AppRoutes.adminPracticeSets ||
                current == AppRoutes.adminPracticeSetQuestions)) ||
        (route == AppRoutes.adminSessions &&
            current.startsWith('/admin/monitoring')) ||
        (route == AppRoutes.adminReview && current == AppRoutes.adminReview) ||
        (route == AppRoutes.adminSystem && current == AppRoutes.adminSystem);
  }

  String get currentTitle {
    final route = currentRoute.value;
    if (route.startsWith(AppRoutes.adminUsers)) return 'User Management';
    if (route.startsWith('/admin/content')) return 'Content Management';
    if (route.startsWith(AppRoutes.adminReview)) {
      return 'Review & Error Analysis';
    }
    if (route.startsWith('/admin/monitoring')) return 'Monitoring';
    if (route.startsWith(AppRoutes.adminSystem)) return 'System';
    return 'Dashboard';
  }

  Future<void> checkAccess() async {
    try {
      isCheckingAccess.value = true;
      errorMessage.value = '';

      final currentUser = _authRepository.currentUser;
      if (currentUser == null) {
        Get.offAllNamed(AppRoutes.login);
        return;
      }

      final profile = await _userRepository.getUser(currentUser.uid);
      final hasAdminAccess =
          AppRoles.isAdmin(profile?.role) &&
          AppUserStatus.isActive(profile?.status);

      if (!hasAdminAccess) {
        Get.offNamed(AppRoutes.adminNotAuthorized);
        return;
      }

      adminUser.value = profile;
      isAuthorized.value = true;
    } catch (error) {
      errorMessage.value = error.toString();
      Get.offNamed(AppRoutes.adminNotAuthorized);
    } finally {
      isCheckingAccess.value = false;
    }
  }

  Future<void> logout() async {
    try {
      isLoggingOut.value = true;
      await _authRepository.logout();
      Get.offAllNamed(AppRoutes.login);
    } finally {
      isLoggingOut.value = false;
    }
  }
}
