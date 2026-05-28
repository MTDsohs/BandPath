import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:bandpath/app/routes/app_routes.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/constants/content_status.dart';
import 'package:bandpath/core/widgets/buttons/app_button.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';
import 'package:bandpath/core/widgets/chips/app_chip.dart';
import 'package:bandpath/core/widgets/feedback/info_callout.dart';
import 'package:bandpath/core/widgets/feedback/warning_callout.dart';
import 'package:bandpath/core/widgets/inputs/app_dropdown.dart';
import 'package:bandpath/core/widgets/inputs/app_text_field.dart';
import 'package:bandpath/core/widgets/modals/confirmation_dialog.dart';
import 'package:bandpath/core/widgets/states/app_loading.dart';
import 'package:bandpath/core/widgets/states/empty_state.dart';
import 'package:bandpath/core/widgets/states/error_state.dart';
import 'package:bandpath/data/models/listening_section_model.dart';
import 'package:bandpath/modules/admin/practice/listening_sections/controllers/admin_listening_sections_controller.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_asset_audio_picker.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_asset_audio_preview.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_content_tabs.dart';
import 'package:bandpath/modules/admin/shell/widgets/admin_page_header.dart';
import 'package:bandpath/modules/admin/shared/widgets/admin_simple_table.dart';

class AdminListeningSectionsView
    extends GetView<AdminListeningSectionsController> {
  const AdminListeningSectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.sections.isEmpty) {
        return const SizedBox(
          height: 420,
          child: AppLoading(message: 'Loading listening sections...'),
        );
      }
      if (controller.errorMessage.value.isNotEmpty &&
          controller.sections.isEmpty) {
        return SizedBox(
          height: 420,
          child: ErrorState(
            title: 'Could not load listening sections',
            message: controller.errorMessage.value,
            onRetry: controller.loadListeningSections,
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminPageHeader(
            title: 'Listening Sections',
            subtitle:
                'Create Firestore-backed listening sections that reference bundled audio assets.',
            actions: [
              AppButton(
                text: 'New section',
                icon: Icons.add,
                isFullWidth: false,
                height: 42,
                onPressed: () => _showSectionDialog(context),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          const AdminContentTabs(activeRoute: AppRoutes.adminListeningSections),
          const SizedBox(height: AppSizes.xl),
          _FilterBar(controller: controller),
          if (controller.errorMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            WarningCallout(
              title: 'Listening section action failed',
              message: controller.errorMessage.value,
            ),
          ],
          if (controller.actionMessage.value.isNotEmpty) ...[
            const SizedBox(height: AppSizes.lg),
            InfoCallout(
              title: 'Saved',
              message: controller.actionMessage.value,
              icon: Icons.check_circle_outline,
            ),
          ],
          const SizedBox(height: AppSizes.lg),
          AppCard(
            padding: EdgeInsets.zero,
            child:
                controller.filteredSections.isEmpty
                    ? const SizedBox(
                      height: 320,
                      child: EmptyState(
                        title: 'No listening sections found',
                        message: 'Create a section or adjust filters.',
                        icon: Icons.headphones_outlined,
                      ),
                    )
                    : _SectionsTable(
                      items: controller.filteredSections,
                      practiceSetTitle: controller.practiceSetTitle,
                      onPreview: (item) => _showPreviewDialog(context, item),
                      onEdit: (item) => _showSectionDialog(context, item: item),
                      onPublish: (item) => _confirmPublish(context, item),
                      onArchive: (item) => _confirmArchive(context, item),
                      onDeleteDraft:
                          (item) => _confirmDeleteDraft(context, item),
                    ),
          ),
        ],
      );
    });
  }

  Future<void> _showSectionDialog(
    BuildContext context, {
    ListeningSectionModel? item,
  }) async {
    final titleController = TextEditingController(text: item?.title ?? '');
    final transcriptController = TextEditingController(
      text: item?.transcript ?? '',
    );
    final durationController = TextEditingController(
      text: (item?.durationSeconds ?? 0).toString(),
    );
    final orderController = TextEditingController(
      text: (item?.orderIndex ?? 0).toString(),
    );
    final audioAssetPathController = TextEditingController(
      text: item?.audioAssetPath ?? '',
    );
    final audioMimeTypeController = TextEditingController(
      text: item?.audioMimeType ?? '',
    );
    final audioFileNameController = TextEditingController(
      text: item?.audioFileName ?? '',
    );
    final audioSizeController = TextEditingController(
      text: item?.audioSizeBytes?.toString() ?? '',
    );
    final audioDurationController = TextEditingController(
      text: (item?.audioDurationMs ?? 0).toString(),
    );
    var practiceSetId = item?.practiceSetId ?? '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        final setIds = controller.listeningPracticeSets.map((item) => item.id);
        final practiceSetIds = [
          '',
          ...setIds,
          if (practiceSetId.isNotEmpty && !setIds.contains(practiceSetId))
            practiceSetId,
        ];
        return StatefulBuilder(
          builder:
              (context, setState) => AlertDialog(
                title: Text(
                  item == null
                      ? 'Create listening section'
                      : 'Edit listening section',
                ),
                content: SizedBox(
                  width: 980,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Listening set',
                                value: practiceSetId,
                                items: practiceSetIds,
                                itemLabel: controller.practiceSetTitle,
                                onChanged:
                                    (value) => setState(
                                      () => practiceSetId = value ?? '',
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            Expanded(
                              child: AppTextField(
                                label: 'Title',
                                controller: titleController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          children: [
                            SizedBox(
                              width: 220,
                              child: AppTextField(
                                label: 'Duration seconds',
                                controller: durationController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: AppSizes.lg),
                            SizedBox(
                              width: 160,
                              child: AppTextField(
                                label: 'Order',
                                controller: orderController,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppCard(
                          child: Obx(
                            () => AdminAssetAudioPicker(
                              assetPathController: audioAssetPathController,
                              availableAudioAssets: controller.audioAssetPaths,
                              isLoadingAudioAssets:
                                  controller.isLoadingAudioAssets.value,
                              audioAssetError: controller.audioAssetError.value,
                              mimeTypeController: audioMimeTypeController,
                              fileNameController: audioFileNameController,
                              sizeController: audioSizeController,
                              durationController: audioDurationController,
                              hasLegacyAudio:
                                  item?.hasLegacyAudioBase64 ?? false,
                              onChanged: () => setState(() {}),
                              onAssetSelected: (assetPath) {
                                setState(() {
                                  controller.selectAudioAsset(assetPath);
                                  audioAssetPathController.text = assetPath;
                                  audioFileNameController.text = controller
                                      .audioFileNameOf(assetPath);
                                  audioMimeTypeController.text = controller
                                      .audioMimeTypeOf(assetPath);
                                });
                              },
                              onClear: () {
                                setState(() {
                                  audioAssetPathController.clear();
                                  audioMimeTypeController.clear();
                                  audioFileNameController.clear();
                                  audioSizeController.clear();
                                  audioDurationController.text = '0';
                                });
                              },
                              onPlay:
                                  () => controller.playAudio(
                                    audioAssetPathController.text,
                                  ),
                              onPause: controller.pauseAudio,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppTextField(
                          label: 'Transcript',
                          controller: transcriptController,
                          maxLines: 10,
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  AppButton(
                    text: 'Save',
                    isFullWidth: false,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
        );
      },
    );

    if (saved != true) return;
    final audioAssetPath = _emptyToNull(audioAssetPathController.text);
    final audioFileName =
        _emptyToNull(audioFileNameController.text) ??
        (audioAssetPath == null
            ? null
            : controller.audioFileNameOf(audioAssetPath));
    final audioMimeType =
        _emptyToNull(audioMimeTypeController.text) ??
        (audioAssetPath == null
            ? null
            : controller.audioMimeTypeOf(audioAssetPath));
    final model = ListeningSectionModel(
      id: item?.id ?? '',
      practiceSetId: practiceSetId,
      title: titleController.text,
      transcript: transcriptController.text,
      durationSeconds: int.tryParse(durationController.text) ?? 0,
      audioAssetPath: audioAssetPath,
      audioMimeType: audioMimeType,
      audioFileName: audioFileName,
      audioSizeBytes: int.tryParse(audioSizeController.text) ?? 0,
      audioDurationMs: int.tryParse(audioDurationController.text) ?? 0,
      audioSource: audioAssetPath == null ? '' : 'asset',
      imageBase64: item?.imageBase64,
      imageMimeType: item?.imageMimeType,
      imageFileName: item?.imageFileName,
      imageSizeBytes: item?.imageSizeBytes,
      status: item?.status ?? ContentStatus.draft,
      validationStatus: item?.validationStatus,
      orderIndex: int.tryParse(orderController.text) ?? 0,
      createdAt: item?.createdAt,
    );
    if (item == null) {
      await controller.createListeningSection(model);
    } else {
      await controller.updateListeningSection(model.copyWith(id: item.id));
    }
  }

  Future<void> _showPreviewDialog(
    BuildContext context,
    ListeningSectionModel item,
  ) {
    return showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(item.title),
            content: SizedBox(
              width: 840,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AdminAssetAudioPreview(
                      assetPath: item.audioAssetPath,
                      mimeType: item.audioMimeType,
                      fileName: item.audioFileName,
                      sizeBytes: item.audioSizeBytes,
                      hasLegacyAudio: item.hasLegacyAudioBase64,
                      onPlay: () => controller.playAudio(item.audioAssetPath),
                      onPause: controller.pauseAudio,
                    ),
                    const SizedBox(height: AppSizes.lg),
                    const Text(
                      'Transcript',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    SelectableText(item.transcript),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Future<void> _confirmPublish(
    BuildContext context,
    ListeningSectionModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Publish listening section?',
      message:
          'Publishing requires an audio asset path, MIME type, and transcript.',
      confirmText: 'Publish',
    )) {
      await controller.publishListeningSection(item.id);
    }
  }

  Future<void> _confirmArchive(
    BuildContext context,
    ListeningSectionModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Archive listening section?',
      message: 'This hides the section from learner-facing use.',
      confirmText: 'Archive',
      isDanger: true,
    )) {
      await controller.archiveListeningSection(item.id);
    }
  }

  Future<void> _confirmDeleteDraft(
    BuildContext context,
    ListeningSectionModel item,
  ) async {
    if (await showConfirmationDialog(
      context: context,
      title: 'Delete draft listening section?',
      message: 'Only draft listening sections can be deleted.',
      confirmText: 'Delete',
      isDanger: true,
    )) {
      await controller.deleteDraftListeningSection(item.id);
    }
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.controller});

  final AdminListeningSectionsController controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Wrap(
        spacing: AppSizes.md,
        runSpacing: AppSizes.md,
        children: [
          SizedBox(
            width: 340,
            child: AppTextField(
              controller: controller.searchController,
              hint: 'Search title, practice set, id, or transcript',
              prefixIcon: Icons.search,
              onChanged: controller.updateSearch,
            ),
          ),
          SizedBox(
            width: 180,
            child: AppDropdown<String>(
              value: controller.selectedStatus.value,
              items: controller.statusOptions,
              itemLabel: (value) => value.isEmpty ? 'All statuses' : value,
              onChanged: controller.updateStatusFilter,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionsTable extends StatelessWidget {
  const _SectionsTable({
    required this.items,
    required this.practiceSetTitle,
    required this.onPreview,
    required this.onEdit,
    required this.onPublish,
    required this.onArchive,
    required this.onDeleteDraft,
  });

  final List<ListeningSectionModel> items;
  final String Function(String id) practiceSetTitle;
  final ValueChanged<ListeningSectionModel> onPreview;
  final ValueChanged<ListeningSectionModel> onEdit;
  final ValueChanged<ListeningSectionModel> onPublish;
  final ValueChanged<ListeningSectionModel> onArchive;
  final ValueChanged<ListeningSectionModel> onDeleteDraft;

  @override
  Widget build(BuildContext context) {
    return AdminSimpleTable(
      actionsWidth: 240,
      columns: const [
        AdminSimpleTableColumn(title: 'Title', flex: 3),
        AdminSimpleTableColumn(title: 'Practice set', flex: 2),
        AdminSimpleTableColumn(title: 'Duration'),
        AdminSimpleTableColumn(title: 'Audio'),
        AdminSimpleTableColumn(title: 'Transcript'),
        AdminSimpleTableColumn(title: 'Status'),
      ],
      rows:
          items.map((item) {
            final hasAudio =
                item.audioAssetPath?.trim().isNotEmpty == true &&
                item.audioMimeType?.trim().isNotEmpty == true;
            final hasTranscript = item.transcript.trim().isNotEmpty;
            return AdminSimpleTableRow(
              cells: [
                AdminTableText(item.title),
                AdminTableText(practiceSetTitle(item.practiceSetId)),
                AdminTableText('${item.durationSeconds}s'),
                AppChip(
                  text:
                      hasAudio
                          ? '${item.audioSizeBytes ?? 0} bytes'
                          : 'Missing',
                  type: hasAudio ? AppChipType.success : AppChipType.warning,
                ),
                AppChip(
                  text: hasTranscript ? 'Ready' : 'Missing',
                  type:
                      hasTranscript ? AppChipType.success : AppChipType.warning,
                ),
                _StatusChip(status: item.status),
              ],
              actions: Wrap(
                spacing: AppSizes.xs,
                runSpacing: AppSizes.xs,
                children: [
                  IconButton(
                    tooltip: 'Preview',
                    icon: const Icon(Icons.play_circle_outline),
                    onPressed: () => onPreview(item),
                  ),
                  IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => onEdit(item),
                  ),
                  IconButton(
                    tooltip: 'Publish',
                    icon: const Icon(Icons.publish_outlined),
                    onPressed:
                        item.status == ContentStatus.published
                            ? null
                            : () => onPublish(item),
                  ),
                  IconButton(
                    tooltip: 'Archive',
                    icon: const Icon(Icons.archive_outlined),
                    onPressed: () => onArchive(item),
                  ),
                  if (item.status == ContentStatus.draft)
                    IconButton(
                      tooltip: 'Delete draft',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => onDeleteDraft(item),
                    ),
                ],
              ),
            );
          }).toList(),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final type = switch (status) {
      ContentStatus.published => AppChipType.success,
      ContentStatus.archived => AppChipType.danger,
      ContentStatus.ready => AppChipType.info,
      _ => AppChipType.warning,
    };
    return AppChip(text: status, type: type);
  }
}

String? _emptyToNull(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}
