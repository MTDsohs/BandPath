import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';

class OnboardingController extends GetxController {
  OnboardingController(this._userRepo, this._authRepo);

  final UserRepository _userRepo;
  final AuthRepository _authRepo;

  var targetBand = '7.0'.obs;
  var focusSkill = 'Reading'.obs;
  var studyHoursString = '5 hours / week'.obs;
  var examDate = DateTime.now().add(const Duration(days: 60)).obs;
  var isLoading = false.obs;

  final bandOptions = ['6.0', '6.5', '7.0', '7.5', '8.0'];
  final focusSkillOptions = ['Reading', 'Listening'];
  final hoursOptions = [
    '2 hours / week',
    '5 hours / week',
    '10 hours / week',
    '15 hours / week',
  ];

  // Extracts the numeric hours from labels like "10 hours / week".
  int _extractHours(String value) {
    return int.tryParse(value.split(' ')[0]) ?? 5;
  }

  Future<void> saveGoalAndContinue() async {
    final user = _authRepo.currentUser;
    if (user == null) {
      Helpers.showError('Your session has expired. Please log in again.');
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    try {
      isLoading.value = true;
      await _userRepo.saveGoal(
        uid: user.uid,
        targetBand: double.parse(targetBand.value),
        focusSkill: focusSkill.value,
        studyMinutesPerDay:
            ((_extractHours(studyHoursString.value) * 60) / 7).round(),
      );

      Helpers.showSuccess('Goal setup complete.');
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Helpers.showError('Could not save goal: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
