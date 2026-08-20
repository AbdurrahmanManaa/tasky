import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sliver_tools/sliver_tools.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/task_item.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/views/task_form_view.dart';

class TasksSection extends StatelessWidget {
  const TasksSection({
    super.key,
    required this.tasks,
    this.titleKey,
    required this.taskType,
    required this.viewType,
    this.selectedTasks = const [],
    this.isSelectionMode = false,
    this.onToggleSelection,
    this.onLongPressTask,
  });

  final List<TaskModel> tasks;
  final String? titleKey;
  final TaskType taskType;
  final TaskViewType viewType;
  final List<TaskModel> selectedTasks;
  final bool isSelectionMode;
  final Function(TaskModel)? onToggleSelection;
  final Function(TaskModel task, Offset tapPosition)? onLongPressTask;

  @override
  Widget build(BuildContext context) {
    return MultiSliver(
      children: [
        if (viewType == TaskViewType.dashboard && titleKey != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: 16,
                left: kHorizontalPadding,
                right: kHorizontalPadding,
              ),
              child: Text(
                context.tr(titleKey!),
                style: TextStyle(
                  color: taskType == TaskType.highPriority
                      ? context.color.primary
                      : context.color.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final task = tasks[index];
                final bool isSelected = selectedTasks.contains(task);
                Offset localTapPosition = Offset.zero;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TaskItem(
                    task: task,
                    viewType: viewType,
                    isSelected: isSelected,
                    isSelectionMode: isSelectionMode,
                    onTap: () {
                      if (isSelectionMode && onToggleSelection != null) {
                        onToggleSelection!(task);
                      } else {
                        Navigator.pushNamed(
                          context,
                          TaskFormView.routeName,
                          arguments: task,
                        );
                      }
                    },
                    onLongPress: () {
                      if (viewType == TaskViewType.dashboard &&
                          !isSelectionMode) {
                        if (onLongPressTask != null) {
                          onLongPressTask!(task, localTapPosition);
                        }
                      } else {
                        if (onToggleSelection != null) {
                          onToggleSelection!(task);
                        }
                      }
                    },
                    onTapDown: (details) {
                      localTapPosition = details.globalPosition;
                    },
                  ),
                );
              },
              childCount: tasks.length,
              findChildIndexCallback: (Key key) {
                final ValueKey<int> valueKey = key as ValueKey<int>;
                final index = tasks.indexWhere(
                  (t) => t.isarId == valueKey.value,
                );
                return index >= 0 ? index : null;
              },
            ),
          ),
        ),
      ],
    );
  }
}
