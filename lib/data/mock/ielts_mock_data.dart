import '../models/exercise_model.dart';
import '../models/lesson_model.dart';
import '../models/task_model.dart';
import '../models/task_type_detail_model.dart';

class IeltsMockData {
  IeltsMockData._();

  static const taskTypes = <TaskModel>[
    TaskModel(
      id: 'r1',
      title: 'Note/Table/Flow-chart Completion',
      skill: 'Reading',
      lessonCount: 8,
      level: 'Beginner',
      mastery: 0.51,
      description:
          'Complete notes, tables, or flow-charts using words from the passage.',
      recommended: true,
    ),
    TaskModel(
      id: 'r2',
      title: 'Sentence Completion',
      skill: 'Reading',
      lessonCount: 10,
      level: 'Beginner',
      mastery: 0.65,
      description:
          'Predict grammar and meaning before scanning for exact words.',
    ),
    TaskModel(
      id: 'r3',
      title: 'Short Answer Questions',
      skill: 'Reading',
      lessonCount: 6,
      level: 'Beginner',
      mastery: 0.80,
      description: 'Find concise answers while respecting the word limit.',
    ),
    TaskModel(
      id: 'r4',
      title: 'True/False/Not Given',
      skill: 'Reading',
      lessonCount: 12,
      level: 'Intermediate',
      mastery: 0.35,
      description:
          'Decide whether statements agree with, contradict, or are not stated in the passage.',
      recommended: true,
    ),
    TaskModel(
      id: 'r5',
      title: 'Matching Features',
      skill: 'Reading',
      lessonCount: 8,
      level: 'Intermediate',
      mastery: 0.45,
      description:
          'Match names, theories, dates, or groups to the correct claim.',
    ),
    TaskModel(
      id: 'r6',
      title: 'Matching Sentence Endings',
      skill: 'Reading',
      lessonCount: 7,
      level: 'Intermediate',
      mastery: 0.60,
      description:
          'Use grammar and meaning to connect sentence starts with endings.',
    ),
    TaskModel(
      id: 'r7',
      title: 'Summary Completion',
      skill: 'Reading',
      lessonCount: 9,
      level: 'Intermediate',
      mastery: 0.55,
      description:
          'Track summary logic and avoid copying words without checking grammar.',
    ),
    TaskModel(
      id: 'r8',
      title: 'Matching Headings',
      skill: 'Reading',
      lessonCount: 15,
      level: 'Advanced',
      mastery: 0.20,
      description:
          'Identify paragraph purpose instead of matching repeated keywords.',
      recommended: true,
    ),
    TaskModel(
      id: 'r9',
      title: 'Matching Information',
      skill: 'Reading',
      lessonCount: 10,
      level: 'Advanced',
      mastery: 0.30,
      description:
          'Locate scattered details across paragraphs with controlled scanning.',
    ),
    TaskModel(
      id: 'r10',
      title: 'Yes/No/Not Given',
      skill: 'Reading',
      lessonCount: 11,
      level: 'Advanced',
      mastery: 0.25,
      description:
          'Evaluate claims about the writer opinion and avoid outside assumptions.',
    ),
    TaskModel(
      id: 'l1',
      title: 'Form/Note Completion',
      skill: 'Listening',
      lessonCount: 9,
      level: 'Beginner',
      mastery: 0.75,
      description:
          'Listen for exact names, numbers, spelling, and short factual answers.',
      recommended: true,
    ),
    TaskModel(
      id: 'l2',
      title: 'Sentence Completion',
      skill: 'Listening',
      lessonCount: 8,
      level: 'Intermediate',
      mastery: 0.60,
      description:
          'Predict the missing word type and follow paraphrased audio cues.',
    ),
    TaskModel(
      id: 'l3',
      title: 'Map/Plan/Diagram Labelling',
      skill: 'Listening',
      lessonCount: 7,
      level: 'Intermediate',
      mastery: 0.30,
      description:
          'Track direction language, landmarks, and changes in speaker focus.',
      recommended: true,
    ),
    TaskModel(
      id: 'l4',
      title: 'Short Answer Questions',
      skill: 'Listening',
      lessonCount: 6,
      level: 'Intermediate',
      mastery: 0.50,
      description:
          'Capture short answers while filtering distractors and corrections.',
    ),
    TaskModel(
      id: 'l5',
      title: 'Multiple Choice',
      skill: 'Listening',
      lessonCount: 12,
      level: 'Advanced',
      mastery: 0.35,
      description:
          'Choose one or more answers after eliminating audio distractors.',
    ),
    TaskModel(
      id: 'l6',
      title: 'Matching',
      skill: 'Listening',
      lessonCount: 8,
      level: 'Advanced',
      mastery: 0.40,
      description:
          'Match speakers, opinions, or categories using paraphrased clues.',
    ),
    TaskModel(
      id: 'l7',
      title: 'Summary Completion',
      skill: 'Listening',
      lessonCount: 5,
      level: 'Advanced',
      mastery: 0.45,
      description: 'Follow a spoken summary and predict the exact answer form.',
    ),
  ];

