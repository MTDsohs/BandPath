class ProgressModel {
  const ProgressModel({
    required this.overallMastery,
    required this.readingMastery,
    required this.listeningMastery,
    required this.readingGrowth,
    required this.listeningGrowth,
    required this.studyStreak,
    required this.minutesThisWeek,
    required this.weeklyTargetHours,
    required this.examDate,
    required this.completedSessions,
  });

  final double overallMastery;
  final double readingMastery;
  final double listeningMastery;
  final double readingGrowth;
  final double listeningGrowth;
  final int studyStreak;
  final int minutesThisWeek;
  final int weeklyTargetHours;
  final DateTime examDate;
  final int completedSessions;

  double get weeklyStudyProgress {
    if (weeklyTargetHours <= 0) return 0;
    return (minutesThisWeek / (weeklyTargetHours * 60)).clamp(0, 1);
  }

  int get daysUntilExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(examDate.year, examDate.month, examDate.day);
    return examDay.difference(today).inDays.clamp(0, 9999);
  }

  double get hoursRemainingThisWeek {
    final studiedHours = minutesThisWeek / 60;
    final remaining = weeklyTargetHours - studiedHours;
    return remaining < 0 ? 0 : remaining;
  }
}
