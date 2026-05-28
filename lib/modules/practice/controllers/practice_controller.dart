import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/helpers.dart';
import '../../../data/models/listening_section_model.dart';
import '../../../data/models/practice_passage_model.dart';
import '../../../data/models/practice_session_model.dart';
import '../../../data/models/practice_set_model.dart';
import '../../../data/models/question_model.dart';
import '../../../data/repositories/practice_repository.dart';

class PracticeController extends GetxController {
  PracticeController(this._practiceRepository);

  final PracticeRepository _practiceRepository;

  final modes = <String>[].obs;
  final practiceSets = <PracticeSetModel>[].obs;
  final questions = <QuestionModel>[].obs;
  final readingPassages = <PracticePassageModel>[].obs;
  final listeningSections = <ListeningSectionModel>[].obs;
  final selectedSkill = 'Reading'.obs;
  final selectedScope = 'Part practice'.obs;
  final selectedPart = PracticeSetParts.passage1.obs;
  final selectedMode = PracticeSetModes.guided.obs;
  final selectedPracticeSetId = ''.obs;
  final latestSession = Rxn<PracticeSessionModel>();
  final isLoading = false.obs;

  final scopes = const ['Part practice', 'Full test'];

  bool get isFullTest => selectedScope.value == 'Full test';
  bool get shouldShowPartSelector => !isFullTest;

  String get selectedSetType =>
      isFullTest ? PracticeSetTypes.fullTest : PracticeSetTypes.partPractice;

  List<String> get partOptions {
    if (isFullTest) return const [];
    return selectedSkill.value == 'Listening'
        ? PracticeSetParts.listening
        : PracticeSetParts.reading;
  }

  List<String> get modeOptions {
    if (isFullTest) return const [PracticeSetModes.exam];
    return const [PracticeSetModes.guided, PracticeSetModes.timed];
  }

  String get selectedModeLabel => modeLabel(selectedMode.value);

  String get modeDescription {
    if (selectedScope.value == 'Full test') {
      return 'Simulate a complete IELTS ${selectedSkill.value} test with exam timing.';
    }
    return switch (selectedMode.value) {
      PracticeSetModes.timed =>
        'Practice under time pressure and review accuracy after submit.',
      PracticeSetModes.exam =>
        'Hide hints and feedback until the end of the session.',
      _ => 'Use guidance and review prompts while building accuracy.',
    };
  }

  @override
  void onInit() {
    super.onInit();
    loadPracticeOptions();
  }

  Future<void> loadModes() async {
    modes.value = await _practiceRepository.getModes();
  }

