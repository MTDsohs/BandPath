import 'package:get/get.dart';

import '../../../data/models/task_type_detail_model.dart';
import '../../../data/repositories/lesson_repository.dart';
import '../../../data/repositories/progress_repository.dart';

class TaskTypeDetailController extends GetxController {
  TaskTypeDetailController(this._lessonRepository, this._progressRepository);

  final LessonRepository _lessonRepository;
  final ProgressRepository _progressRepository;

  final isLoading = true.obs;
  final detail = Rxn<TaskTypeDetailModel>();
  final isStrategyExpanded = false.obs;
  final isTrapsExpanded = false.obs;
  final isExampleExpanded = false.obs;

  String get taskTypeId {
    final args = Get.arguments;
    if (args is Map && args['taskTypeId'] is String) {
      return args['taskTypeId'] as String;
    }
    return 'r4';
  }

  @override
  void onInit() {
    super.onInit();
    loadDetail();
  }

  Future<void> loadDetail() async {
    isLoading.value = true;
    try {
      final loadedDetail = await _lessonRepository.getTaskTypeDetail(
        taskTypeId,
      );
      detail.value = await _withPersonalMastery(loadedDetail);
    } finally {
      isLoading.value = false;
    }
  }

  void toggleStrategy() => isStrategyExpanded.toggle();
  void toggleTraps() => isTrapsExpanded.toggle();
  void toggleExample() => isExampleExpanded.toggle();

  Future<TaskTypeDetailModel?> _withPersonalMastery(
    TaskTypeDetailModel? loadedDetail,
  ) async {
    if (loadedDetail == null) return null;
    try {
      final mastery = await _progressRepository.getTaskTypeMastery(
        loadedDetail.task.id,
      );
      return loadedDetail.copyWith(
        task: loadedDetail.task.copyWith(mastery: mastery ?? 0),
      );
    } catch (_) {
      return loadedDetail;
    }
  }
}
