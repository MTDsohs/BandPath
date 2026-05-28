import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/cards/app_metric_card.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import '../controllers/admin_dashboard_controller.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';

class AdminDashboardView extends GetView<AdminDashboardController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading admin dashboard...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load dashboard',
            message: controller.errorMessage.value,
            onRetry: controller.loadDashboard,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Dashboard',
            subtitle:
                'Monitor learners, content readiness, and IELTS practice activity from one desktop workspace.',
          ),
          const SizedBox(height: AppSizes.xl),
          if (controller.kpis.isEmpty)
            const SizedBox(
              height: 320,
              child: EmptyState(
                title: 'No dashboard data',
                message: 'No Firestore KPI data is available yet.',
                icon: Icons.dashboard_outlined,
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    constraints.maxWidth >= 1180
                        ? 5
                        : constraints.maxWidth >= 820
                        ? 2
                        : 1;
                final itemWidth =
                    (constraints.maxWidth - (columns - 1) * AppSizes.lg) /
                    columns;

                return Wrap(
                  spacing: AppSizes.lg,
                  runSpacing: AppSizes.lg,
                  children:
                      controller.kpis
                          .map(
                            (kpi) => SizedBox(
                              width: itemWidth,
                              child: AppMetricCard(
                                label: kpi.label,
                                value: kpi.value,
                                helperText: kpi.helperText,
                                icon: kpi.icon,
                                accentColor: kpi.accentColor,
                              ),
                            ),
                          )
                          .toList(),
                );
              },
            ),
        ],
      );
    });
  }
}
