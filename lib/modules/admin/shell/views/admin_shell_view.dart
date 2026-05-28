import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';
import 'package:bandpath/modules/admin/practice/practice_set_questions/controllers/admin_practice_set_questions_controller.dart';
import 'package:bandpath/modules/admin/monitoring/sessions/controllers/admin_session_detail_controller.dart';
import 'package:bandpath/modules/admin/users/controllers/admin_user_detail_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_sidebar.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_topbar.dart';
import 'package:bandpath/modules/admin/content/lesson_resources/views/admin_lesson_resources_view.dart';
import 'package:bandpath/modules/admin/content/lessons/views/admin_lessons_view.dart';
import 'package:bandpath/modules/admin/content/questions/views/admin_questions_view.dart';
import 'package:bandpath/modules/admin/content/task_types/views/admin_task_types_view.dart';
import 'package:bandpath/modules/admin/dashboard/views/admin_dashboard_view.dart';
import 'package:bandpath/modules/admin/monitoring/sessions/views/admin_session_detail_view.dart';
import 'package:bandpath/modules/admin/monitoring/sessions/views/admin_sessions_view.dart';
import 'package:bandpath/modules/admin/practice/listening_sections/views/admin_listening_sections_view.dart';
import 'package:bandpath/modules/admin/practice/practice_passages/views/admin_practice_passages_view.dart';
import 'package:bandpath/modules/admin/practice/practice_set_questions/views/admin_practice_set_questions_view.dart';
import 'package:bandpath/modules/admin/practice/practice_sets/views/admin_practice_sets_view.dart';
import 'package:bandpath/modules/admin/practice/timer_configs/views/admin_timer_configs_view.dart';
import 'package:bandpath/modules/admin/review/views/admin_review_view.dart';
import 'package:bandpath/modules/admin/system/views/admin_system_view.dart';
import 'package:bandpath/modules/admin/users/views/admin_user_detail_view.dart';
import 'package:bandpath/modules/admin/users/views/admin_users_view.dart';

class AdminShellView extends StatefulWidget {
  const AdminShellView({super.key});

  @override
  State<AdminShellView> createState() => _AdminShellViewState();
}

class _AdminShellViewState extends State<AdminShellView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  AdminShellController get controller => Get.find<AdminShellController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isCheckingAccess.value || !controller.isAuthorized.value) {
        return const Scaffold(
          backgroundColor: AppColors.background,
          body: AppLoading(message: 'Checking admin access...'),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 900;

          if (isCompact) {
            return Scaffold(
              key: _scaffoldKey,
              backgroundColor: AppColors.background,
              drawer: Drawer(
                width: 280,
                child: AdminSidebar(
                  isCollapsed: controller.isSidebarCollapsed.value,
                  isDrawer: true,
                  onToggle: controller.toggleSidebar,
                ),
              ),
              appBar: AdminTopbar(
                title: controller.currentTitle,
                adminName: controller.adminName,
                adminEmail: controller.adminEmail,
                isLoggingOut: controller.isLoggingOut.value,
                onLogout: controller.logout,
                onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
                onViewLearnerApp: () => Get.toNamed(AppRoutes.home),
              ),
              body: _AdminContent(child: _AdminBody(controller: controller)),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                AdminSidebar(
                  isCollapsed: controller.isSidebarCollapsed.value,
                  onToggle: controller.toggleSidebar,
                ),
                Expanded(
                  child: Column(
                    children: [
                      AdminTopbar(
                        title: controller.currentTitle,
                        adminName: controller.adminName,
                        adminEmail: controller.adminEmail,
                        isLoggingOut: controller.isLoggingOut.value,
                        onLogout: controller.logout,
                        onViewLearnerApp: () => Get.toNamed(AppRoutes.home),
                      ),
                      Expanded(
                        child: _AdminContent(
                          child: _AdminBody(controller: controller),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _AdminBody extends StatelessWidget {
  const _AdminBody({required this.controller});

  final AdminShellController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return KeyedSubtree(
        key: ValueKey(
          '${controller.currentRoute.value}:${controller.selectedUserId.value}:${controller.selectedSessionId.value}:${controller.selectedPracticeSetId.value}',
        ),
        child: _buildBody(controller.currentRoute.value),
      );
    });
  }

  Widget _buildBody(String route) {
    switch (route) {
      case AppRoutes.adminUsers:
        return const AdminUsersView();
      case AppRoutes.adminUserDetail:
        _loadAfterBuild(
          () => Get.find<AdminUserDetailController>().loadUserDetail(
            controller.selectedUserId.value,
          ),
        );
        return const AdminUserDetailView();
      case AppRoutes.adminTaskTypes:
        return const AdminTaskTypesView();
      case AppRoutes.adminLessons:
        return const AdminLessonsView();
      case AppRoutes.adminLessonResources:
        return const AdminLessonResourcesView();
      case AppRoutes.adminQuestions:
        return const AdminQuestionsView();
      case AppRoutes.adminPracticeSets:
        return const AdminPracticeSetsView();
      case AppRoutes.adminPracticeSetQuestions:
        _loadAfterBuild(
          () => Get.find<AdminPracticeSetQuestionsController>().loadMapping(),
        );
        return const AdminPracticeSetQuestionsView();
      case AppRoutes.adminPracticePassages:
        return const AdminPracticePassagesView();
      case AppRoutes.adminListeningSections:
        return const AdminListeningSectionsView();
      case AppRoutes.adminTimerConfigs:
        return const AdminTimerConfigsView();
      case AppRoutes.adminReview:
        return const AdminReviewView();
      case AppRoutes.adminSessions:
        return const AdminSessionsView();
      case AppRoutes.adminSessionDetail:
        _loadAfterBuild(
          () => Get.find<AdminSessionDetailController>().loadSessionDetail(),
        );
        return const AdminSessionDetailView();
      case AppRoutes.adminSystem:
        return const AdminSystemView();
      case AppRoutes.adminDashboard:
      default:
        return const AdminDashboardView();
    }
  }

  void _loadAfterBuild(VoidCallback load) {
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }
}

class _AdminContent extends StatelessWidget {
  const _AdminContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: child,
        ),
      ),
    );
  }
}
