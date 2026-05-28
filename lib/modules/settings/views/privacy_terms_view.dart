import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/navigation/screen_header.dart';

class PrivacyTermsView extends StatelessWidget {
  const PrivacyTermsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: const [
            ScreenHeader(
              title: 'Privacy & Terms',
              subtitle: 'How BandPath handles your learning data.',
            ),
            SizedBox(height: AppSizes.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PolicySection(
                    title: 'Learning data',
                    body:
                        'BandPath uses your goals, practice history, and review results to personalize recommendations from published Firebase content.',
                  ),
                  SizedBox(height: AppSizes.lg),
                  _PolicySection(
                    title: 'Account data',
                    body:
                        'Authentication and profile data are handled through Firebase services configured for this project.',
                  ),
                  SizedBox(height: AppSizes.lg),
                  _PolicySection(
                    title: 'Terms of use',
                    body:
                        'Practice content is intended for IELTS preparation and should be used as learning support, not as a score guarantee.',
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

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        Text(
          body,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
      ],
    );
  }
}
