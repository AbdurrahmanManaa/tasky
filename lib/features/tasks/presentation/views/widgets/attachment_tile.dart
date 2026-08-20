import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/format_file_size.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

class AttachmentTile extends StatelessWidget {
  const AttachmentTile({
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

  IconData _getIconForType(String? mimeType, String? fileName) {
    final mime = mimeType?.toLowerCase() ?? '';
    final name = fileName?.toLowerCase() ?? '';

    if (mime.contains('pdf') || name.endsWith('.pdf')) {
      return Icons.picture_as_pdf_outlined;
    } else if (name.endsWith('.docx') || name.endsWith('.doc')) {
      return Icons.description_outlined;
    } else if (name.endsWith('.xlsx') ||
        name.endsWith('.xls') ||
        name.endsWith('.csv')) {
      return Icons.table_chart_outlined;
    } else if (name.endsWith('.zip') ||
        name.endsWith('.rar') ||
        name.endsWith('.7z')) {
      return Icons.folder_zip_outlined;
    }
    return Icons.insert_drive_file_outlined;
  }

  Color _getIconColor(
    BuildContext context,
    String? mimeType,
    String? fileName,
  ) {
    final mime = mimeType?.toLowerCase() ?? '';
    final name = fileName?.toLowerCase() ?? '';

    if (mime.contains('pdf') || name.endsWith('.pdf')) {
      return Colors.red;
    } else if (name.endsWith('.docx') || name.endsWith('.doc')) {
      return Colors.blue;
    } else if (name.endsWith('.xlsx') ||
        name.endsWith('.xls') ||
        name.endsWith('.csv')) {
      return Colors.green;
    } else if (name.endsWith('.zip') ||
        name.endsWith('.rar') ||
        name.endsWith('.7z')) {
      return Colors.orange;
    }
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return CustomContainer(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            _getIconForType(attachment.mimeType, attachment.name),
            color: _getIconColor(context, attachment.mimeType, attachment.name),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  attachment.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, color: colors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  formatFileSize(attachment.sizeInBytes),
                  style: TextStyle(fontSize: 14, color: colors.textMuted),
                ),
              ],
            ),
          ),
          if (!isReadOnly)
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              icon: Icon(Icons.delete_outline, color: colors.error),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
