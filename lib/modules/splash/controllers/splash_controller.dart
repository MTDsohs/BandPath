import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';

class SplashController extends GetxController {
  SplashController(this._authRepository, this._userRepository);

  final AuthRepository _authRepository;
  final UserRepository _userRepository;

  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final currentUser = _authRepository.currentUser;
    if (currentUser == null) {
      Get.offAllNamed(AppRoutes.intro);
      return;
    }

    final profile = await _userRepository.getUser(currentUser.uid);
    if (profile?.onboardingCompleted == true) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.onboardingGoal);
    }
  }
}
