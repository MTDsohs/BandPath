import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class AudioSettingsSheet extends StatelessWidget {
  const AudioSettingsSheet({
    super.key,
    required this.currentSpeed,
    required this.onSpeedSelected,
  });

  final double currentSpeed;
  final ValueChanged<double> onSpeedSelected;

  static const List<double> speeds = [0.5, 0.75, 1.0, 1.25, 1.5];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children:
          speeds.map((speed) {
            final isSelected = speed == currentSpeed;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${speed}x',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: speed == 1.0 ? const Text('Normal speed') : null,
              trailing:
                  isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
              onTap: () {
                onSpeedSelected(speed);
                Navigator.of(context).pop();
              },
            );
          }).toList(),
    );
  }
}
