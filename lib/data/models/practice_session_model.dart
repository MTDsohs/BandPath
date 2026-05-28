import 'answer_model.dart';

class PracticeSessionModel {
  const PracticeSessionModel({
    required this.id,
    required this.skill,
    required this.scope,
    required this.mode,
    required this.title,
    this.taskTypeId,
    this.part,
    this.answers = const [],
    this.progress = 0,
  });

  final String id;
  final String skill;
  final String scope;
  final String mode;
  final String title;
  final String? taskTypeId;
  final String? part;
  final List<AnswerModel> answers;
  final double progress;
}
