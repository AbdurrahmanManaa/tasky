import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/task_progress_indicator.dart';

class AchievedTasks extends StatelessWidget {
  const AchievedTasks({
    super.key,
    required this.completionPercent,
    required this.completedCount,
    required this.totalCount,
  });

  final double completionPercent;
  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'tasks.achieved_tasks'.tr(),
                  style: TextStyle(
                    color: context.color.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'tasks.tasks_done'.tr(
                    namedArgs: {
                      'completed': '$completedCount',
                      'total': '$totalCount',
                    },
                  ),
                  style: TextStyle(
                    color: context.color.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          TaskProgressIndicator(percent: completionPercent),
        ],
      ),
    );
  }
}
