import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../constants/app_sizes.dart';
import 'app_bottom_nav.dart';
import '../../../app/routes/app_routes.dart';

class BandPathShell extends StatelessWidget {
  const BandPathShell({
    super.key,
    required this.currentIndex,
    required this.body,
  });

  final int currentIndex;
  final Widget body;

  void _onTap(int index) {
    switch (index) {
      case 0:
        Get.offNamed(AppRoutes.home);
        break;
      case 1:
        Get.offNamed(AppRoutes.learn);
        break;
      case 2:
        Get.offNamed(AppRoutes.practice);
        break;
      case 3:
        Get.offNamed(AppRoutes.progress);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageMaxWidth),
            child: body,
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        onChanged: _onTap,
        items: const [
          AppBottomNavItem(
            label: 'Home',
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
          ),
          AppBottomNavItem(
            label: 'Learn',
            icon: Icons.menu_book_outlined,
            activeIcon: Icons.menu_book,
          ),
          AppBottomNavItem(
            label: 'Practice',
            icon: Icons.edit_note_outlined,
            activeIcon: Icons.edit_note,
          ),
          AppBottomNavItem(
            label: 'Progress',
            icon: Icons.show_chart_outlined,
            activeIcon: Icons.show_chart,
          ),
        ],
      ),
    );
  }
}
