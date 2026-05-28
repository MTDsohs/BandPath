import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/data/repositories/admin_dashboard_repository.dart';

class AdminDashboardKpi {
  const AdminDashboardKpi({
    required this.label,
    required this.value,
    required this.helperText,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final String value;
  final String helperText;
  final IconData icon;
  final Color accentColor;
}

class AdminDashboardController extends GetxController {
  AdminDashboardController(this._repository);

  final AdminDashboardRepository _repository;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<AdminDashboardSummary> summary = Rxn<AdminDashboardSummary>();

  List<AdminDashboardKpi> get kpis {
    final data = summary.value;
    if (data == null) return const [];

    return [
      AdminDashboardKpi(
        label: 'Total users',
        value: _intValue(data.totalUsers),
        helperText: 'Learner accounts only',
        icon: Icons.groups_outlined,
        accentColor: AppColors.primary,
      ),
      AdminDashboardKpi(
        label: 'Active users',
        value: _intValue(data.activeUsers),
        helperText: 'status = active',
        icon: Icons.verified_user_outlined,
        accentColor: AppColors.secondary,
      ),
      AdminDashboardKpi(
        label: 'Completed sessions',
        value:
            data.completedSessions == null
                ? 'N/A'
                : _intValue(data.completedSessions!),
        helperText: 'From sessions collection',
        icon: Icons.assignment_turned_in_outlined,
        accentColor: AppColors.practice,
      ),
      AdminDashboardKpi(
        label: 'Average accuracy',
        value:
            data.averageAccuracy == null
                ? 'N/A'
                : '${_percentValue(data.averageAccuracy!)}%',
        helperText: 'From user_progress collection',
        icon: Icons.speed_outlined,
        accentColor: AppColors.progress,
      ),
      AdminDashboardKpi(
        label: 'Open QA issues',
        value:
            data.openQaIssues == null ? 'N/A' : _intValue(data.openQaIssues!),
        helperText: 'Open, pending, or in review',
        icon: Icons.report_problem_outlined,
        accentColor: AppColors.warning,
      ),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      summary.value = await _repository.getDashboardSummary();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  String _intValue(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  int _percentValue(double value) {
    final normalized = value <= 1 ? value * 100 : value;
    return normalized.round();
  }
}
