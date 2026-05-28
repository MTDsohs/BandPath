import 'package:get/get.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<AuthController>()) {
      return;
    }

    Get.put<AuthController>(
      AuthController(Get.find<AuthRepository>(), Get.find<UserRepository>()),
      permanent: true,
    );
  }
}
