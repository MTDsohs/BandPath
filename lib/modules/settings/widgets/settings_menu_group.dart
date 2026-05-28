import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cards/app_card.dart';

class SettingsMenuGroup extends StatelessWidget {
  const SettingsMenuGroup({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildTile(
            Icons.help_outline,
            'Help & FAQ',
            () => Get.toNamed(AppRoutes.helpFaq),
          ),
          const Divider(height: 1),
          _buildTile(
            Icons.error_outline,
            'Report issue',
            () => Get.toNamed(AppRoutes.reportIssue),
          ),
          const Divider(height: 1),
          _buildTile(
            Icons.shield_outlined,
            'Privacy & Terms',
            () => Get.toNamed(AppRoutes.privacyTerms),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary, size: 22),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.textMuted,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
