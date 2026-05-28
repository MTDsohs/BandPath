import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';

class SettingsController extends GetxController {
  SettingsController(this._authRepository, this._userRepository);

  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  final userProfile = Rxn<UserModel>();
  final isLoading = false.obs;
  final isSubmittingIssue = false.obs;

  final targetBand = '7.0'.obs;
  final focusSkill = 'Reading'.obs;
  final weeklyTargetHours = 5.obs;
  final examDate = DateTime(2026, 6, 15).obs;
  final focusSkillOptions = ['Reading', 'Listening'];

  final dailyReminder = true.obs;
  final weeklySummary = true.obs;
  final practiceReminder = true.obs;
  final reviewReminder = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    final user = _authRepository.currentUser;
    if (user != null) {
      isLoading.value = true;
      final profile = await _userRepository.getUser(user.uid);
      userProfile.value = profile;

      if (profile != null) {
        userProfile.value = profile;
        weeklyTargetHours.value =
            (((profile.studyMinutesPerDay ?? 45) * 7) / 60).round();
        targetBand.value = profile.targetBand?.toString() ?? '7.0';
        focusSkill.value = _normalizedFocusSkill(profile.focusSkill);
      }
      await loadNotificationSettings();
      isLoading.value = false;
    }
  }

  Future<void> loadNotificationSettings() async {
    final user = _authRepository.currentUser;
    if (user == null) return;
    final settings = await _userRepository.getNotificationSettings(user.uid);
    dailyReminder.value = settings['dailyReminder'] as bool? ?? true;
    weeklySummary.value = settings['weeklySummary'] as bool? ?? true;
    practiceReminder.value = settings['practiceReminder'] as bool? ?? true;
    reviewReminder.value = settings['reviewReminder'] as bool? ?? false;
  }

  Future<void> saveGoal() async {
    final user = _authRepository.currentUser;
    if (user == null) {
      Helpers.showError('Your session has expired. Please log in again.');
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    isLoading.value = true;
    try {
      await _userRepository.saveGoal(
        uid: user.uid,
        targetBand: double.parse(targetBand.value),
        focusSkill: focusSkill.value,
        studyMinutesPerDay: ((weeklyTargetHours.value * 60) / 7).round(),
      );
      userProfile.value = (userProfile.value ??
              UserModel(uid: user.uid, email: user.email ?? ''))
          .copyWith(
            targetBand: double.parse(targetBand.value),
            focusSkill: focusSkill.value,
            studyMinutesPerDay: ((weeklyTargetHours.value * 60) / 7).round(),
            onboardingCompleted: true,
          );
      Helpers.showSuccess('Goal updated.');
      Get.offNamed(AppRoutes.settings);
    } catch (e) {
      Helpers.showError('Could not update goal: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateNotificationPreference(String key, bool value) async {
    final user = _authRepository.currentUser;
    if (user == null) {
      Helpers.showError('Your session has expired. Please log in again.');
      return;
    }
    final previous = _notificationSettings();
    _setNotificationValue(key, value);
    try {
      await _userRepository.updateNotificationSettings(
        user.uid,
        _notificationSettings(),
      );
    } catch (e) {
      dailyReminder.value = previous['dailyReminder'] as bool;
      weeklySummary.value = previous['weeklySummary'] as bool;
      practiceReminder.value = previous['practiceReminder'] as bool;
      reviewReminder.value = previous['reviewReminder'] as bool;
      Helpers.showError('Could not save notification setting: $e');
    }
  }

  Future<void> saveNotificationPreferences() async {
    final user = _authRepository.currentUser;
    if (user == null) return;
    await _userRepository.updateNotificationSettings(
      user.uid,
      _notificationSettings(),
    );
    Helpers.showSuccess('Notification preferences saved.');
    Get.back();
  }

  Future<void> submitIssueReport({
    required String issueType,
    required String details,
  }) async {
    final user = _authRepository.currentUser;
    if (user == null) {
      Helpers.showError('Your session has expired. Please log in again.');
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    final trimmedDetails = details.trim();
    if (trimmedDetails.isEmpty) {
      Helpers.showError('Please describe the issue before submitting.');
      return;
    }

    isSubmittingIssue.value = true;
    try {
      await _userRepository.submitQaIssue(
        uid: user.uid,
        email: user.email ?? '',
        issueType: issueType,
        details: trimmedDetails,
      );
      Helpers.showSuccess('Issue report submitted.');
      Get.back();
    } catch (e) {
      Helpers.showError('Could not submit issue report: $e');
    } finally {
      isSubmittingIssue.value = false;
    }
  }

  Map<String, dynamic> _notificationSettings() {
    return {
      'dailyReminder': dailyReminder.value,
      'weeklySummary': weeklySummary.value,
      'practiceReminder': practiceReminder.value,
      'reviewReminder': reviewReminder.value,
    };
  }

  void _setNotificationValue(String key, bool value) {
    switch (key) {
      case 'dailyReminder':
        dailyReminder.value = value;
        break;
      case 'weeklySummary':
        weeklySummary.value = value;
        break;
      case 'practiceReminder':
        practiceReminder.value = value;
        break;
      case 'reviewReminder':
        reviewReminder.value = value;
        break;
    }
  }

  String _normalizedFocusSkill(String? value) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == 'listening') return 'Listening';
    return 'Reading';
  }

  Future<void> logout() async {
    await _authRepository.logout();
    Get.offAllNamed(AppRoutes.intro);
  }
}
