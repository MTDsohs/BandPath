import 'package:get/get.dart';

import '../../../data/repositories/practice_repository.dart';
import '../../../data/services/local/audio_service.dart';
import '../controllers/exercise_controller.dart';

class ExerciseBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ExerciseController(
        Get.find<PracticeRepository>(),
        Get.find<AudioService>(),
      ),
    );
  }
}
