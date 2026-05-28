import 'package:get/get.dart';
import '../../../data/repositories/lesson_repository.dart';
import '../../../data/repositories/progress_repository.dart';
import '../controllers/learn_controller.dart';

class LearnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => LearnController(
        Get.find<LessonRepository>(),
        Get.find<ProgressRepository>(),
      ),
    );
  }
}
