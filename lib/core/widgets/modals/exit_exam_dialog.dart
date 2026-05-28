import 'package:flutter/material.dart';
import 'confirmation_dialog.dart';

class ExitExamDialog extends StatelessWidget {
  const ExitExamDialog({super.key, this.onConfirm});

  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return ConfirmationDialog(
      title: 'Exit practice?',
      message:
          'Your current progress may be saved as a draft, but the session will stop.',
      confirmText: 'Exit',
      isDanger: true,
      onConfirm: onConfirm,
    );
  }
}
