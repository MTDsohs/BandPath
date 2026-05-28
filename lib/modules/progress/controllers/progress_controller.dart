import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/models/progress_model.dart';
import '../../../data/models/session_model.dart';
import '../../../data/repositories/progress_repository.dart';

class ProgressController extends GetxController {
  ProgressController(this._progressRepository);

  final ProgressRepository _progressRepository;
  final progress = Rxn<ProgressModel>();
  final history = <SessionModel>[].obs;
  final isLoading = true.obs;
  final isHistoryLoading = true.obs;
  final historyError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProgress();
  }

  Future<void> loadProgress() async {
    isLoading.value = true;
    try {
      progress.value = await _progressRepository.getProgress();
    } finally {
      isLoading.value = false;
    }
    await loadHistory();
  }

  Future<void> loadHistory() async {
    isHistoryLoading.value = true;
    historyError.value = '';
    try {
      history.value = await _progressRepository.getRecentSessions(limit: 20);
    } catch (_) {
      history.clear();
      historyError.value = 'Could not load session history.';
    } finally {
      isHistoryLoading.value = false;
    }
  }

  void openReview(SessionModel session) {
    if (!session.isCompleted) return;
    Get.toNamed(AppRoutes.reviewResult, arguments: {'sessionId': session.id});
  }
}
