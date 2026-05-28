import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/cards/app_action_card.dart';
import '../../../core/widgets/cards/app_card.dart';
import '../../../core/widgets/navigation/bandpath_shell.dart';
import '../../../core/widgets/navigation/screen_header.dart';
import '../../../core/widgets/progress/progress_bar.dart';
import '../../../data/models/session_model.dart';
import '../controllers/progress_controller.dart';

class ProgressView extends GetView<ProgressController> {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    return BandPathShell(
      currentIndex: 3,
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          const ScreenHeader(
            title: 'Progress',
            subtitle: 'Weekly overview, history and notebook entry points.',
            showBack: false,
          ),
          const SizedBox(height: AppSizes.md),
          const _OverallMasteryCard(),
          const SizedBox(height: AppSizes.lg),
          const _StudyStreakCard(),
          const SizedBox(height: AppSizes.lg),
          AppActionCard(
            title: 'History',
            subtitle: 'Open past sessions, retry attempts and score changes.',
            icon: Icons.history,
            onTap: () => Get.to(() => const ProgressHistoryView()),
          ),
        ],
      ),
    );
  }
}

class ProgressHistoryView extends GetView<ProgressController> {
  const ProgressHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return BandPathShell(
      currentIndex: 3,
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: const [
          ScreenHeader(
            title: 'History',
            subtitle: 'Past mini drills, practice sessions and full tests.',
          ),
          SizedBox(height: AppSizes.md),
          _HistorySection(),
        ],
      ),
    );
  }
}

class _HistorySection extends GetView<ProgressController> {
  const _HistorySection();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isHistoryLoading.value) {
        return const AppCard(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.md),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      final error = controller.historyError.value;
      if (error.isNotEmpty) {
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _HistoryHeader(),
              const SizedBox(height: AppSizes.md),
              Text(error, style: const TextStyle(color: AppColors.danger)),
              const SizedBox(height: AppSizes.sm),
              TextButton.icon(
                onPressed: controller.loadHistory,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      final items = controller.history;
      if (items.isEmpty) {
        return const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HistoryHeader(),
              SizedBox(height: AppSizes.md),
              Text(
                'Complete a mini drill or practice set to build your history.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HistoryHeader(),
          const SizedBox(height: AppSizes.md),
          ...items.map(
            (session) => Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.sm),
              child: _HistorySessionCard(session: session),
            ),
          ),
        ],
      );
    });
  }
}

class _HistoryHeader extends StatelessWidget {
  const _HistoryHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.history, color: AppColors.primary),
        SizedBox(width: AppSizes.sm),
        Expanded(
          child: Text(
            'History',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }
}

class _HistorySessionCard extends GetView<ProgressController> {
  const _HistorySessionCard({required this.session});

  final SessionModel session;

