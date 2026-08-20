import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:sliver_tools/sliver_tools.dart';
import 'package:tasky/core/helpers/attachment_handler.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/attachment_thumbnail.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/attachment_tile.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/attachment_viewer.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/audio_player_card.dart';

class AttachmentsSection extends StatelessWidget {
  final List<Attachment> attachments;
  final bool isReadOnly;
  final VoidCallback onAddAttachment;
  final VoidCallback? onRecordSpeech;
  final Function(int index) onDeleteAttachment;
  final Function(int index, File editedFile)? onEditAttachment;
  final bool Function(Attachment attachment) isImageMime;
  final bool Function(Attachment attachment)? isAudioMime;

  const AttachmentsSection({
    super.key,
    required this.attachments,
    required this.isReadOnly,
    required this.onAddAttachment,
    this.onRecordSpeech,
    required this.onDeleteAttachment,
    this.onEditAttachment,
    required this.isImageMime,
    this.isAudioMime,
  });

  bool _checkIsAudio(Attachment attachment) {
    if (isAudioMime != null) {
      return isAudioMime!(attachment);
    }
    final mime = attachment.mimeType ?? '';
    if (mime.startsWith('audio/')) return true;

    final path = attachment.localFilePath ?? attachment.fileUrl ?? '';
    final ext = p.extension(path).toLowerCase().replaceAll('.', '');
    return AttachmentHandler.audioExtensions.contains(ext);
  }

  Future<void> _handleTap(
    BuildContext context,
    int index,
    Attachment attachment,
  ) async {
    final bool isImage = isImageMime(attachment);

    final String path = attachment.localFilePath ?? attachment.fileUrl ?? '';
    final String ext = p.extension(path).toLowerCase().replaceAll('.', '');
    final bool isPdf =
        (attachment.mimeType == 'application/pdf') || ext == 'pdf';

    await AttachmentViewer.openAttachment(
      context,
      attachment,
      isEditable: !isReadOnly && (isImage || isPdf) && onEditAttachment != null,
      onEdited: (File editedFile) async {
        await onEditAttachment?.call(index, editedFile);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final indexedAttachments = attachments
        .asMap()
        .entries
        .where((entry) => entry.value.localFilePath != "a_file_removed")
        .toList();

    if (isReadOnly && indexedAttachments.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final visualAttachments = indexedAttachments
        .where((entry) => isImageMime(entry.value))
        .toList();

    final audioAttachments = indexedAttachments
        .where(
          (entry) => !isImageMime(entry.value) && _checkIsAudio(entry.value),
        )
        .toList();

    final documentAttachments = indexedAttachments
        .where(
          (entry) => !isImageMime(entry.value) && !_checkIsAudio(entry.value),
        )
        .toList();

    final int currentTotalBytes = indexedAttachments.fold(
      0,
      (sum, entry) => sum + (entry.value.sizeInBytes ?? 0),
    );

    final bool canAddAttachment =
        !isReadOnly && currentTotalBytes < AttachmentHandler.globalMaxSizeBytes;

    return MultiSliver(
      children: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HeaderTitle(title: 'attachments.attachments_header'.tr()),
          ),
        ),
        if (visualAttachments.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: visualAttachments.length,
                itemBuilder: (context, index) {
                  final entry = visualAttachments[index];
                  return AttachmentThumbnail(
                    attachment: entry.value,
                    isReadOnly: isReadOnly,
                    onDelete: () => onDeleteAttachment(entry.key),
                    onTap: () => _handleTap(context, entry.key, entry.value),
                  );
                },
              ),
            ),
          ),
          if (audioAttachments.isNotEmpty ||
              documentAttachments.isNotEmpty ||
              canAddAttachment)
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],
        if (audioAttachments.isNotEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final entry = audioAttachments[index];
              final attachment = entry.value;
              final localPath = attachment.localFilePath;
              final audioPath = (localPath != null && localPath.isNotEmpty)
                  ? localPath
                  : attachment.fileUrl;

              if (audioPath == null || audioPath.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: AttachmentTile(
                    attachment: attachment,
                    isReadOnly: isReadOnly,
                    onDelete: () => onDeleteAttachment(entry.key),
                    onTap: () => _handleTap(context, entry.key, attachment),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: AudioPlayerCard(
                  filePath: audioPath,
                  fileName: attachment.name,
                  fileSizeBytes: attachment.sizeInBytes,
                  onDelete: isReadOnly
                      ? null
                      : () => onDeleteAttachment(entry.key),
                ),
              );
            }, childCount: audioAttachments.length),
          ),
        if (documentAttachments.isNotEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final entry = documentAttachments[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < documentAttachments.length - 1 ? 8.0 : 0.0,
                ),
                child: AttachmentTile(
                  attachment: entry.value,
                  isReadOnly: isReadOnly,
                  onDelete: () => onDeleteAttachment(entry.key),
                  onTap: () => _handleTap(context, entry.key, entry.value),
                ),
              );
            }, childCount: documentAttachments.length),
          ),
        if (canAddAttachment)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  Expanded(
                    child: CustomContainer(
                      onTap: onAddAttachment,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            size: 18,
                            color: context.color.iconPrimary,
                          ),
                          const SizedBox(width: 6.0),
                          Text(
                            'attachments.add_attachment'.tr(),
                            style: TextStyle(
                              color: context.color.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (onRecordSpeech != null) ...[
                    const SizedBox(width: 8.0),
                    CustomContainer(
                      onTap: onRecordSpeech,
                      child: Icon(
                        Icons.mic,
                        size: 20,
                        color: context.color.iconPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}
