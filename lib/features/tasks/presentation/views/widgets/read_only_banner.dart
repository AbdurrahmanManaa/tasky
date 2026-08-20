import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

class ReadOnlyBanner extends StatelessWidget {
  final TaskModel? task;
  const ReadOnlyBanner({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final isTrashed = task?.isTrashed ?? false;
    final statusColor = isTrashed ? context.color.error : context.color.primary;
    final statusIcon = isTrashed ? Icons.delete_outline : Icons.lock_outline;
    final hintText = isTrashed
        ? 'tasks.read_only_trashed_hint'.tr()
        : 'tasks.read_only_completed_hint'.tr();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hintText,
              style: TextStyle(
                color: statusColor,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
