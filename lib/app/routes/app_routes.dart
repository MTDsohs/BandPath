abstract class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const intro = '/intro';
  static const login = '/auth/login';
  static const register = '/auth/register';
  static const forgotPassword = '/auth/forgot-password';

  static const onboardingGoal = '/onboarding/goal';

  static const home = '/home';
  static const learn = '/learn';
  static const practice = '/practice';
  static const practiceExam = '/practice/exam';
  static const review = '/review';
  static const progress = '/progress';
  static const settings = '/settings';

  static const editGoal = '/settings/edit-goal';
  static const notifications = '/settings/notifications';
  static const helpFaq = '/settings/help-faq';
  static const reportIssue = '/settings/report-issue';
  static const privacyTerms = '/settings/privacy-terms';

  static const taskTypeDetail = '/learn/task-type-detail';
  static const exercise = '/learn/task-type-detail/exercise';

  static const reviewResult = '/review/result';
  static const reviewDetail = '/review/detail';

  // admin

  static const adminDashboard = '/admin/dashboard';
  static const adminUsers = '/admin/users';
  static const adminUserDetail = '/admin/users/:uid';
  static const adminTaskTypes = '/admin/content/task-types';
  static const adminLessons = '/admin/content/lessons';
  static const adminLessonResources = '/admin/content/resources';
  static const adminQuestions = '/admin/content/questions';
  static const adminPracticeSets = '/admin/content/practice-sets';
  static const adminPracticeSetQuestions =
      '/admin/content/practice-sets/:setId/questions';
  static const adminPracticePassages = '/admin/content/practice-passages';
  static const adminListeningSections = '/admin/content/listening-sections';
  static const adminTimerConfigs = '/admin/content/timer-configs';
  static const adminReview = '/admin/review';
  static const adminSessions = '/admin/monitoring/sessions';
  static const adminSessionDetail = '/admin/monitoring/sessions/:sessionId';
  static const adminSystem = '/admin/system';
  static const adminNotAuthorized = '/admin/not-authorized';

  static String adminUserDetailPath(String uid) => '/admin/users/$uid';
  static String adminPracticeSetQuestionsPath(String setId) =>
      '/admin/content/practice-sets/$setId/questions';
  static String adminSessionDetailPath(String sessionId) =>
      '/admin/monitoring/sessions/$sessionId';
}
