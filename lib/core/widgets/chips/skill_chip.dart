import 'package:flutter/material.dart';
import 'app_chip.dart';

class SkillChip extends StatelessWidget {
  const SkillChip({super.key, required this.skill});

  final String skill;

  @override
  Widget build(BuildContext context) {
    final normalized = skill.toLowerCase();
    final isReading = normalized.contains('reading');
    final isListening = normalized.contains('listening');

    return AppChip(
      text: skill,
      type: isReading || isListening ? AppChipType.info : AppChipType.neutral,
      icon:
          isReading
              ? Icons.menu_book
              : isListening
              ? Icons.headphones
              : Icons.school,
    );
  }
}
