import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/navigation/screen_header.dart';

class HelpFaqView extends StatelessWidget {
  const HelpFaqView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: const [
            ScreenHeader(
              title: 'Help & FAQ',
              subtitle: 'Quick answers about learning, practice, and review.',
            ),
            SizedBox(height: AppSizes.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _FaqTile(
                    question: 'How should I use Learn and Practice?',
                    answer:
                        'Use Learn for task-type strategy, traps, examples, and focused passage drills. Use Practice for Part practice or full-test simulation.',
                  ),
                  Divider(height: 1, color: AppColors.border),
                  _FaqTile(
                    question: 'What is Guided mode?',
                    answer:
                        'Guided mode gives hints, clues, transcript access, and relaxed timing so you can focus on understanding the task.',
                  ),
                  Divider(height: 1, color: AppColors.border),
                  _FaqTile(
                    question: 'When should I use Exam mode?',
                    answer:
                        'Use Exam mode after you understand the task type and want stricter timing with no hints or transcript support.',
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

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSizes.lg,
        0,
        AppSizes.lg,
        AppSizes.lg,
      ),
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      children: [
        Text(
          answer,
          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
      ],
    );
  }
}
