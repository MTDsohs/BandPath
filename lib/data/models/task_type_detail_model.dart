import 'lesson_model.dart';
import 'task_model.dart';

class StudyStepModel {
  const StudyStepModel({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;
}

class CommonTrapModel {
  const CommonTrapModel({required this.title, required this.description});

  final String title;
  final String description;
}

class WorkedExampleModel {
  const WorkedExampleModel({
    required this.passage,
    required this.question,
    required this.answer,
    required this.explanation,
  });

  final String passage;
  final String question;
  final String answer;
  final String explanation;
}

class TaskTypeDetailModel {
  const TaskTypeDetailModel({
    required this.task,
    required this.overview,
    required this.strategySteps,
    required this.commonTraps,
    required this.workedExample,
    required this.lessons,
  });

  final TaskModel task;
  final String overview;
  final List<StudyStepModel> strategySteps;
  final List<CommonTrapModel> commonTraps;
  final WorkedExampleModel workedExample;
  final List<LessonModel> lessons;

  TaskTypeDetailModel copyWith({
    TaskModel? task,
    String? overview,
    List<StudyStepModel>? strategySteps,
    List<CommonTrapModel>? commonTraps,
    WorkedExampleModel? workedExample,
    List<LessonModel>? lessons,
  }) {
    return TaskTypeDetailModel(
      task: task ?? this.task,
      overview: overview ?? this.overview,
      strategySteps: strategySteps ?? this.strategySteps,
      commonTraps: commonTraps ?? this.commonTraps,
      workedExample: workedExample ?? this.workedExample,
      lessons: lessons ?? this.lessons,
    );
  }
}
