import 'package:flutter/material.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'admin_asset_audio_preview.dart';

class AdminAssetAudioPicker extends StatelessWidget {
  const AdminAssetAudioPicker({
    super.key,
    required this.assetPathController,
    required this.availableAudioAssets,
    required this.isLoadingAudioAssets,
    required this.audioAssetError,
    required this.mimeTypeController,
    required this.fileNameController,
    required this.sizeController,
    required this.durationController,
    required this.onChanged,
    required this.onAssetSelected,
    required this.onClear,
    this.onPlay,
    this.onPause,
    this.hasLegacyAudio = false,
  });

  final TextEditingController assetPathController;
  final List<String> availableAudioAssets;
  final bool isLoadingAudioAssets;
  final String audioAssetError;
  final TextEditingController mimeTypeController;
  final TextEditingController fileNameController;
  final TextEditingController sizeController;
  final TextEditingController durationController;
  final VoidCallback onChanged;
  final ValueChanged<String> onAssetSelected;
  final VoidCallback onClear;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;
  final bool hasLegacyAudio;

  @override
  Widget build(BuildContext context) {
    final currentPath = assetPathController.text.trim();
    final existsInManifest = availableAudioAssets.contains(currentPath);
    final pathWarning =
        currentPath.isNotEmpty && !existsInManifest
            ? 'Asset not found in the Flutter asset manifest. Check assets/audio and pubspec.yaml.'
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AudioAssetAutocomplete(
          availableAudioAssets: availableAudioAssets,
          isLoadingAudioAssets: isLoadingAudioAssets,
          audioAssetError: audioAssetError,
          initialValue: currentPath,
          onSelected: onAssetSelected,
        ),
        const SizedBox(height: AppSizes.md),
        AppTextField(
          label: 'Manual asset path',
          hint: 'assets/audio/listening_sections/section_001/part1.mp3',
          controller: assetPathController,
          onChanged: (_) => onChanged(),
        ),
        if (pathWarning != null) ...[
          const SizedBox(height: AppSizes.xs),
          Text(
            pathWarning,
            style: const TextStyle(color: AppColors.warning, fontSize: 12),
          ),
        ],
        const SizedBox(height: AppSizes.sm),
        const Text(
          'Audio files must exist in assets/audio/ and be declared in pubspec.yaml. After adding files, rebuild the app.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: AppSizes.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'Audio file name',
                controller: fileNameController,
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: AppSizes.lg),
            Expanded(
              child: AppTextField(
                label: 'Audio MIME type',
                hint: 'audio/mpeg',
                controller: mimeTypeController,
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: AppSizes.lg),
            Expanded(
              child: AppTextField(
                label: 'Size bytes',
                controller: sizeController,
                keyboardType: TextInputType.number,
                onChanged: (_) => onChanged(),
              ),
            ),
            const SizedBox(width: AppSizes.lg),
            Expanded(
              child: AppTextField(
                label: 'Duration ms',
                controller: durationController,
                keyboardType: TextInputType.number,
                onChanged: (_) => onChanged(),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        Wrap(
          spacing: AppSizes.sm,
          children: [
            AppButton(
              text: 'Preview audio',
              icon: Icons.play_arrow,
              isFullWidth: false,
              onPressed:
                  assetPathController.text.trim().isEmpty ? null : onPlay,
            ),
            AppButton(
              text: 'Pause audio',
              icon: Icons.pause,
              type: AppButtonType.outline,
              isFullWidth: false,
              onPressed:
                  assetPathController.text.trim().isEmpty ? null : onPause,
            ),
            AppButton(
              text: 'Clear audio',
              type: AppButtonType.outline,
              isFullWidth: false,
              onPressed:
                  assetPathController.text.trim().isEmpty ? null : onClear,
            ),
          ],
        ),
        const SizedBox(height: AppSizes.md),
        AdminAssetAudioPreview(
          assetPath: assetPathController.text,
          mimeType: mimeTypeController.text,
          fileName: fileNameController.text,
          sizeBytes: int.tryParse(sizeController.text),
          assetExists: currentPath.isEmpty || existsInManifest,
          hasLegacyAudio: hasLegacyAudio,
          onPlay: assetPathController.text.trim().isEmpty ? null : onPlay,
          onPause: assetPathController.text.trim().isEmpty ? null : onPause,
        ),
      ],
    );
  }
}

class _AudioAssetAutocomplete extends StatelessWidget {
  const _AudioAssetAutocomplete({
    required this.availableAudioAssets,
    required this.isLoadingAudioAssets,
    required this.audioAssetError,
    required this.initialValue,
    required this.onSelected,
  });

  final List<String> availableAudioAssets;
  final bool isLoadingAudioAssets;
  final String audioAssetError;
  final String initialValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose bundled audio asset',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.sm),
        if (isLoadingAudioAssets)
          const Text(
            'Loading audio assets...',
            style: TextStyle(color: AppColors.textMuted),
          )
        else if (audioAssetError.isNotEmpty)
          Text(audioAssetError, style: const TextStyle(color: AppColors.danger))
        else if (availableAudioAssets.isEmpty)
          const Text(
            'No audio files found in assets/audio. Add .mp3 files and rebuild the app.',
            style: TextStyle(color: AppColors.textMuted),
          )
        else
          Autocomplete<String>(
            initialValue: TextEditingValue(text: initialValue),
            optionsBuilder: (value) {
              final query = value.text.trim().toLowerCase();
              if (query.isEmpty) return availableAudioAssets;
              return availableAudioAssets.where(
                (path) => path.toLowerCase().contains(query),
              );
            },
            onSelected: onSelected,
            displayStringForOption: _fileNameFromAssetPath,
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxHeight: 280,
                      maxWidth: 640,
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final option = options.elementAt(index);
                        return ListTile(
                          dense: true,
                          title: Text(
                            _fileNameFromAssetPath(option),
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            option,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
            fieldViewBuilder: (
              context,
              textEditingController,
              focusNode,
              onFieldSubmitted,
            ) {
              return TextField(
                controller: textEditingController,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  hintText: 'Search assets/audio/...',
                  prefixIcon: Icon(Icons.search),
                ),
              );
            },
          ),
      ],
    );
  }

  static String _fileNameFromAssetPath(String assetPath) {
    return assetPath.split('/').last;
  }
}
