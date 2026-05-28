import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../buttons/app_button.dart';

class AudioAssetControls extends StatelessWidget {
  const AudioAssetControls({
    super.key,
    required this.audioAssetPath,
    required this.isPlaying,
    required this.isLoading,
    required this.isCurrent,
    required this.position,
    required this.duration,
    required this.onToggle,
    required this.onSeekBackward,
    required this.onSeekForward,
    required this.formatTime,
    this.fileName,
    this.mimeType,
    this.sizeBytes,
    this.errorMessage = '',
  });

  final String? audioAssetPath;
  final String? fileName;
  final String? mimeType;
  final int? sizeBytes;
  final bool isPlaying;
  final bool isLoading;
  final bool isCurrent;
  final Duration position;
  final Duration duration;
  final VoidCallback onToggle;
  final VoidCallback onSeekBackward;
  final VoidCallback onSeekForward;
  final String Function(Duration duration) formatTime;
  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    final hasPath = audioAssetPath?.trim().isNotEmpty == true;
    final canSeek = hasPath && isCurrent && duration > Duration.zero;
    final progress =
        canSeek
            ? (position.inMilliseconds / duration.inMilliseconds).clamp(
              0.0,
              1.0,
            )
            : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.audiotrack, color: AppColors.primary),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName?.isNotEmpty == true
                          ? fileName!
                          : 'Listening audio',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      '${mimeType ?? 'audio'} - ${sizeBytes ?? 0} bytes',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            '${formatTime(isCurrent ? position : Duration.zero)} / ${formatTime(isCurrent ? duration : Duration.zero)}',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSizes.md),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(
                text: '-5s',
                icon: Icons.replay_5,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 38,
                onPressed: canSeek ? onSeekBackward : null,
              ),
              AppButton(
                text: isCurrent && isPlaying ? 'Pause' : 'Play',
                icon: isCurrent && isPlaying ? Icons.pause : Icons.play_arrow,
                isFullWidth: false,
                height: 38,
                isLoading: isCurrent && isLoading,
                onPressed: hasPath ? onToggle : null,
              ),
              AppButton(
                text: '+5s',
                icon: Icons.forward_5,
                type: AppButtonType.outline,
                isFullWidth: false,
                height: 38,
                onPressed: canSeek ? onSeekForward : null,
              ),
            ],
          ),
          if (errorMessage.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(
              errorMessage,
              style: const TextStyle(color: AppColors.warning),
            ),
          ],
        ],
      ),
    );
  }
}
