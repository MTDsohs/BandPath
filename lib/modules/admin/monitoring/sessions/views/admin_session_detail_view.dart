import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/cards/app_metric_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/answer_detail_model.dart';
import 'package:bandpath/data/models/session_model.dart';
import 'package:bandpath/modules/admin/monitoring/sessions/controllers/admin_session_detail_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_asset_audio_preview.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminSessionDetailView extends GetView<AdminSessionDetailController> {
  const AdminSessionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.session.value == null) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading session detail...'),
        );
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.session.value == null) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load session',
            message: controller.errorMessage.value,
            onRetry: controller.loadSessionDetail,
          ),
        );
      }

      final session = controller.session.value;
      if (session == null) {
        return const SizedBox(
          height: 320,
          child: EmptyState(
            title: 'Session not found',
            message: 'The requested session does not exist.',
            icon: Icons.assignment_late_outlined,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Session Detail',
            subtitle:
                'Session ${session.id} from Firestore sessions/{sessionId}.',
            actions: [
              AppButton(
                text: 'Refresh',
                icon: Icons.refresh,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 42,
                onPressed: controller.loadSessionDetail,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xl),
          _SummaryGrid(session: session, controller: controller),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            AppCard(
              child: Text(
                controller.errorMessage.value,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          ],
          const SizedBox(height: AppSizes.lg),
          _AnswerFilters(controller: controller),
          const SizedBox(height: AppSizes.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.answers.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No answers recorded',
                        message:
                            'This session has no answers subcollection documents yet.',
                        icon: Icons.quiz_outlined,
                      ),
                    )
                    : _AnswersTable(
                      answers: controller.filteredAnswers,
                      updatingAnswerId: controller.updatingAnswerId.value,
                      onFlagChanged: controller.updateAnswerFlag,
                    ),
          ),
        ],
      );
    });
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.session, required this.controller});

  final SessionModel session;
  final AdminSessionDetailController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth >= 1000
                ? (constraints.maxWidth - AppSizes.lg * 3) / 4
                : 260.0;
        return Wrap(
          spacing: AppSizes.lg,
          runSpacing: AppSizes.lg,
          children: [
            SizedBox(
              width: width,
              child: AppMetricCard(
                label: 'Score',
                value: _numberLabel(session.score),
                helperText:
                    '${_fallback(session.skill)} / ${_fallback(session.mode)}',
                icon: Icons.grade_outlined,
              ),
            ),
            SizedBox(
              width: width,
              child: AppMetricCard(
                label: 'Accuracy',
                value: _percentLabel(session.accuracy),
                helperText:
                    '${controller.correctCount} correct of ${controller.answers.length}',
                icon: Icons.track_changes_outlined,
                accentColor: AppColors.success,
              ),
            ),
            SizedBox(
              width: width,
              child: AppMetricCard(
                label: 'Time spent',
                value: _durationLabel(session.timeSpentSeconds),
                helperText: 'Status: ${_fallback(session.status)}',
                icon: Icons.timer_outlined,
                accentColor: AppColors.info,
              ),
            ),
            SizedBox(
              width: width,
              child: AppMetricCard(
                label: 'Flagged answers',
                value: controller.flaggedCount.toString(),
                helperText: '${controller.incorrectCount} incorrect answers',
                icon: Icons.flag_outlined,
                accentColor: AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnswerFilters extends StatelessWidget {
  const _AnswerFilters({required this.controller});

  final AdminSessionDetailController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.md,
        runSpacing: AppSizes.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text(
            'Answer filters',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          FilterChip(
            label: const Text('Incorrect only'),
            selected: controller.showIncorrectOnly.value,
            onSelected: controller.toggleIncorrectOnly,
          ),
          FilterChip(
            label: const Text('Flagged only'),
            selected: controller.showFlaggedOnly.value,
            onSelected: controller.toggleFlaggedOnly,
          ),
        ],
      ),
    );
  }
}

class _AnswersTable extends StatelessWidget {
  const _AnswersTable({
    required this.answers,
    required this.updatingAnswerId,
    required this.onFlagChanged,
  });

  final List<AnswerDetailModel> answers;
  final String updatingAnswerId;
  final void Function(AnswerDetailModel answer, bool flagged) onFlagChanged;

  @override
  Widget build(BuildContext context) {
    if (answers.isEmpty) {
      return const SizedBox(
        height: 260,
        child: EmptyState(
          title: 'No answers match filters',
          message: 'Clear incorrect or flagged filters to see more answers.',
          icon: Icons.filter_alt_off_outlined,
        ),
      );
    }

    return AdminSimpleTable(
      actionsTitle: 'Flag',
      actionsWidth: 96,
      columns: const [
        AdminSimpleTableColumn(title: 'Question', flex: 3),
        AdminSimpleTableColumn(title: 'User answer', flex: 2),
        AdminSimpleTableColumn(title: 'Correct answer', flex: 2),
        AdminSimpleTableColumn(title: 'Result', flex: 2),
        AdminSimpleTableColumn(title: 'Feedback', flex: 3),
        AdminSimpleTableColumn(title: 'Lesson', flex: 2),
        AdminSimpleTableColumn(title: 'Media', flex: 2),
      ],
      rows:
          answers.map((answer) {
            return AdminSimpleTableRow(
              cells: [
                _LongText(text: _questionLabel(answer)),
                _LongText(text: _fallback(answer.userAnswer)),
                _LongText(text: _fallback(answer.correctAnswer)),
                _ResultChip(answer: answer),
                _FeedbackCell(answer: answer),
                AdminTableText(_fallback(answer.relatedLessonId)),
                _MediaCell(answer: answer),
              ],
              actions: Switch(
                value: answer.flagged,
                onChanged:
                    updatingAnswerId == answer.id
                        ? null
                        : (value) => onFlagChanged(answer, value),
              ),
            );
          }).toList(),
    );
  }
}

class _LongText extends StatelessWidget {
  const _LongText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AdminTableText(text, maxLines: 3);
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.answer});

  final AnswerDetailModel answer;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.xs,
      runSpacing: AppSizes.xs,
      children: [
        AppChip(
          text: answer.isCorrect ? 'Correct' : 'Incorrect',
          type: answer.isCorrect ? AppChipType.success : AppChipType.danger,
          icon:
              answer.isCorrect
                  ? Icons.check_circle_outline
                  : Icons.cancel_outlined,
        ),
        if (answer.flagged)
          const AppChip(
            text: 'Flagged',
            type: AppChipType.warning,
            icon: Icons.flag_outlined,
          ),
      ],
    );
  }
}

