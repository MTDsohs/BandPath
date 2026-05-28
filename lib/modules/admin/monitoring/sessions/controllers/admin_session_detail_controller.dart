import 'package:get/get.dart';

import 'package:bandpath/data/models/answer_detail_model.dart';
import 'package:bandpath/data/models/session_model.dart';
import 'package:bandpath/data/repositories/admin_session_repository.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';

class AdminSessionDetailController extends GetxController {
  AdminSessionDetailController(this._repository);

  final AdminSessionRepository _repository;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<SessionModel> session = Rxn<SessionModel>();
  final RxList<AnswerDetailModel> answers = <AnswerDetailModel>[].obs;
  final RxBool showIncorrectOnly = false.obs;
  final RxBool showFlaggedOnly = false.obs;
  final RxString updatingAnswerId = ''.obs;
  String _loadedSessionId = '';

  String get sessionId {
    final shellSessionId =
        Get.isRegistered<AdminShellController>()
            ? Get.find<AdminShellController>().selectedSessionId.value
            : '';
    return shellSessionId.isNotEmpty
        ? shellSessionId
        : Get.parameters['sessionId'] ?? '';
  }

  List<AnswerDetailModel> get filteredAnswers {
    return answers.where((answer) {
      if (showIncorrectOnly.value && answer.isCorrect) return false;
      if (showFlaggedOnly.value && !answer.flagged) return false;
      return true;
    }).toList();
  }

  int get correctCount => answers.where((answer) => answer.isCorrect).length;
  int get incorrectCount => answers.length - correctCount;
  int get flaggedCount => answers.where((answer) => answer.flagged).length;

  @override
  void onInit() {
    super.onInit();
    loadSessionDetail();
  }

  void toggleIncorrectOnly(bool value) => showIncorrectOnly.value = value;
  void toggleFlaggedOnly(bool value) => showFlaggedOnly.value = value;

  Future<void> loadSessionDetail() async {
    if (sessionId.isEmpty) {
      errorMessage.value = 'Missing session id.';
      return;
    }
    if (_loadedSessionId == sessionId && session.value != null) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loadedSession = await _repository.getSessionById(sessionId);
      if (loadedSession == null) {
        session.value = null;
        answers.clear();
        errorMessage.value = 'Session not found.';
        return;
      }

      final loadedAnswers = await _repository.getSessionAnswers(sessionId);
      final enriched = <AnswerDetailModel>[];
      for (final answer in loadedAnswers) {
        var next = answer;
        if (answer.questionId.isNotEmpty) {
          // TODO: optimize question_bank lookup with batch/cache when answer counts grow.
          final question = await _repository.getQuestionById(answer.questionId);
          if (question != null) {
            next = answer.copyWith(
              questionText:
                  answer.questionText.isNotEmpty
                      ? answer.questionText
                      : question.text,
              correctAnswer:
                  answer.correctAnswer.isNotEmpty
                      ? answer.correctAnswer
                      : question.correctAnswer,
              explanation:
                  answer.explanation.isNotEmpty
                      ? answer.explanation
                      : question.explanation,
            );
          }
        }
        enriched.add(next);
      }

      session.value = loadedSession;
      answers.assignAll(enriched);
      _loadedSessionId = sessionId;
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateAnswerFlag(AnswerDetailModel answer, bool flagged) async {
    try {
      updatingAnswerId.value = answer.id;
      errorMessage.value = '';
      await _repository.updateAnswerFlag(sessionId, answer.id, flagged);
      final index = answers.indexWhere((item) => item.id == answer.id);
      if (index != -1) {
        answers[index] = answer.copyWith(flagged: flagged);
      }
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      updatingAnswerId.value = '';
    }
  }
}
