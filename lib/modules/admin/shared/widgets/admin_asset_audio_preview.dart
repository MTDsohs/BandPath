import 'package:flutter/material.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';

class AdminAssetAudioPreview extends StatelessWidget {
  const AdminAssetAudioPreview({
    super.key,
    required this.assetPath,
    required this.mimeType,
    this.fileName,
    this.sizeBytes,
    this.assetExists = true,
    this.hasLegacyAudio = false,
    this.onPlay,
    this.onPause,
  });

  final String? assetPath;
  final String? mimeType;
  final String? fileName;
  final int? sizeBytes;
  final bool assetExists;
  final bool hasLegacyAudio;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;

  @override
  Widget build(BuildContext context) {
    final path = assetPath?.trim();
    if (path == null || path.isEmpty) {
      if (hasLegacyAudio) {
        return const AppChip(
          text: 'Legacy audio needs migration',
          type: AppChipType.warning,
        );
      }
      return const Text(
        'No audio selected.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.audiotrack, color: AppColors.primary),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName?.isNotEmpty == true ? fileName! : 'Asset audio',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  path,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  '${mimeType ?? 'unknown'} - ${sizeBytes ?? 0} bytes',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                if (!assetExists) ...[
                  const SizedBox(height: AppSizes.xs),
                  const Text(
                    'Audio asset is not available in this build. Please check assets/audio and pubspec.yaml.',
                    style: TextStyle(color: AppColors.warning),
                  ),
                ],
              ],
            ),
          ),
          Wrap(
            spacing: AppSizes.sm,
            children: [
              AppButton(
                text: 'Play',
                icon: Icons.play_arrow,
                isFullWidth: false,
                height: 38,
                onPressed: onPlay,
              ),
              AppButton(
                text: 'Pause',
                icon: Icons.pause,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 38,
                onPressed: onPause,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