class _FeedbackCell extends StatelessWidget {
  const _FeedbackCell({required this.answer});

  final AnswerDetailModel answer;

  @override
  Widget build(BuildContext context) {
    final items = [
      if (answer.explanation.isNotEmpty) 'Explanation: ${answer.explanation}',
      if (answer.whyWrong.isNotEmpty) 'Why wrong: ${answer.whyWrong}',
      if (answer.clueMapping.isNotEmpty) 'Clue: ${answer.clueMapping}',
      if (answer.recommendation.isNotEmpty)
        'Recommendation: ${answer.recommendation}',
    ];
    return _LongText(text: items.isEmpty ? 'N/A' : items.join('\n'));
  }
}

class _MediaCell extends StatelessWidget {
  const _MediaCell({required this.answer});

  final AnswerDetailModel answer;

  @override
  Widget build(BuildContext context) {
    if (!answer.hasMedia) return const Text('N/A');
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (answer.imageBase64?.isNotEmpty == true)
            _ImagePreview(data: answer.imageBase64!),
          if (answer.audioAssetPath?.isNotEmpty == true ||
              answer.hasLegacyAudioLocalPath ||
              answer.hasLegacyAudioBase64) ...[
            const SizedBox(height: AppSizes.sm),
            AdminAssetAudioPreview(
              assetPath: answer.audioAssetPath,
              mimeType: answer.audioMimeType ?? 'audio/mpeg',
              fileName: answer.audioFileName,
              sizeBytes: answer.audioSizeBytes,
              hasLegacyAudio:
                  answer.hasLegacyAudioLocalPath || answer.hasLegacyAudioBase64,
            ),
          ],
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final bytes = _decodeBase64(data);
    if (bytes == null) {
      return const AppChip(text: 'Image base64', type: AppChipType.info);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Image.memory(bytes, width: 180, height: 92, fit: BoxFit.cover),
    );
  }
}

Uint8List? _decodeBase64(String value) {
  try {
    final commaIndex = value.indexOf(',');
    final normalized =
        value.startsWith('data:') && commaIndex != -1
            ? value.substring(commaIndex + 1)
            : value;
    return base64Decode(normalized);
  } catch (_) {
    return null;
  }
}

String _questionLabel(AnswerDetailModel answer) {
  if (answer.questionText.isNotEmpty) return answer.questionText;
  if (answer.questionId.isNotEmpty) return 'Question ${answer.questionId}';
  return 'N/A';
}

String _fallback(String value) => value.trim().isEmpty ? 'N/A' : value;
String _numberLabel(num? value) =>
    value == null ? 'N/A' : value.toStringAsFixed(value % 1 == 0 ? 0 : 1);
String _percentLabel(num? value) {
  if (value == null) return 'N/A';
  final normalized = value <= 1 ? value * 100 : value;
  return '${normalized.toStringAsFixed(1)}%';
}

String _durationLabel(int? seconds) {
  if (seconds == null) return 'N/A';
  final minutes = seconds ~/ 60;
  final remainder = seconds % 60;
  return '${minutes}m ${remainder}s';
}
