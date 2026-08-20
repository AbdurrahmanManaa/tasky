import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';

class TaskFormAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TaskFormAppBar({
    super.key,
    required this.currentTask,
    required this.appBarTitle,
  });

  final TaskModel? currentTask;
  final String appBarTitle;

  @override
  Widget build(BuildContext context) {
    final bool hasTask = currentTask != null;

    return buildAppBar(
      context,
      title: appBarTitle,
      isLeadingVisible: true,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () async {
          final cubit = context.read<TaskFormCubit>();

          if (cubit.isFormModified) {
            final shouldPop = await buildConfirmationDialog(
              context: context,
              title: 'confirmDialog.discard_changes_title'.tr(),
              content: 'confirmDialog.discard_changes_confirm'.tr(),
              cancelText: 'general.keep_editing'.tr(),
              confirmText: 'general.discard'.tr(),
            );

            if (shouldPop == true && context.mounted) {
              Navigator.pop(context);
            }
          } else {
            Navigator.pop(context);
          }
        },
      ),
      actions: hasTask
          ? [
              if (currentTask!.isTrashed) ...[
                IconButton(
                  icon: const Icon(Icons.restore_rounded),

                  color: context.color.iconPrimary,

                  tooltip: 'general.restore'.tr(),

                  onPressed: () async {
                    await context.read<TaskFormCubit>().updateTaskTrashStatus(
                      task: currentTask!,
                      isTrashed: false,
                    );
                  },
                ),

                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: context.color.iconPrimary),
                  color: context.color.surface,
                  onSelected: (value) => _handleMenuSelection(context, value),

                  itemBuilder: (context) => [
                    _buildPopupItem(
                      value: 'delete_permanently',

                      text: 'general.delete_permanently'.tr(),

                      color: context.color.error,
                    ),
                  ],
                ),
              ] else ...[
                IconButton(
                  icon: Icon(
                    currentTask!.isCompleted
                        ? Icons.radio_button_unchecked
                        : Icons.task_alt,

                    color: context.color.iconPrimary,
                  ),

                  tooltip: currentTask!.isCompleted
                      ? 'general.mark_as_incomplete'.tr()
                      : 'general.mark_as_complete'.tr(),

                  onPressed: () async {
                    await context.read<TaskFormCubit>().toggleComplete(
                      currentTask!,
                    );
                  },
                ),

                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: context.color.iconPrimary),
                  color: context.color.surface,
                  onSelected: (value) => _handleMenuSelection(context, value),

                  itemBuilder: (context) => [
                    _buildPopupItem(
                      value: 'priority',

                      text: currentTask!.isHighPriority
                          ? 'general.remove_high_priority'.tr()
                          : 'general.make_high_priority'.tr(),

                      color: context.color.textPrimary,
                    ),

                    _buildPopupItem(
                      value: 'duplicate',

                      text: 'general.duplicate'.tr(),

                      color: context.color.textPrimary,
                    ),

                    const PopupMenuDivider(),

                    _buildPopupItem(
                      value: 'trash',

                      text: 'general.move_to_trash'.tr(),

                      color: context.color.error,
                    ),

                    _buildPopupItem(
                      value: 'delete_permanently',

                      text: 'general.delete_permanently'.tr(),

                      color: context.color.error,
                    ),
                  ],
                ),
              ],
            ]
          : null,
    );
  }

  PopupMenuItem<String> _buildPopupItem({
    required String value,
    required String text,
    required Color color,
  }) {
    return PopupMenuItem(
      value: value,
      child: Text(text, style: TextStyle(color: color)),
    );
  }

  void _handleMenuSelection(BuildContext context, String value) async {
    if (!context.mounted) return;

    final cubit = context.read<TaskFormCubit>();

    switch (value) {
      case 'priority':
        await cubit.togglePriority(currentTask!);

        break;

      case 'duplicate':
        await cubit.duplicateTask(currentTask!);

        break;

      case 'trash':
        await cubit.updateTaskTrashStatus(task: currentTask!, isTrashed: true);

        break;

      case 'delete_permanently':
        final confirmDelete = await buildConfirmationDialog(
          context: context,

          title: 'confirmDialog.delete_task_title'.tr(),

          content: 'confirmDialog.delete_task_confirm'.tr(),

          cancelText: 'general.cancel'.tr(),

          confirmText: 'general.delete'.tr(),
        );

        if (confirmDelete == true) {
          await cubit.deleteTask(currentTask!.isarId);
        }

        break;
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
