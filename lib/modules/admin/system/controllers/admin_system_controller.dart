import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/data/models/activity_log_model.dart';
import 'package:bandpath/data/models/publishing_record_model.dart';
import 'package:bandpath/data/models/qa_issue_model.dart';
import 'package:bandpath/data/repositories/activity_log_repository.dart';
import 'package:bandpath/data/repositories/auth_repository.dart';
import 'package:bandpath/data/repositories/publishing_repository.dart';
import 'package:bandpath/data/repositories/qa_issue_repository.dart';
import 'package:bandpath/modules/admin/shell/controllers/admin_shell_controller.dart';

class AdminSystemController extends GetxController {
  AdminSystemController(
    this._publishingRepository,
    this._qaIssueRepository,
    this._activityLogRepository,
    this._authRepository,
  );

  final PublishingRepository _publishingRepository;
  final QaIssueRepository _qaIssueRepository;
  final ActivityLogRepository _activityLogRepository;
  final AuthRepository _authRepository;

  final publishEntityIdController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxString publishingEntityTypeFilter = ''.obs;
  final RxString publishingActionFilter = ''.obs;
  final RxString qaStatusFilter = ''.obs;
  final RxString qaSeverityFilter = ''.obs;
  final RxString selectedPublishEntityType = 'lesson'.obs;
  final RxString selectedPublishTargetStatus = ContentStatus.published.obs;

  final RxList<PublishingRecordModel> publishingRecords =
      <PublishingRecordModel>[].obs;
  final RxList<QaIssueModel> qaIssues = <QaIssueModel>[].obs;
  final RxList<ActivityLogModel> activityLogs = <ActivityLogModel>[].obs;

  List<String> get entityTypeOptions => const [
    '',
    'task_type',
    'lesson',
    'lesson_resource',
    'question',
    'practice_set',
    'practice_passage',
    'listening_section',
    'timer_config',
  ];

  List<String> get publishEntityTypeOptions =>
      entityTypeOptions.where((item) => item.isNotEmpty).toList();

  List<String> get actionOptions => const ['', 'publish', 'archive'];

  List<String> get targetStatusOptions => const [
    ContentStatus.published,
    ContentStatus.ready,
  ];

  List<String> get qaStatusOptions => const ['', ...QaIssueStatus.values];
  List<String> get qaSeverityOptions => const ['', ...QaIssueSeverity.values];

  @override
  void onInit() {
    super.onInit();
    loadSystemData();
  }

  @override
  void onClose() {
    publishEntityIdController.dispose();
    super.onClose();
  }

  void updatePublishingEntityTypeFilter(String? value) {
    publishingEntityTypeFilter.value = value ?? '';
    loadPublishingRecords();
  }

  void updatePublishingActionFilter(String? value) {
    publishingActionFilter.value = value ?? '';
    loadPublishingRecords();
  }

  void updateQaStatusFilter(String? value) {
    qaStatusFilter.value = value ?? '';
    loadQaIssues();
  }

  void updateQaSeverityFilter(String? value) {
    qaSeverityFilter.value = value ?? '';
    loadQaIssues();
  }

  void updatePublishEntityType(String? value) {
    selectedPublishEntityType.value = value ?? 'lesson';
  }

  void updatePublishTargetStatus(String? value) {
    selectedPublishTargetStatus.value = value ?? ContentStatus.published;
  }

  Future<void> loadSystemData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await Future.wait([
        loadPublishingRecords(setLoading: false),
        loadQaIssues(setLoading: false),
        loadActivityLogs(setLoading: false),
      ]);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPublishingRecords({bool setLoading = true}) async {
    await _runLoad(setLoading, () async {
      final items = await _publishingRepository.getPublishingRecords(
        entityType: publishingEntityTypeFilter.value,
        action: publishingActionFilter.value,
      );
      publishingRecords.assignAll(items);
    });
  }

  Future<void> loadQaIssues({bool setLoading = true}) async {
    await _runLoad(setLoading, () async {
      final items = await _qaIssueRepository.getQaIssues(
        status: qaStatusFilter.value,
        severity: qaSeverityFilter.value,
      );
      qaIssues.assignAll(items);
    });
  }

