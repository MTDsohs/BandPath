import 'package:get/get.dart';
import '../../../data/repositories/practice_repository.dart';
import '../controllers/practice_controller.dart';

class PracticeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PracticeController(Get.find<PracticeRepository>()));
  }
}
