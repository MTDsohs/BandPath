import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import 'progress_bar.dart';

class MasteryBar extends StatelessWidget {
  const MasteryBar({super.key, required this.value, this.label = 'Mastery'});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final normalized = _normalizedValue(value);
    final percent = (normalized * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '$percent%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        ProgressBar(value: normalized),
      ],
    );
  }

  double _normalizedValue(double rawValue) {
    if (rawValue.isNaN || rawValue.isInfinite) return 0;
    final normalized = rawValue > 1 ? rawValue / 100 : rawValue;
    return normalized.clamp(0.0, 1.0).toDouble();
  }
}
