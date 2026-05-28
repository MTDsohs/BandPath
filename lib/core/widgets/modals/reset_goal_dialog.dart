import 'package:flutter/material.dart';
import 'confirmation_dialog.dart';

class ResetGoalDialog extends StatelessWidget {
  const ResetGoalDialog({super.key, this.onConfirm});

  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return ConfirmationDialog(
      title: 'Reset learning goal?',
      message:
          'This will update your target band, weekly goal, and recommendations.',
      confirmText: 'Reset goal',
      isDanger: true,
      onConfirm: onConfirm,
    );
  }
}