  static const featuredLessons = <LessonModel>[
    LessonModel(
      id: 'r8-l1',
      taskTypeId: 'r8',
      exerciseId: 'r4-ex1',
      title: 'Find the paragraph purpose',
      subtitle: 'Separate main ideas from supporting examples.',
      durationLabel: '8 min',
      objective: 'Choose headings from paragraph function, not repeated words.',
      progress: 0.58,
    ),
    LessonModel(
      id: 'l1-l1',
      taskTypeId: 'l1',
      exerciseId: 'r4-ex1',
      title: 'Predict answer type before the gap',
      subtitle: 'Use form labels to expect names, numbers, and spellings.',
      durationLabel: '10 min',
      objective: 'Prepare answer forms before the speaker reaches the blank.',
      completed: true,
      progress: 1,
    ),
    LessonModel(
      id: 'l3-l1',
      taskTypeId: 'l3',
      exerciseId: 'r4-ex1',
      title: 'Track directions and landmarks',
      subtitle: 'Follow turns, positions, and speaker corrections.',
      durationLabel: '12 min',
      objective: 'Stay oriented while the speaker moves around the map.',
      progress: 0.30,
    ),
  ];

  static const defaultStrategySteps = <StudyStepModel>[
    StudyStepModel(
      number: '1',
      title: 'Read the question first',
      description:
          'Understand what the item asks before scanning or listening for evidence.',
    ),
    StudyStepModel(
      number: '2',
      title: 'Predict the answer form',
      description:
          'Decide whether you need a fact, opinion, location, number, or paraphrase.',
    ),
    StudyStepModel(
      number: '3',
      title: 'Match evidence, not keywords',
      description: 'Use meaning and context before trusting repeated words.',
    ),
    StudyStepModel(
      number: '4',
      title: 'Check the final constraint',
      description:
          'Confirm word limit, grammar, spelling, and whether the question is fully answered.',
    ),
  ];

  static const tfngStrategySteps = <StudyStepModel>[
    StudyStepModel(
      number: '1',
      title: 'Read the statement first',
      description: 'Understand the exact claim before scanning the passage.',
    ),
    StudyStepModel(
      number: '2',
      title: 'Locate the relevant section',
      description:
          'Use keywords and paraphrases to find the matching paragraph.',
    ),
    StudyStepModel(
      number: '3',
      title: 'Compare carefully',
      description:
          'Check if the passage agrees, contradicts, or simply does not mention the claim.',
    ),
    StudyStepModel(
      number: '4',
      title: 'Do not assume',
      description:
          'Not Given means the evidence is missing, not that the claim sounds likely.',
    ),
  ];

  static const defaultTraps = <CommonTrapModel>[
    CommonTrapModel(
      title: 'Word matching without meaning',
      description:
          'The same word may appear in a different context or support a different answer.',
    ),
    CommonTrapModel(
      title: 'Missing corrections',
      description:
          'IELTS audio often gives one answer, then corrects or narrows it.',
    ),
    CommonTrapModel(
      title: 'Using outside knowledge',
      description: 'Only the passage or audio can justify an answer.',
    ),
  ];

  static const tfngTraps = <CommonTrapModel>[
    CommonTrapModel(
      title: 'Confusing False with Not Given',
      description:
          'False needs direct contradiction. Not Given means the passage does not address it.',
    ),
    CommonTrapModel(
      title: 'Over-interpreting',
      description:
          'Do not add real-world knowledge or logical guesses that the text never states.',
    ),
    CommonTrapModel(
      title: 'Time-shift traps',
      description:
          'Words like still, no longer, used to, and has become often change the answer.',
    ),
  ];

  static const defaultExample = WorkedExampleModel(
    passage:
        'The visitor centre opens at 9 a.m. on weekdays and 10 a.m. on Sundays.',
    question: 'The visitor centre opens at the same time every day.',
    answer: 'False',
    explanation:
        'Weekdays and Sundays have different opening times, so the statement contradicts the text.',
  );

  static const tfngExample = WorkedExampleModel(
    passage: 'Melbourne was founded in 1835 by John Batman.',
    question: 'Melbourne was established in the 1830s.',
    answer: 'True',
    explanation:
        '1835 is in the 1830s, so the statement agrees with the passage.',
  );

