import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/practice_set_model.dart';
import 'package:bandpath/data/models/practice_set_question_link_model.dart';
import 'package:bandpath/data/models/question_model.dart';
import 'package:bandpath/data/repositories/practice_set_repository.dart';
import 'package:bandpath/data/repositories/question_bank_repository.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';

class AdminPracticeSetQuestionsController extends GetxController {
  AdminPracticeSetQuestionsController(
    this._practiceSetRepository,
    this._questionRepository,
  );

  final PracticeSetRepository _practiceSetRepository;
  final QuestionBankRepository _questionRepository;

  final searchController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final Rxn<PracticeSetModel> practiceSet = Rxn<PracticeSetModel>();
  final RxList<PracticeSetQuestionLinkModel> links =
      <PracticeSetQuestionLinkModel>[].obs;
  final RxList<QuestionModel> questions = <QuestionModel>[].obs;
  String _loadedSetId = '';

  String get setId {
    final shellSetId =
        Get.isRegistered<AdminShellController>()
            ? Get.find<AdminShellController>().selectedPracticeSetId.value
            : '';
    return shellSetId.isNotEmpty ? shellSetId : Get.parameters['setId'] ?? '';
  }

  List<QuestionModel> get availableQuestions {
    final mappedIds = links.map((item) => item.questionId).toSet();
    final set = practiceSet.value;
    final query = searchQuery.value.trim().toLowerCase();
    return questions.where((question) {
      if (mappedIds.contains(question.id)) {
        return false;
      }
      if (question.status != ContentStatus.published &&
          question.status != ContentStatus.ready) {
        return false;
      }
      if (set != null && set.skill.isNotEmpty && question.skill != set.skill) {
        return false;
      }
      if (set != null &&
          set.taskTypeId.isNotEmpty &&
          question.taskTypeId != set.taskTypeId) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return question.text.toLowerCase().contains(query) ||
          question.id.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadMapping();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void updateSearch(String value) => searchQuery.value = value;

  Future<void> loadMapping({bool force = false}) async {
    if (setId.isEmpty) {
      errorMessage.value = 'Missing practice set id.';
      return;
    }
    if (!force && _loadedSetId == setId && practiceSet.value != null) return;
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedSet = await _practiceSetRepository.getPracticeSetById(setId);
      if (loadedSet == null) throw StateError('Practice set not found.');
      final loadedLinks = await _practiceSetRepository.getQuestionLinksBySet(
        setId,
      );
      final loadedQuestions = await _questionRepository.getQuestions();
      practiceSet.value = loadedSet;
      links.assignAll(loadedLinks);
      questions.assignAll(loadedQuestions);
      _loadedSetId = setId;
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addQuestion(QuestionModel question) async {
    await _runAction(() {
      return _practiceSetRepository.addQuestionToSet(
        PracticeSetQuestionLinkModel(
          id: '',
          practiceSetId: setId,
          questionId: question.id,
          orderIndex: links.length,
          questionText: question.text,
          skill: question.skill,
          taskTypeId: question.taskTypeId,
        ),
      );
    }, 'Question added to practice set.');
  }

  Future<void> removeQuestion(String linkId) async {
    await _runAction(
      () => _practiceSetRepository.removeQuestionFromSet(linkId),
      'Question removed from practice set.',
    );
  }

  Future<void> reorderQuestion(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    final reordered = List<PracticeSetQuestionLinkModel>.from(links);
    final item = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, item);
    links.assignAll([
      for (var index = 0; index < reordered.length; index++)
        reordered[index].copyWith(orderIndex: index),
    ]);
    await _runAction(
      () => _practiceSetRepository.reorderQuestions(setId, links.toList()),
      'Question order saved.',
    );
  }

  QuestionModel? questionForLink(PracticeSetQuestionLinkModel link) {
    for (final question in questions) {
      if (question.id == link.questionId) return question;
    }
    return null;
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
      await loadMapping(force: true);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
