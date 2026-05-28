import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/inputs/app_dropdown.dart';
import '../../../core/widgets/inputs/app_text_field.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../controllers/settings_controller.dart';

class ReportIssueView extends StatefulWidget {
  const ReportIssueView({super.key});

  @override
  State<ReportIssueView> createState() => _ReportIssueViewState();
}

class _ReportIssueViewState extends State<ReportIssueView> {
  final _detailsController = TextEditingController();
  final _controller = Get.find<SettingsController>();
  String _issueType = 'UI issue';

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            const ScreenHeader(
              title: 'Report issue',
              subtitle: 'Send a short note about what is not working.',
            ),
            const SizedBox(height: AppSizes.md),
            AppCard(
              child: Column(
                children: [
                  AppDropdown<String>(
                    label: 'Issue type',
                    value: _issueType,
                    items: const [
                      'UI issue',
                      'Practice flow',
                      'Account problem',
                      'Other',
                    ],
                    itemLabel: (item) => item,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _issueType = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSizes.lg),
                  AppTextField(
                    controller: _detailsController,
                    label: 'Details',
                    hint: 'Describe what happened and where you saw it.',
                    maxLines: 5,
                  ),
                  const SizedBox(height: AppSizes.xl),
                  Obx(
                    () => AppButton(
                      text:
                          _controller.isSubmittingIssue.value
                              ? 'Submitting...'
                              : 'Submit report',
                      isLoading: _controller.isSubmittingIssue.value,
                      onPressed:
                          _controller.isSubmittingIssue.value
                              ? null
                              : () => _controller.submitIssueReport(
                                issueType: _issueType,
                                details: _detailsController.text,
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
