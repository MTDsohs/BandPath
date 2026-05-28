import 'package:get/get.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/lesson_repository.dart';
import '../../../data/repositories/progress_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => HomeController(
        Get.find<LessonRepository>(),
        Get.find<ProgressRepository>(),
        Get.find<AuthRepository>(),
        Get.find<UserRepository>(),
      ),
    );
  }
}
