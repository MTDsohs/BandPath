import 'package:get/get.dart';

import 'package:bandpath/data/models/error_label_model.dart';
import 'package:bandpath/data/models/error_lesson_mapping_model.dart';
import 'package:bandpath/data/models/lesson_model.dart';
import 'package:bandpath/data/models/review_template_model.dart';
import 'package:bandpath/data/repositories/admin_review_repository.dart';
import 'package:bandpath/data/repositories/lesson_repository.dart';

class AdminReviewController extends GetxController {
  AdminReviewController(this._reviewRepository, this._lessonRepository);

  final AdminReviewRepository _reviewRepository;
  final LessonRepository _lessonRepository;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString selectedSkill = ''.obs;
  final RxString selectedQuestionType = ''.obs;
  final RxList<ErrorLabelModel> errorLabels = <ErrorLabelModel>[].obs;
  final RxList<ReviewTemplateModel> reviewTemplates =
      <ReviewTemplateModel>[].obs;
  final RxList<ErrorLessonMappingModel> mappings =
      <ErrorLessonMappingModel>[].obs;
  final RxList<LessonModel> lessons = <LessonModel>[].obs;

  List<ReviewTemplateModel> get filteredTemplates {
    return reviewTemplates.where((item) {
      if (selectedSkill.value.isNotEmpty && item.skill != selectedSkill.value) {
        return false;
      }
      if (selectedQuestionType.value.isNotEmpty &&
          item.questionType != selectedQuestionType.value) {
        return false;
      }
      return true;
    }).toList();
  }

  List<String> get skillOptions {
    final values = <String>{};
    for (final item in reviewTemplates) {
      if (item.skill.trim().isNotEmpty) values.add(item.skill.trim());
    }
    final sorted = values.toList()..sort();
    return ['', ...sorted];
  }

  List<String> get questionTypeOptions {
    final values = <String>{};
    for (final item in reviewTemplates) {
      if (item.questionType.trim().isNotEmpty) {
        values.add(item.questionType.trim());
      }
    }
    final sorted = values.toList()..sort();
    return ['', ...sorted];
  }

  @override
  void onInit() {
    super.onInit();
    loadItems();
  }

  void updateSkillFilter(String? value) => selectedSkill.value = value ?? '';
  void updateQuestionTypeFilter(String? value) =>
      selectedQuestionType.value = value ?? '';

  Future<void> loadItems() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedErrorLabels = await _reviewRepository.getErrorLabels();
      final loadedTemplates = await _reviewRepository.getReviewTemplates();
      final loadedMappings = await _reviewRepository.getErrorLessonMappings();
      final loadedLessons = await _lessonRepository.getAdminLessons();
      errorLabels.assignAll(loadedErrorLabels);
      reviewTemplates.assignAll(loadedTemplates);
      mappings.assignAll(loadedMappings);
      lessons.assignAll(loadedLessons);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createErrorLabel(ErrorLabelModel model) async {
    await _runAction(
      () => _reviewRepository.createErrorLabel(model),
      'Error label created.',
    );
  }

  Future<void> updateErrorLabel(ErrorLabelModel model) async {
    await _runAction(
      () => _reviewRepository.updateErrorLabel(model.id, model),
      'Error label updated.',
    );
  }

  Future<void> toggleErrorLabelActive(String id, bool isActive) async {
    await _runAction(
      () => _reviewRepository.toggleErrorLabelActive(id, isActive),
      'Error label status updated.',
    );
  }

  Future<void> archiveErrorLabel(String id) async {
    await _runAction(
      () => _reviewRepository.archiveErrorLabel(id),
      'Error label archived.',
    );
  }

  Future<void> createReviewTemplate(ReviewTemplateModel model) async {
    await _runAction(
      () => _reviewRepository.createReviewTemplate(model),
      'Review template created.',
    );
  }

  Future<void> updateReviewTemplate(ReviewTemplateModel model) async {
    await _runAction(
      () => _reviewRepository.updateReviewTemplate(model.id, model),
      'Review template updated.',
    );
  }

  Future<void> archiveReviewTemplate(String id) async {
    await _runAction(
      () => _reviewRepository.archiveReviewTemplate(id),
      'Review template archived.',
    );
  }

  Future<void> createMapping(ErrorLessonMappingModel model) async {
    await _runAction(
      () => _reviewRepository.createMapping(model),
      'Error lesson mapping created.',
    );
  }

  Future<void> updateMapping(ErrorLessonMappingModel model) async {
    await _runAction(
      () => _reviewRepository.updateMapping(model.id, model),
      'Error lesson mapping updated.',
    );
  }

  Future<void> toggleMappingActive(String id, bool isActive) async {
    await _runAction(
      () => _reviewRepository.toggleMappingActive(id, isActive),
      'Mapping status updated.',
    );
  }

  Future<void> archiveMapping(String id) async {
    await _runAction(
      () => _reviewRepository.archiveMapping(id),
      'Error lesson mapping archived.',
    );
  }

  String errorLabelName(String id) {
    for (final item in errorLabels) {
      if (item.id == id) return item.name;
    }
    return id;
  }

  String lessonTitle(String id) {
    for (final item in lessons) {
      if (item.id == id) return item.title;
    }
    return id;
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String message,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      actionMessage.value = '';
      await action();
      actionMessage.value = message;
      await loadItems();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