  Future<void> loadPracticeOptions() async {
    isLoading.value = true;
    try {
      _normalizeSelection();
      modes.value = modeOptions;
      practiceSets.value = await _practiceRepository.getPracticeSets(
        skill: selectedSkill.value,
        setType: selectedSetType,
        part: shouldShowPartSelector ? selectedPart.value : null,
        modeDefault: selectedMode.value,
      );
      selectedPracticeSetId.value =
          practiceSets.isEmpty ? '' : practiceSets.first.id;
      await loadSelectedPracticeSet();
    } catch (error) {
      Helpers.showError('Could not load practice data: $error');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectSkill(String skill) async {
    selectedSkill.value = skill;
    await loadPracticeOptions();
  }

  Future<void> selectScope(String scope) async {
    selectedScope.value = scope;
    await loadPracticeOptions();
  }

  Future<void> selectPart(String part) async {
    selectedPart.value = part;
    await loadPracticeOptions();
  }

  Future<void> selectMode(String mode) async {
    selectedMode.value = mode;
    await loadPracticeOptions();
  }

  Future<void> selectPracticeSet(String? practiceSetId) async {
    selectedPracticeSetId.value = practiceSetId ?? '';
    await loadSelectedPracticeSet();
  }

  Future<void> loadSelectedPracticeSet() async {
    final practiceSetId = selectedPracticeSetId.value;
    questions.value = await _practiceRepository.getQuestionsForSet(
      practiceSetId,
    );
    if (selectedSkill.value == 'Listening') {
      listeningSections.value = await _practiceRepository
          .getListeningSectionsForSet(practiceSetId);
      readingPassages.clear();
    } else {
      readingPassages.value = await _practiceRepository
          .getReadingPassagesForSet(practiceSetId);
      listeningSections.clear();
    }
  }

  Future<void> startPractice() async {
    if (isFullTest) {
      if (practiceSets.isEmpty) {
        Helpers.showError('No published full test is available yet.');
        return;
      }

      Get.toNamed(
        AppRoutes.practiceExam,
        arguments: {
          'skill': selectedSkill.value,
          'mode': PracticeSetModes.exam,
        },
      );
      return;
    }

    final set = selectedPracticeSet;
    if (set == null || selectedPracticeSetId.value.isEmpty) {
      Helpers.showError('No matching practice set is published yet.');
      return;
    }

    Get.toNamed(
      AppRoutes.exercise,
      arguments: {
        'exerciseId': set.id,
        'taskTypeId': set.taskTypeId,
        'setType': set.setType,
        'mode': selectedMode.value,
        'scope': selectedScope.value,
        'part': shouldShowPartSelector ? selectedPart.value : '',
      },
    );
  }

  void _normalizeSelection() {
    if (isFullTest) {
      selectedPart.value = '';
      selectedMode.value = PracticeSetModes.exam;
      return;
    }

    final allowedParts = partOptions;
    if (allowedParts.isNotEmpty && !allowedParts.contains(selectedPart.value)) {
      selectedPart.value = allowedParts.first;
    }
    final allowedModes = modeOptions;
    if (!allowedModes.contains(selectedMode.value)) {
      selectedMode.value = PracticeSetModes.guided;
    }
  }

  String modeLabel(String value) {
    return switch (value) {
      PracticeSetModes.timed => 'Timed',
      PracticeSetModes.exam => 'Exam',
      _ => 'Guided',
    };
  }

  String partLabel(String value) {
    return switch (value) {
      PracticeSetParts.passage1 => 'Passage 1',
      PracticeSetParts.passage2 => 'Passage 2',
      PracticeSetParts.passage3 => 'Passage 3',
      PracticeSetParts.part1 => 'Part 1',
      PracticeSetParts.part2 => 'Part 2',
      PracticeSetParts.part3 => 'Part 3',
      PracticeSetParts.part4 => 'Part 4',
      _ => value,
    };
  }

  String scopeLabel(String value) => value;

  Future<void> createDebugSessionOnly() async {
    try {
      final set = selectedPracticeSet;
      latestSession.value = await _practiceRepository.createSession(
        skill: selectedSkill.value,
        mode: selectedMode.value,
        title: set?.title ?? '${selectedSkill.value} $selectedModeLabel',
        practiceSetId: selectedPracticeSetId.value,
        taskTypeId: set?.taskTypeId,
        setType: set?.setType ?? selectedSetType,
        scope: selectedScope.value,
        part: shouldShowPartSelector ? selectedPart.value : null,
        questions: questions,
      );
      Helpers.showSuccess(
        'Practice session created: ${latestSession.value?.title}',
      );
    } catch (error) {
      Helpers.showError(error.toString());
    }
  }

  Future<void> submitLatestSession() async {
    final session = latestSession.value;
    if (session == null) return;
    try {
      await _practiceRepository.submitSession(
        session: session,
        questions: questions,
        answers: const {},
      );
      Helpers.showSuccess('Practice session submitted.');
    } catch (error) {
      Helpers.showError(error.toString());
    }
  }

  PracticeSetModel? get selectedPracticeSet {
    final id = selectedPracticeSetId.value;
    for (final set in practiceSets) {
      if (set.id == id) return set;
    }
    return practiceSets.isEmpty ? null : practiceSets.first;
  }
}
