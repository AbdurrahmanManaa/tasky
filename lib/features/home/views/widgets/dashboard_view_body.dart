import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/helpers/date_time_pickers.dart';
import 'package:tasky/core/helpers/resolve_empty_message.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_error_widget.dart';
import 'package:tasky/core/widgets/custom_sliver_app_bar.dart';
import 'package:tasky/features/home/views/widgets/achieved_tasks.dart';
import 'package:tasky/features/home/views/widgets/dashboard_app_bar.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/core/widgets/tasks_section.dart';
import 'package:tasky/features/tasks/presentation/view_model/dashboard_cubit/dashboard_cubit.dart';

class DashboardViewBody extends StatefulWidget {
  const DashboardViewBody({super.key});

  @override
  State<DashboardViewBody> createState() => _DashboardViewBodyState();
}

class _DashboardViewBodyState extends State<DashboardViewBody> {
  void _showContextMenu(
    BuildContext context,
    TaskModel task,
    Offset tapPosition,
  ) async {
    HapticFeedback.vibrate();

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final bool isHighPriority = task.isHighPriority == true;
    final bool isOverdue = task.isOverdue;

    final RelativeRect menuPosition = RelativeRect.fromSize(
      Rect.fromLTWH(tapPosition.dx, tapPosition.dy, 0, 0),
      overlay.size,
    );

    final TaskMenuAction? selectedAction = await showMenu<TaskMenuAction>(
      color: context.color.surface,
      context: context,
      position: menuPosition,
      constraints: const BoxConstraints(minWidth: 200),
      menuPadding: EdgeInsets.zero,
      elevation: 8,
      items: [
        if (isOverdue) ...[
          PopupMenuItem(
            value: TaskMenuAction.rescheduleToday,
            child: Text(
              'general.reschedule_today'.tr(),
              style: TextStyle(color: context.color.textPrimary),
            ),
          ),
          PopupMenuItem(
            value: TaskMenuAction.rescheduleTomorrow,
            child: Text(
              'general.reschedule_tomorrow'.tr(),
              style: TextStyle(color: context.color.textPrimary),
            ),
          ),
          PopupMenuItem(
            value: TaskMenuAction.rescheduleCustom,
            child: Text(
              'general.reschedule_custom'.tr(),
              style: TextStyle(color: context.color.textPrimary),
            ),
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          value: TaskMenuAction.togglePriority,
          child: Text(
            isHighPriority
                ? 'general.remove_high_priority'.tr()
                : 'general.make_high_priority'.tr(),
            style: TextStyle(color: context.color.textPrimary),
          ),
        ),
        PopupMenuItem(
          value: TaskMenuAction.moveToTrash,
          child: Text(
            'general.move_to_trash'.tr(),
            style: TextStyle(color: context.color.error),
          ),
        ),
        PopupMenuItem(
          value: TaskMenuAction.deletePermanently,
          child: Text(
            'general.delete_permanently'.tr(),
            style: TextStyle(color: context.color.error),
          ),
        ),
      ],
    );

    if (selectedAction != null && mounted) {
      _handleSingleAction(selectedAction, task);
    }
  }

  void _handleSingleAction(TaskMenuAction action, TaskModel task) async {
    final cubit = context.read<DashboardCubit>();
    final now = DateTime.now().toUtc();

    switch (action) {
      case TaskMenuAction.rescheduleToday:
        final baseTime =
            task.reminderAt?.toLocal() ?? task.dueAt?.toLocal() ?? now;
        final newDate = DateTime(
          now.year,
          now.month,
          now.day,
          baseTime.hour,
          baseTime.minute,
        ).toUtc();

        await cubit.updateTaskDates(
          task: task,
          dueAt: newDate,
          reminderAt: task.reminderAt != null ? newDate : null,
        );
        if (mounted) {
          buildSnackbar(context, 'messages.rescheduled_to_today'.tr());
        }
        break;

      case TaskMenuAction.rescheduleTomorrow:
        final tomorrow = now.add(const Duration(days: 1));
        final baseTime =
            task.reminderAt?.toLocal() ?? task.dueAt?.toLocal() ?? now;
        final newDate = DateTime(
          tomorrow.year,
          tomorrow.month,
          tomorrow.day,
          baseTime.hour,
          baseTime.minute,
        ).toUtc();

        await cubit.updateTaskDates(
          task: task,
          dueAt: newDate,
          reminderAt: task.reminderAt != null ? newDate : null,
        );
        if (mounted) {
          buildSnackbar(context, 'messages.rescheduled_to_tomorrow'.tr());
        }
        break;

      case TaskMenuAction.rescheduleCustom:
        final DateTime? pickedDateTime = await DateTimePickers.pickFullDateTime(
          context: context,
          initialDateTime: task.dueAt?.toLocal(),
          isEditMode: true,
        );

        if (pickedDateTime != null && mounted) {
          final utcDateTime = pickedDateTime.toUtc();

          await cubit.updateTaskDates(
            task: task,
            dueAt: utcDateTime,
            reminderAt: task.reminderAt != null ? utcDateTime : null,
          );
          if (mounted) buildSnackbar(context, 'messages.task_rescheduled'.tr());
        }
        break;

      case TaskMenuAction.togglePriority:
        await cubit.togglePriority(task);
        break;

      case TaskMenuAction.moveToTrash:
        await cubit.updateTaskTrashStatus(task: task, isTrashed: true);
        if (mounted) {
          buildSnackbar(context, 'messages.task_moved_to_trash'.tr());
        }
        break;

      case TaskMenuAction.deletePermanently:
        final confirmDelete = await buildConfirmationDialog(
          context: context,
          title: 'confirmDialog.delete_task_title'.tr(),
          content: 'confirmDialog.delete_task_confirm'.tr(),
          cancelText: 'general.cancel'.tr(),
          confirmText: 'general.delete'.tr(),
        );

        if (confirmDelete == true && mounted) {
          await cubit.deleteTask(task.isarId);
          if (mounted) {
            buildSnackbar(context, 'messages.task_deleted'.tr());
          }
        }
        break;

      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardSuccess) {
          final highPriorityPreview = state.highPriorityTasks;
          final regularPreview = state.normalPriorityTasks;
          final totalPreviewCount =
              highPriorityPreview.length + regularPreview.length;

          if (totalPreviewCount == 0) {
            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 4)),
                const CustomSliverAppBar(
                  pinned: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: kHorizontalPadding,
                    ),
                    child: DashboardAppBar(),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: CustomErrorWidget(
                    text: resolveEmptyMessage(
                      context: context,
                      result: const [],
                      searchQuery: '',
                      hasFilters: false,
                      selectedTabIndex: 0,
                      isDashboard: true,
                    ),
                  ),
                ),
              ],
            );
          }

          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 4)),
              const CustomSliverAppBar(
                pinned: true,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: kHorizontalPadding),
                  child: DashboardAppBar(),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: kHorizontalPadding,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.totalTasksCount > 0)
                        AchievedTasks(
                          completionPercent: state.completionPercentage,
                          completedCount: state.completedTasksCount,
                          totalCount: state.totalTasksCount,
                        ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (highPriorityPreview.isNotEmpty) ...[
                TasksSection(
                  viewType: TaskViewType.dashboard,
                  taskType: TaskType.highPriority,
                  tasks: highPriorityPreview,
                  titleKey: 'tasks.high_priority',
                  onLongPressTask: (task, tapPosition) {
                    _showContextMenu(context, task, tapPosition);
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
              if (regularPreview.isNotEmpty) ...[
                TasksSection(
                  viewType: TaskViewType.dashboard,
                  taskType: TaskType.regular,
                  tasks: regularPreview,
                  titleKey: 'tasks.regular_tasks',
                  onLongPressTask: (task, tapPosition) {
                    _showContextMenu(context, task, tapPosition);
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 50)),
            ],
          );
        } else if (state is DashboardError) {
          return CustomErrorWidget(text: state.message);
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}
