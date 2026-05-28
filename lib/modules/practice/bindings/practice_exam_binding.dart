import 'package:get/get.dart';

import '../../../data/repositories/practice_repository.dart';
import '../../../data/services/local/audio_service.dart';
import '../controllers/practice_exam_controller.dart';

class PracticeExamBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => PracticeExamController(
        Get.find<PracticeRepository>(),
        Get.find<AudioService>(),
      ),
    );
  }
}
