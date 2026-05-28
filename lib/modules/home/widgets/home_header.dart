import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good afternoon',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            Text(
              "Let's keep your momentum going",
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () => Get.toNamed(AppRoutes.notifications),
            ),
            IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: () => Get.toNamed(AppRoutes.settings),
            ),
          ],
        ),
      ],
    );
  }
}
