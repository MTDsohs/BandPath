import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/inputs/app_text_field.dart';
import '../../../core/widgets/navigation/bandpath_shell.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../../../core/widgets/sheets/app_bottom_sheet.dart';
import '../../../core/widgets/sheets/filter_sheet.dart';
import '../../../core/widgets/states/empty_state.dart';
import '../../../core/widgets/states/loading_skeleton.dart';
import '../controllers/learn_controller.dart';
import '../widgets/learn_task_card.dart';

class LearnView extends GetView<LearnController> {
  const LearnView({super.key});

  void _showFilterSheet(BuildContext context) {
    showAppBottomSheet(
      context: context,
      title: 'Filter by difficulty',
      child: Obx(
        () => FilterSheet(
          options: const [
            FilterOption(value: 'All levels', label: 'All levels'),
            FilterOption(value: 'Beginner', label: 'Beginner'),
            FilterOption(value: 'Intermediate', label: 'Intermediate'),
            FilterOption(value: 'Advanced', label: 'Advanced'),
          ],
          selectedValue: controller.selectedDifficulty.value,
          onSelected: (val) => controller.selectedDifficulty.value = val,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BandPathShell(
      currentIndex: 1,
      body: Column(
        children: [
          // 1. Header
          const ScreenHeader(
            title: 'Learn',
            subtitle:
                'Task types and lessons converted from the original content map.',
            showBack: false,
          ),

          // 2. Search & Filter Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Search',
                    icon: Icons.search,
                    type: AppButtonType.outline,
                    height: 40,
                    onPressed: controller.toggleSearch,
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: AppButton(
                    text: 'Filter',
                    icon: Icons.tune,
                    type: AppButtonType.outline,
                    height: 40,
                    onPressed: () => _showFilterSheet(context),
                  ),
                ),
              ],
            ),
          ),

          // 3. Search Bar Animation
          Obx(
            () => AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child:
                  controller.isSearchVisible.value
                      ? Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.lg,
                          AppSizes.md,
                          AppSizes.lg,
                          0,
                        ),
                        child: AppTextField(
                          controller: controller.searchController,
                          hint: 'Search task types...',
                          prefixIcon: Icons.search,
                        ),
                      )
                      : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: AppSizes.lg),

          // 4. Tabs Row (Reading / Listening)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
            child: Obx(
              () => Row(
                children: [
                  Expanded(child: _buildTab(0, 'Reading', Icons.menu_book)),
                  const SizedBox(width: AppSizes.md),
                  Expanded(child: _buildTab(1, 'Listening', Icons.headphones)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.lg),

          // 5. Task List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Padding(
                  padding: EdgeInsets.all(AppSizes.lg),
                  child: LoadingSkeleton(rows: 4),
                );
              }

              final tasks = controller.filteredTasks;
              if (tasks.isEmpty) {
                return EmptyState(
                  title: 'No published task types',
                  message:
                      'Firestore has no published ${controller.selectedTab.value == 0 ? 'Reading' : 'Listening'} task types yet.',
                  actionText: 'Reload',
                  onAction: controller.loadTasks,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  0,
                  AppSizes.lg,
                  AppSizes.xl,
                ),
                itemCount: tasks.length,
                separatorBuilder:
                    (_, __) => const SizedBox(height: AppSizes.md),
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return LearnTaskCard(
                    title: task.title,
                    lessonCount: task.lessonCount,
                    level: task.level,
                    mastery: task.mastery,
                    description: task.description,
                    onTap:
                        () => Get.toNamed(
                          AppRoutes.taskTypeDetail,
                          arguments: {'taskTypeId': task.id},
                        ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title, IconData icon) {
    final isSelected = controller.selectedTab.value == index;
    return InkWell(
      onTap: () => controller.selectedTab.value = index,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.textPrimary
                  : AppColors.surfaceSoft, // Dark blue/black cho tab chọn
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: AppSizes.sm),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
