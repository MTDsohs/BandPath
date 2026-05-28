import 'package:get/get.dart';
import '../../data/repositories/audio_asset_repository.dart';
import '../../data/repositories/ai_review_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../data/repositories/practice_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/repositories/review_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/ai/llama_ai_review_service.dart';
import '../../data/services/firebase/firebase_auth_service.dart';
import '../../data/services/firebase/firestore_service.dart';
import '../../data/services/local/audio_asset_catalog_service.dart';
import '../../data/services/local/audio_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(FirebaseAuthService(), permanent: true);
    Get.put(FirestoreService(), permanent: true);
    Get.put(LlamaAiReviewService(), permanent: true);
    Get.lazyPut<AudioAssetCatalogService>(
      () => AudioAssetCatalogService(),
      fenix: true,
    );
    Get.put(AudioService(), permanent: true);

    Get.put(AudioAssetRepository(Get.find()), permanent: true);
    Get.put(AuthRepository(Get.find()), permanent: true);
    Get.put(UserRepository(Get.find()), permanent: true);
    Get.put(LessonRepository(Get.find()), permanent: true);
    Get.put(PracticeRepository(Get.find(), Get.find()), permanent: true);
    Get.put(ReviewRepository(Get.find(), Get.find()), permanent: true);
    Get.put(AiReviewRepository(Get.find(), Get.find()), permanent: true);
    Get.put(ProgressRepository(Get.find(), Get.find()), permanent: true);
  }
}
