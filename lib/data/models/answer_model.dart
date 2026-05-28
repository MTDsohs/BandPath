class AnswerModel {
  const AnswerModel({
    required this.questionId,
    required this.value,
    this.isCorrect,
  });

  final String questionId;
  final String value;
  final bool? isCorrect;
}
