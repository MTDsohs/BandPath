import 'package:flutter/material.dart';
import 'confirmation_dialog.dart';

class SubmitExamDialog extends StatelessWidget {
  const SubmitExamDialog({
    super.key,
    required this.answeredCount,
    required this.totalQuestions,
    this.onConfirm,
  });

  final int answeredCount;
  final int totalQuestions;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final unanswered = totalQuestions - answeredCount;
    return ConfirmationDialog(
      title: 'Submit practice?',
      message:
          unanswered > 0
              ? 'You still have $unanswered unanswered question(s). Submit anyway?'
              : 'All questions are answered. Submit your result now?',
      confirmText: 'Submit',
      onConfirm: onConfirm,
    );
  }
}
