import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';

class AdminNotAuthorizedView extends StatelessWidget {
  const AdminNotAuthorizedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 56,
                  color: AppColors.danger,
                ),
                const SizedBox(height: AppSizes.lg),
                Text(
                  'Admin access required',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSizes.sm),
                const Text(
                  'Your account does not have permission to open the BandPath admin console.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.xl),
                AppButton(
                  text: 'Back to learner app',
                  isFullWidth: false,
                  onPressed: () => Get.offAllNamed(AppRoutes.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