  @override
  Widget build(BuildContext context) {
    final accuracy = session.normalizedAccuracy;
    final scoreLabel = accuracy == null ? '--' : '${(accuracy * 100).round()}%';
    final questionLabel = _questionCountLabel(session);
    final statusLabel = _statusLabel(session.status);

    return AppCard(
      onTap:
          session.isCompleted
              ? () => controller.openReview(session)
              : () => _showSessionSummary(context, session),
      padding: const EdgeInsets.all(AppSizes.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _typeColor(session).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Icon(_typeIcon(session), color: _typeColor(session)),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        session.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    _HistoryBadge(
                      label: statusLabel,
                      color:
                          session.isCompleted
                              ? AppColors.success
                              : AppColors.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: AppSizes.sm,
                  runSpacing: 4,
                  children: [
                    _HistoryMeta(label: _typeLabel(session)),
                    if (session.skill.trim().isNotEmpty)
                      _HistoryMeta(label: session.skill),
                    if (questionLabel.isNotEmpty)
                      _HistoryMeta(label: questionLabel),
                    if (session.sortDate != null)
                      _HistoryMeta(label: _formatDate(session.sortDate!)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                scoreLabel,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                session.isCompleted ? 'Review >' : 'Summary',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSessionSummary(BuildContext context, SessionModel session) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.displayTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  '${_typeLabel(session)} - ${_statusLabel(session.status)}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.md),
                const Text(
                  'Review is available after the session is submitted.',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
    );
  }
}

class _HistoryBadge extends StatelessWidget {
  const _HistoryBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _HistoryMeta extends StatelessWidget {
  const _HistoryMeta({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

String _typeLabel(SessionModel session) {
  final setType = session.normalizedSetType;
  if (setType == 'mini_drill') return 'Mini Drill';
  if (setType == 'full_test') return 'Full Test';
  if (setType == 'part_practice') return 'Part Practice';

  final scope = session.scope.trim().toLowerCase();
  if (scope == 'learn') return 'Mini Drill';
  if (scope == 'full test') return 'Full Test';
  if (scope == 'part practice') return 'Part Practice';
  return 'Practice';
}

IconData _typeIcon(SessionModel session) {
  return switch (_typeLabel(session)) {
    'Mini Drill' => Icons.school_outlined,
    'Full Test' => Icons.assignment_outlined,
    _ => Icons.fitness_center_outlined,
  };
}

Color _typeColor(SessionModel session) {
  return switch (_typeLabel(session)) {
    'Mini Drill' => AppColors.secondary,
    'Full Test' => AppColors.primary,
    _ => AppColors.warning,
  };
}

String _statusLabel(String status) {
  return switch (status.trim().toLowerCase()) {
    'completed' => 'Completed',
    'saved' => 'Saved',
    'started' => 'In progress',
    _ => status.trim().isEmpty ? 'In progress' : status,
  };
}

String _questionCountLabel(SessionModel session) {
  final correct = session.correctCount;
  final total = session.totalQuestions;
  if (correct == null || total == null || total <= 0) return '';
  return '$correct/$total correct';
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$day/$month/${date.year} $hour:$minute';
}

class _OverallMasteryCard extends GetView<ProgressController> {
  const _OverallMasteryCard();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final progress = controller.progress.value;
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OVERALL MASTERY',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _SkillMasteryRing(
                  label: 'Reading',
                  value: progress?.readingMastery ?? 0,
                  growth: progress?.readingGrowth ?? 0,
                ),
                _SkillMasteryRing(
                  label: 'Listening',
                  value: progress?.listeningMastery ?? 0,
                  growth: progress?.listeningGrowth ?? 0,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _SkillMasteryRing extends StatelessWidget {
  const _SkillMasteryRing({
    required this.label,
    required this.value,
    required this.growth,
  });

  final String label;
  final double value;
  final double growth;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 6,
                  backgroundColor: AppColors.surfaceSoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.secondary,
                  ),
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.xs),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.trending_up, size: 14, color: AppColors.secondary),
            const SizedBox(width: 3),
            Text(
              '+${(growth * 100).round()}%',
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StudyStreakCard extends GetView<ProgressController> {
  const _StudyStreakCard();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final progress = controller.progress.value;
      final streak = progress?.studyStreak ?? 0;
      final studiedHours = (progress?.minutesThisWeek ?? 0) / 60;
      final targetHours = progress?.weeklyTargetHours ?? 0;
      final weeklyProgress = progress?.weeklyStudyProgress ?? 0;

      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Study streak',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSizes.md),
            Row(
              children: [
                Text(
                  '$streak days',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                if (streak >= 4) ...[
                  const SizedBox(width: AppSizes.xs),
                  const Icon(
                    Icons.local_fire_department,
                    color: AppColors.warning,
                    size: 28,
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              '${_formatHours(studiedHours)} studied this week',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.md),
            ProgressBar(
              value: weeklyProgress,
              color: _weeklyProgressColor(weeklyProgress),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              '${_formatHours(studiedHours)} / ${targetHours}h weekly target',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    });
  }

  String _formatHours(double value) {
    if (value == value.roundToDouble()) return '${value.round()}h';
    return '${value.toStringAsFixed(1)}h';
  }

  Color _weeklyProgressColor(double value) {
    if (value < 0.4) return AppColors.warning;
    if (value < 0.7) return AppColors.primary;
    return AppColors.success;
  }
}
