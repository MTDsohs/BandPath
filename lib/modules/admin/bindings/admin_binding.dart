import 'package:get/get.dart';

import 'package:bandpath/data/repositories/auth_repository.dart';
import 'package:bandpath/data/repositories/activity_log_repository.dart';
import 'package:bandpath/data/repositories/admin_dashboard_repository.dart';
import 'package:bandpath/data/repositories/admin_review_repository.dart';
import 'package:bandpath/data/repositories/admin_session_repository.dart';
import 'package:bandpath/data/repositories/admin_user_repository.dart';
import 'package:bandpath/data/repositories/audio_asset_repository.dart';
import 'package:bandpath/data/repositories/lesson_repository.dart';
import 'package:bandpath/data/repositories/lesson_resource_repository.dart';
import 'package:bandpath/data/repositories/listening_section_repository.dart';
import 'package:bandpath/data/repositories/practice_passage_repository.dart';
import 'package:bandpath/data/repositories/practice_set_repository.dart';
import 'package:bandpath/data/repositories/publishing_repository.dart';
import 'package:bandpath/data/repositories/qa_issue_repository.dart';
import 'package:bandpath/data/repositories/question_bank_repository.dart';
import 'package:bandpath/data/repositories/task_type_repository.dart';
import 'package:bandpath/data/repositories/timer_config_repository.dart';
import 'package:bandpath/data/repositories/user_repository.dart';
import 'package:bandpath/data/services/firebase/firestore_service.dart';
import 'package:bandpath/data/services/local/audio_service.dart';
import '../content/lesson_resources/controllers/admin_lesson_resources_controller.dart';
import '../content/lessons/controllers/admin_lessons_controller.dart';
import '../content/questions/controllers/admin_questions_controller.dart';
import '../content/task_types/controllers/admin_task_types_controller.dart';
import '../dashboard/controllers/admin_dashboard_controller.dart';
import '../monitoring/sessions/controllers/admin_session_detail_controller.dart';
import '../monitoring/sessions/controllers/admin_sessions_controller.dart';
import '../practice/listening_sections/controllers/admin_listening_sections_controller.dart';
import '../practice/practice_passages/controllers/admin_practice_passages_controller.dart';
import '../practice/practice_set_questions/controllers/admin_practice_set_questions_controller.dart';
import '../practice/practice_sets/controllers/admin_practice_sets_controller.dart';
import '../practice/timer_configs/controllers/admin_timer_configs_controller.dart';
import '../review/controllers/admin_review_controller.dart';
import '../shell/controllers/admin_shell_controller.dart';
import '../system/controllers/admin_system_controller.dart';
import '../users/controllers/admin_user_detail_controller.dart';
import '../users/controllers/admin_users_controller.dart';

class AdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminShellController>(
      () => AdminShellController(
        Get.find<AuthRepository>(),
        Get.find<UserRepository>(),
      ),
    );
    Get.lazyPut<AdminDashboardRepository>(
      () => AdminDashboardRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<AdminUserRepository>(
      () => AdminUserRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<AdminSessionRepository>(
      () => AdminSessionRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<AdminReviewRepository>(
      () => AdminReviewRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<TaskTypeRepository>(
      () => TaskTypeRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<LessonResourceRepository>(
      () => LessonResourceRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<QuestionBankRepository>(
      () => QuestionBankRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<PracticeSetRepository>(
      () => PracticeSetRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<PracticePassageRepository>(
      () => PracticePassageRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<ListeningSectionRepository>(
      () => ListeningSectionRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<TimerConfigRepository>(
      () => TimerConfigRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<PublishingRepository>(
      () => PublishingRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<QaIssueRepository>(
      () => QaIssueRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<ActivityLogRepository>(
      () => ActivityLogRepository(Get.find<FirestoreService>()),
    );
    Get.lazyPut<AdminDashboardController>(
      () => AdminDashboardController(Get.find<AdminDashboardRepository>()),
    );
    Get.lazyPut<AdminUsersController>(
      () => AdminUsersController(
        Get.find<AdminUserRepository>(),
        Get.find<AuthRepository>(),
      ),
    );
    Get.lazyPut<AdminSessionsController>(
      () => AdminSessionsController(Get.find<AdminSessionRepository>()),
    );
    Get.lazyPut<AdminSessionDetailController>(
      () => AdminSessionDetailController(Get.find<AdminSessionRepository>()),
    );
    Get.lazyPut<AdminUserDetailController>(
      () => AdminUserDetailController(
        Get.find<AdminUserRepository>(),
        Get.find<AuthRepository>(),
      ),
    );
    Get.lazyPut<AdminTaskTypesController>(
      () => AdminTaskTypesController(Get.find<TaskTypeRepository>()),
    );
    Get.lazyPut<AdminLessonsController>(
      () => AdminLessonsController(
        Get.find<LessonRepository>(),
        Get.find<TaskTypeRepository>(),
        Get.find<PracticeSetRepository>(),
      ),
    );
    Get.lazyPut<AdminLessonResourcesController>(
      () => AdminLessonResourcesController(
        Get.find<LessonResourceRepository>(),
        Get.find<TaskTypeRepository>(),
      ),
    );
    Get.lazyPut<AdminQuestionsController>(
      () => AdminQuestionsController(
        Get.find<QuestionBankRepository>(),
        Get.find<TaskTypeRepository>(),
        Get.find<AudioService>(),
        Get.find<AudioAssetRepository>(),
      ),
    );
    Get.lazyPut<AdminPracticeSetsController>(
      () => AdminPracticeSetsController(
        Get.find<PracticeSetRepository>(),
        Get.find<TimerConfigRepository>(),
        Get.find<TaskTypeRepository>(),
      ),
    );
    Get.lazyPut<AdminPracticeSetQuestionsController>(
      () => AdminPracticeSetQuestionsController(
        Get.find<PracticeSetRepository>(),
        Get.find<QuestionBankRepository>(),
      ),
    );
    Get.lazyPut<AdminPracticePassagesController>(
      () => AdminPracticePassagesController(
        Get.find<PracticePassageRepository>(),
        Get.find<PracticeSetRepository>(),
      ),
    );
    Get.lazyPut<AdminListeningSectionsController>(
      () => AdminListeningSectionsController(
        Get.find<ListeningSectionRepository>(),
        Get.find<PracticeSetRepository>(),
        Get.find<AudioService>(),
        Get.find<AudioAssetRepository>(),
      ),
    );
    Get.lazyPut<AdminTimerConfigsController>(
      () => AdminTimerConfigsController(Get.find<TimerConfigRepository>()),
    );
    Get.lazyPut<AdminReviewController>(
      () => AdminReviewController(
        Get.find<AdminReviewRepository>(),
        Get.find<LessonRepository>(),
      ),
    );
    Get.lazyPut<AdminSystemController>(
      () => AdminSystemController(
        Get.find<PublishingRepository>(),
        Get.find<QaIssueRepository>(),
        Get.find<ActivityLogRepository>(),
        Get.find<AuthRepository>(),
      ),
    );
  }
}
