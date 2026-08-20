import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

class SubtaskTile extends StatelessWidget {
  final Subtask subtask;
  final bool isReadOnly;
  final ValueChanged<bool?> onStatusChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SubtaskTile({
    super.key,
    required this.subtask,
    required this.isReadOnly,
    required this.onStatusChanged,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return Row(
      children: [
        Transform.scale(
          scale: 0.9,
          child: Checkbox(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            value: subtask.isCompleted,
            activeColor: colors.primary,
            checkColor: colors.iconPrimary,
            side: BorderSide(color: colors.iconPrimary),
            onChanged: isReadOnly ? null : onStatusChanged,
          ),
        ),
        Expanded(
          child: Text(
            (subtask.title == null || subtask.title!.isEmpty)
                ? ''
                : subtask.title!,
            style: TextStyle(
              fontSize: 15,
              color: subtask.isCompleted
                  ? colors.textMuted
                  : colors.textPrimary,
              decoration: subtask.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
        ),
        if (!isReadOnly)
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: colors.iconPrimary),
            color: colors.surface,
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Text(
                  'general.edit'.tr(),
                  style: TextStyle(color: colors.textPrimary),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'general.delete'.tr(),
                  style: TextStyle(color: colors.error),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
