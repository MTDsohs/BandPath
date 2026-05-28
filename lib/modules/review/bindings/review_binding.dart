import 'package:get/get.dart';

import '../../../data/repositories/ai_review_repository.dart';
import '../../../data/repositories/review_repository.dart';
import '../controllers/review_controller.dart';

class ReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ReviewController(
        Get.find<ReviewRepository>(),
        Get.find<AiReviewRepository>(),
      ),
    );
  }
}
