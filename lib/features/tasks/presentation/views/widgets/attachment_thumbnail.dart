import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/format_file_size.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

class AttachmentThumbnail extends StatelessWidget {
  const AttachmentThumbnail({
    super.key,
    required this.attachment,
    required this.isReadOnly,
    this.onDelete,
    this.onTap,
  });

  final Attachment attachment;
  final bool isReadOnly;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final formattedSize = formatFileSize(attachment.sizeInBytes ?? 0);

    final imagePath = attachment.localFilePath;
    final photoUrl = attachment.fileUrl;

    final isLocalOriginal =
        imagePath != null &&
        !imagePath.startsWith('http') &&
        File(imagePath).existsSync();

    final fallbackIcon = Center(
      child: Icon(Icons.image_outlined, color: colors.iconPrimary, size: 28),
    );

    Widget buildImageContent() {
      if (isLocalOriginal) {
        return Image.file(File(imagePath), fit: BoxFit.cover);
      }

      if (photoUrl != null && photoUrl.isNotEmpty) {
        return Image.network(
          photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackIcon,
        );
      }

      return fallbackIcon;
    }

    return Container(
      width: 100,
      height: 100,
      margin: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: isDarkMode ? null : Border.all(color: colors.border, width: 1),
        color: colors.surface,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          buildImageContent(),
          if (formattedSize.isNotEmpty)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.4),
                    ],
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          if (formattedSize.isNotEmpty)
            Positioned(
              bottom: 6,
              left: 6,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    formattedSize,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          if (!isReadOnly && onDelete != null)
            Positioned(
              top: 4,
              right: 4,
              child: Material(
                color: colors.surface,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: colors.iconPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
