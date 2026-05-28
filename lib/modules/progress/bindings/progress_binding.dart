import 'package:get/get.dart';
import '../../../data/repositories/progress_repository.dart';
import '../controllers/progress_controller.dart';

class ProgressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProgressController(Get.find<ProgressRepository>()));
  }
}
