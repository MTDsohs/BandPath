import 'package:get/get.dart';

import '../../modules/admin/bindings/admin_binding.dart';
import '../../modules/admin/shell/views/admin_not_authorized_view.dart';
import '../../modules/admin/shell/views/admin_shell_view.dart';
import '../../modules/auth/bindings/auth_binding.dart';
import '../../modules/auth/views/forgot_password_view.dart';
import '../../modules/auth/views/intro_view.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/auth/views/register_view.dart';
import '../../modules/home/bindings/home_binding.dart';
import '../../modules/home/views/home_view.dart';
import '../../modules/learn/bindings/exercise_binding.dart';
import '../../modules/learn/bindings/learn_binding.dart';
import '../../modules/learn/bindings/task_type_detail_binding.dart';
import '../../modules/learn/views/exercise_view.dart';
import '../../modules/learn/views/learn_view.dart';
import '../../modules/learn/views/task_type_detail_view.dart';
import '../../modules/onboarding/bindings/onboarding_binding.dart';
import '../../modules/onboarding/views/goal_setup_view.dart';
import '../../modules/practice/bindings/practice_binding.dart';
import '../../modules/practice/bindings/practice_exam_binding.dart';
import '../../modules/practice/views/practice_exam_view.dart';
import '../../modules/practice/views/practice_view.dart';
import '../../modules/progress/bindings/progress_binding.dart';
import '../../modules/progress/views/progress_view.dart';
import '../../modules/review/bindings/review_binding.dart';
import '../../modules/review/views/review_detail_view.dart';
import '../../modules/review/views/review_result_view.dart';
import '../../modules/settings/bindings/settings_binding.dart';
import '../../modules/settings/views/edit_goal_view.dart';
import '../../modules/settings/views/help_faq_view.dart';
import '../../modules/settings/views/notifications_view.dart';
import '../../modules/settings/views/privacy_terms_view.dart';
import '../../modules/settings/views/report_issue_view.dart';
import '../../modules/settings/views/settings_view.dart';
import '../../modules/splash/bindings/splash_binding.dart';
import '../../modules/splash/views/splash_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(name: AppRoutes.intro, page: () => const IntroView()),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.onboardingGoal,
      page: () => const GoalSetupView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.learn,
      page: () => const LearnView(),
      binding: LearnBinding(),
    ),
    GetPage(
      name: AppRoutes.practice,
      page: () => const PracticeView(),
      binding: PracticeBinding(),
    ),
    GetPage(
      name: AppRoutes.practiceExam,
      page: () => const PracticeExamView(),
      binding: PracticeExamBinding(),
    ),
    GetPage(
      name: AppRoutes.reviewResult,
      page: () => const ReviewResultView(),
      binding: ReviewBinding(),
    ),
    GetPage(
      name: AppRoutes.reviewDetail,
      page: () => const ReviewDetailView(),
      binding: ReviewBinding(),
    ),
    GetPage(
      name: AppRoutes.progress,
      page: () => const ProgressView(),
      binding: ProgressBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.editGoal,
      page: () => const EditGoalView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: SettingsBinding(),
    ),
    GetPage(name: AppRoutes.helpFaq, page: () => const HelpFaqView()),
    GetPage(
      name: AppRoutes.reportIssue,
      page: () => const ReportIssueView(),
      binding: SettingsBinding(),
    ),
    GetPage(name: AppRoutes.privacyTerms, page: () => const PrivacyTermsView()),
    GetPage(
      name: AppRoutes.taskTypeDetail,
      page: () => const TaskTypeDetailView(),
      binding: TaskTypeDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.exercise,
      page: () => const ExerciseView(),
      binding: ExerciseBinding(),
    ),

    // admin
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminUsers,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminUserDetail,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminTaskTypes,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminLessons,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminLessonResources,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminQuestions,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminPracticeSets,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminPracticeSetQuestions,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminPracticePassages,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminListeningSections,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminTimerConfigs,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminReview,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminSessions,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminSessionDetail,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminSystem,
      page: () => const AdminShellView(),
      binding: AdminBinding(),
    ),
    GetPage(
      name: AppRoutes.adminNotAuthorized,
      page: () => const AdminNotAuthorizedView(),
    ),
  ];
}