  Future<void> loadActivityLogs({bool setLoading = true}) async {
    await _runLoad(setLoading, () async {
      final items = await _activityLogRepository.getActivityLogs();
      activityLogs.assignAll(items);
    });
  }

  Future<void> publishSelectedEntity() async {
    final entityId = publishEntityIdController.text.trim();
    if (entityId.isEmpty) {
      errorMessage.value = 'Entity id is required.';
      return;
    }
    await publishEntity(
      entityType: selectedPublishEntityType.value,
      entityId: entityId,
      targetStatus: selectedPublishTargetStatus.value,
    );
  }

  Future<void> publishEntity({
    required String entityType,
    required String entityId,
    required String targetStatus,
  }) async {
    await _runAction(() async {
      await _publishingRepository.publishEntity(
        entityType: entityType,
        entityId: entityId,
        targetStatus: targetStatus,
        actorId: _actorId,
        actorEmail: _actorEmail,
      );
    }, 'Entity published.');
  }

  Future<void> archiveEntity(String entityType, String entityId) async {
    await _runAction(() async {
      await _publishingRepository.archiveEntity(
        entityType: entityType,
        entityId: entityId,
        actorId: _actorId,
        actorEmail: _actorEmail,
      );
    }, 'Entity archived.');
  }

  Future<void> resolveQaIssue(String id) async {
    await _runAction(() async {
      final issue = await _qaIssueRepository.getQaIssueById(id);
      await _qaIssueRepository.resolveQaIssue(id);
      if (issue != null) {
        await _writeActivityLog('resolve_qa_issue', issue);
      }
    }, 'QA issue resolved.');
  }

  Future<void> ignoreQaIssue(String id) async {
    await _runAction(() async {
      final issue = await _qaIssueRepository.getQaIssueById(id);
      await _qaIssueRepository.ignoreQaIssue(id);
      if (issue != null) {
        await _writeActivityLog('ignore_qa_issue', issue);
      }
    }, 'QA issue ignored.');
  }

  Future<void> archiveQaIssue(String id) async {
    await _runAction(() async {
      final issue = await _qaIssueRepository.getQaIssueById(id);
      await _qaIssueRepository.archiveQaIssue(id);
      if (issue != null) {
        await _writeActivityLog('archive_qa_issue', issue);
      }
    }, 'QA issue archived.');
  }

  void openEntity(String entityType, String entityId) {
    final shellController = Get.find<AdminShellController>();
    switch (entityType) {
      case 'lesson':
        shellController.setPage(AppRoutes.adminLessons);
        break;
      case 'task_type':
        shellController.setPage(AppRoutes.adminTaskTypes);
        break;
      case 'lesson_resource':
        shellController.setPage(AppRoutes.adminLessonResources);
        break;
      case 'question':
        shellController.setPage(AppRoutes.adminQuestions);
        break;
      case 'practice_set':
        shellController.setPage(AppRoutes.adminPracticeSets);
        break;
      case 'practice_passage':
        shellController.setPage(AppRoutes.adminPracticePassages);
        break;
      case 'listening_section':
        shellController.setPage(AppRoutes.adminListeningSections);
        break;
      case 'timer_config':
        shellController.setPage(AppRoutes.adminTimerConfigs);
        break;
      default:
        errorMessage.value = 'No admin route for $entityType/$entityId.';
    }
  }

  Future<void> _runLoad(bool setLoading, Future<void> Function() action) async {
    try {
      if (setLoading) isLoading.value = true;
      errorMessage.value = '';
      await action();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      if (setLoading) isLoading.value = false;
    }
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String message,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      actionMessage.value = '';
      await action();
      actionMessage.value = message;
      await loadSystemData();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _writeActivityLog(String action, QaIssueModel issue) {
    return _activityLogRepository.createActivityLog(
      ActivityLogModel(
        id: '',
        actorId: _actorId,
        actorEmail: _actorEmail,
        action: action,
        entityType: issue.entityType,
        entityId: issue.entityId,
        message: '$action ${issue.entityType}/${issue.entityId}',
        metadata: {'qa_issue_id': issue.id, 'severity': issue.severity},
      ),
    );
  }

  String get _actorId => _authRepository.currentUser?.uid ?? '';
  String get _actorEmail => _authRepository.currentUser?.email ?? 'admin';
}
