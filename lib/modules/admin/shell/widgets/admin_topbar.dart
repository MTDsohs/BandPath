import 'package:flutter/material.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/buttons/app_icon_button.dart';

class AdminTopbar extends StatelessWidget implements PreferredSizeWidget {
  const AdminTopbar({
    super.key,
    required this.title,
    this.onMenuPressed,
    this.onViewLearnerApp,
    this.adminName = 'Admin',
    this.adminEmail = '',
    this.onLogout,
    this.isLoggingOut = false,
  });

  final String title;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onViewLearnerApp;
  final String adminName;
  final String adminEmail;
  final VoidCallback? onLogout;
  final bool isLoggingOut;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (onMenuPressed != null) ...[
            IconButton(
              tooltip: 'Open admin menu',
              onPressed: onMenuPressed,
              icon: const Icon(Icons.menu),
            ),
            const SizedBox(width: AppSizes.sm),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const Text(
                  'BandPath Admin',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          AppButton(
            text: 'Learner app',
            icon: Icons.open_in_new,
            type: AppButtonType.outline,
            isFullWidth: false,
            height: 40,
            onPressed: onViewLearnerApp,
          ),
          const SizedBox(width: AppSizes.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  adminName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                if (adminEmail.isNotEmpty)
                  Text(
                    adminEmail,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.md),
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.surfaceSoft,
            child: Icon(
              Icons.admin_panel_settings_outlined,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          AppIconButton(
            icon: isLoggingOut ? Icons.hourglass_empty : Icons.logout,
            tooltip: 'Logout',
            onPressed: isLoggingOut ? null : onLogout,
            foregroundColor: AppColors.danger,
          ),
        ],
      ),
    );
  }
}
