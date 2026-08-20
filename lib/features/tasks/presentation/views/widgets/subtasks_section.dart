import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sliver_tools/sliver_tools.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/subtask_tile.dart';

class SubtasksSection extends StatelessWidget {
  final List<Subtask> subtasks;
  final bool isReadOnly;
  final Function(BuildContext, {dynamic existingSubtask}) onShowSubtaskModal;
  final Function(int index, bool? isChecked) onStatusChanged;
  final Function(int index) onDeleteSubtask;

  const SubtasksSection({
    super.key,
    required this.subtasks,
    required this.isReadOnly,
    required this.onShowSubtaskModal,
    required this.onStatusChanged,
    required this.onDeleteSubtask,
  });

  @override
  Widget build(BuildContext context) {
    if (isReadOnly && subtasks.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final bool canAddSubtask = !isReadOnly && subtasks.length < 20;

    return MultiSliver(
      children: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HeaderTitle(title: 'subtasks.subtasks_header'.tr()),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index < subtasks.length) {
              final subtask = subtasks[index];
              return SubtaskTile(
                subtask: subtask,
                isReadOnly: isReadOnly,
                onStatusChanged: (isChecked) =>
                    onStatusChanged(index, isChecked),
                onEdit: () =>
                    onShowSubtaskModal(context, existingSubtask: subtask),
                onDelete: () => onDeleteSubtask(index),
              );
            }

            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: CustomContainer(
                onTap: () => onShowSubtaskModal(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 20, color: context.color.iconPrimary),
                    const SizedBox(width: 6.0),
                    Text(
                      'subtasks.add_subtask'.tr(),
                      style: TextStyle(
                        color: context.color.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }, childCount: subtasks.length + (canAddSubtask ? 1 : 0)),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }
}