  static const exerciseSets = <ExerciseSetModel>[
    ExerciseSetModel(
      id: 'r4-ex1',
      taskTypeId: 'r4',
      lessonId: 'r4-l1',
      title: 'Urban farming evidence drill',
      skill: 'Reading',
      questionType: 'True / False / Not Given',
      passageTitle: 'The Future of Urban Farming',
      durationMinutes: 20,
      passageContent: '''
Urban farming has evolved from a fringe concept to a mainstream movement reshaping how cities think about food production. Across the globe, rooftops, abandoned lots, and vertical structures are being transformed into productive agricultural spaces.

The economics of urban farming are compelling. Transportation costs drop dramatically when food is grown within city limits. A study by the Urban Agriculture Institute found that locally grown produce can reduce food miles by up to 96%, significantly cutting carbon emissions associated with food distribution.

However, critics argue that urban farming cannot scale to feed entire cities. Land in urban areas is expensive, and the yields per square metre often fall short of traditional agriculture. Professor Maria Chen of the University of Singapore notes that "urban farms excel at supplementary production - leafy greens, herbs, and speciality crops - but they are unlikely to replace rural farmland for staple crops."

Technology is changing these limitations. Vertical farming companies like AeroFarms and Plenty use controlled-environment agriculture to grow crops year-round, using 95% less water than conventional farming. LED lighting tuned to specific wavelengths accelerates plant growth while reducing energy costs by 40% compared to earlier indoor farming systems.

Community benefits extend beyond food production. Urban farms create green spaces that reduce the heat island effect, provide educational opportunities, and strengthen neighbourhood bonds. In Detroit, a network of over 1,400 community gardens has transformed vacant lots into productive community assets, creating jobs and improving access to fresh produce in food deserts.

The regulatory landscape remains complex. Zoning laws in many cities still classify agricultural activities as incompatible with urban land use. Cities like Melbourne and Tokyo have begun updating their planning frameworks to accommodate urban agriculture, but progress is uneven globally.''',
      questions: [
        ExerciseQuestionModel(
          id: 1,
          text:
              'Urban farming is still considered a fringe concept by most cities.',
          hint:
              'Check the first paragraph for the current status of urban farming.',
          options: ['True', 'False', 'Not Given'],
          correctAnswer: 'False',
          whyWrong:
              'The statement says urban farming is still fringe, but the passage says it has evolved into a mainstream movement.',
          cluePhrase: 'still considered a fringe concept',
          clueEvidence:
              'has evolved from a fringe concept to a mainstream movement',
          clueExplanation:
              'Has evolved from signals a change. The word still creates the contradiction.',
        ),
        ExerciseQuestionModel(
          id: 2,
          text: 'Locally grown produce can reduce food miles by up to 96%.',
          hint:
              'Look for statistics regarding food miles in the second paragraph.',
          options: ['True', 'False', 'Not Given'],
          correctAnswer: 'True',
          whyWrong:
              'The statement repeats the statistic given in the passage, so choosing False or Not Given ignores direct evidence.',
          cluePhrase: 'reduce food miles by up to 96%',
          clueEvidence:
              'locally grown produce can reduce food miles by up to 96%',
          clueExplanation:
              'The wording in the question matches the passage statistic exactly, so the correct answer is True.',
        ),
        ExerciseQuestionModel(
          id: 3,
          text:
              'Professor Chen believes urban farms will eventually replace rural farmland.',
          hint: 'Find Professor Maria Chen exact quote about staple crops.',
          options: ['True', 'False', 'Not Given'],
          correctAnswer: 'False',
          whyWrong:
              'The answer confuses supplementary production with replacement of rural farmland.',
          cluePhrase: 'will eventually replace',
          clueEvidence: 'unlikely to replace rural farmland for staple crops',
          clueExplanation:
              'The passage explicitly says urban farms are unlikely to replace rural farmland.',
        ),
        ExerciseQuestionModel(
          id: 4,
          text:
              'Melbourne has fully updated its planning frameworks for urban agriculture.',
          hint: 'Check the final paragraph about regulatory changes.',
          options: ['True', 'False', 'Not Given'],
          correctAnswer: 'Not Given',
          whyWrong:
              'The passage only says Melbourne has begun updating its frameworks. It does not say the update is complete.',
          cluePhrase: 'fully updated',
          clueEvidence: 'have begun updating their planning frameworks',
          clueExplanation: 'Begun updating does not prove full completion.',
        ),
      ],
    ),
  ];
}
