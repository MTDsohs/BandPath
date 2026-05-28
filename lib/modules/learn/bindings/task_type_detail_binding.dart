import 'package:get/get.dart';

import '../../../data/repositories/lesson_repository.dart';
import '../../../data/repositories/progress_repository.dart';
import '../controllers/task_type_detail_controller.dart';

class TaskTypeDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => TaskTypeDetailController(
        Get.find<LessonRepository>(),
        Get.find<ProgressRepository>(),
      ),
    );
  }
}
