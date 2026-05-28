import 'package:flutter/material.dart';
import 'app_chip.dart';

class ErrorLabelChip extends StatelessWidget {
  const ErrorLabelChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return AppChip(
      text: label,
      type: AppChipType.danger,
      icon: Icons.error_outline,
    );
  }
}
