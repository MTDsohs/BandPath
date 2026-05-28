class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.skill,
    required this.lessonCount,
    required this.level,
    required this.mastery,
    required this.description,
    this.recommended = false,
  });

  final String id;
  final String title;
  final String skill;
  final int lessonCount;
  final String level;
  final double mastery;
  final String description;
  final bool recommended;

  TaskModel copyWith({
    String? id,
    String? title,
    String? skill,
    int? lessonCount,
    String? level,
    double? mastery,
    String? description,
    bool? recommended,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      skill: skill ?? this.skill,
      lessonCount: lessonCount ?? this.lessonCount,
      level: level ?? this.level,
      mastery: mastery ?? this.mastery,
      description: description ?? this.description,
      recommended: recommended ?? this.recommended,
    );
  }
}
