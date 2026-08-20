import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/widgets/sync_indicator.dart';
import 'package:tasky/core/widgets/task_progress_indicator.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/category_cubit/category_cubit.dart';
import 'package:tasky/core/widgets/info_chip.dart';

class TaskItem extends StatelessWidget {
  const TaskItem({
    super.key,
    required this.task,
    this.onTap,
    this.onLongPress,
    this.onTapDown,
    required this.viewType,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final TaskModel task;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapDownCallback? onTapDown;
  final TaskViewType viewType;
  final bool isSelected;
  final bool isSelectionMode;

  String _formatTaskDate(DateTime dueAt, DateTime? reminderAt) {
    final localDueAt = dueAt.toLocal();
    final now = DateTime.now().toUtc();

    final isToday =
        localDueAt.year == now.year &&
        localDueAt.month == now.month &&
        localDueAt.day == now.day;

    final baseDate = isToday
        ? "Today"
        : "${localDueAt.day}/${localDueAt.month}/${localDueAt.year}";

    if (reminderAt != null) {
      final localReminder = reminderAt.toLocal();
      final hour = localReminder.hour % 12 == 0 ? 12 : localReminder.hour % 12;
      final amPm = localReminder.hour >= 12 ? "PM" : "AM";
      final minute = localReminder.minute.toString().padLeft(2, '0');
      return "$baseDate at $hour:$minute $amPm";
    }

    return baseDate;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isPlatformDark = Theme.of(context).brightness == Brightness.dark;
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();

    final isGuest = sessionState.isGuest;

    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        final allCategories = state is CategorySuccess
            ? state.categories
            : <CategoryModel>[];
        final taskCategorySet = task.categoryIsarIds.toSet();
        final taskCategories = allCategories
            .where((cat) => taskCategorySet.contains(cat.isarId))
            .toList();

        final shouldHideDetails = task.isCompleted || (task.isTrashed);
        final hasDueDate = task.dueAt != null && !shouldHideDetails;
        final hasReminder = task.reminderAt != null && !shouldHideDetails;

        String? warningMessage;
        if (task.trashRemainingDays != null) {
          warningMessage = 'lifecycle.deletes_in'.plural(
            task.trashRemainingDays!,
          );
        } else if (task.completedRemainingDays != null) {
          warningMessage = 'lifecycle.trashes_in'.plural(
            task.completedRemainingDays!,
          );
        }

        final hasMetadataFooter =
            taskCategories.isNotEmpty || hasDueDate || warningMessage != null;
        final hasSubtasks = task.subtasks.isNotEmpty;
        final hasAttachments = task.attachments.isNotEmpty;
        final attachmentsCount = hasAttachments ? task.attachments.length : 0;
        final hasBottomSection = hasSubtasks || hasAttachments;
        final hasAnyFooter = hasMetadataFooter || hasBottomSection;
        final totalSubtasks = hasSubtasks ? task.subtasks.length : 0;
        final completedSubtasks = hasSubtasks
            ? task.subtasks.where((sub) => sub.isCompleted).length
            : 0;
        final double completionPercent = totalSubtasks > 0
            ? (completedSubtasks / totalSubtasks)
            : 0.0;

        Color titleColor = colors.textPrimary;
        if (task.isCompleted) {
          titleColor = colors.textMuted;
        } else if (task.isOverdue) {
          titleColor = colors.error;
        }

        Color? priorityIndicatorColor;
        if (task.isOverdue) {
          priorityIndicatorColor = colors.error;
        } else if (task.isHighPriority) {
          priorityIndicatorColor = colors.primary;
        }

        final Color metadataColor = task.isOverdue
            ? colors.error
            : colors.primary;

        final Color selectionOuterColor = isSelected
            ? colors.textMuted.withValues(alpha: 0.4)
            : Colors.transparent;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: 0.12)
                : colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? Border.all(color: selectionOuterColor, width: 1.5)
                : (isPlatformDark
                      ? Border.all(color: Colors.transparent, width: 0)
                      : Border.all(color: colors.border, width: 1)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              onLongPress: onLongPress,
              onTapDown: onTapDown,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (priorityIndicatorColor != null)
                      Container(width: 4.0, color: priorityIndicatorColor),

                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isSelectionMode) ...[
                              Icon(
                                isSelected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: isSelected
                                    ? colors.primary
                                    : colors.iconSecondary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: titleColor,
                                            fontSize: 16,
                                            fontWeight:
                                                (task.isHighPriority ||
                                                    task.isOverdue)
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                            decoration: task.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      if (!isSelectionMode) ...[
                                        const SizedBox(width: 8),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (hasReminder) ...[
                                              Icon(
                                                Icons
                                                    .notifications_active_rounded,
                                                size: 16,
                                                color: metadataColor,
                                              ),
                                            ],
                                            if (!isGuest) ...[
                                              if (hasReminder)
                                                const SizedBox(width: 6),
                                              BlocBuilder<
                                                SettingsCubit,
                                                SettingsState
                                              >(
                                                builder:
                                                    (context, settingsState) {
                                                      final isItemSyncing =
                                                          !task.isSynced &&
                                                          settingsState
                                                              .isSyncing;
                                                      return SyncIndicator(
                                                        isSyncing:
                                                            isItemSyncing,
                                                        lastSyncedAt:
                                                            task.isSynced
                                                            ? DateTime.now()
                                                                  .toUtc()
                                                            : null,
                                                        size: 16,
                                                      );
                                                    },
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (task.description != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      task.description!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: task.isCompleted
                                            ? colors.textMuted
                                            : (task.isOverdue
                                                  ? colors.error.withValues(
                                                      alpha: 0.8,
                                                    )
                                                  : colors.textSecondary),
                                        fontSize: 13,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],

                                  if (hasAnyFooter) ...[
                                    const SizedBox(height: 8),
                                  ],
                                  if (hasMetadataFooter) ...[
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        if (warningMessage != null)
                                          InfoChip(
                                            label: warningMessage,
                                            color: colors.error,
                                            textColor: colors.textPrimary,
                                            isDimmed: false,
                                          ),
                                        if (hasDueDate)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 4,
                                            ),
                                            child: Text(
                                              _formatTaskDate(
                                                task.dueAt!,
                                                task.reminderAt,
                                              ),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: metadataColor,
                                              ),
                                            ),
                                          ),
                                        ...taskCategories.map((category) {
                                          final String rawName =
                                              category.isPredefined
                                              ? 'categories.${category.name.toLowerCase()}'
                                                    .tr()
                                              : category.name;

                                          final String formattedLabel =
                                              rawName.isNotEmpty
                                              ? '${rawName[0].toUpperCase()}${rawName.substring(1)}'
                                              : '';

                                          return InfoChip(
                                            label: formattedLabel,
                                            color: category.color,
                                            isDimmed: task.isCompleted,
                                          );
                                        }),
                                      ],
                                    ),
                                  ],
                                  if (hasBottomSection) ...[
                                    if (hasMetadataFooter) ...[
                                      const SizedBox(height: 8),
                                      Divider(
                                        color: colors.border.withValues(
                                          alpha: 0.5,
                                        ),
                                        thickness: 1,
                                        height: 1,
                                      ),
                                    ],
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (hasAttachments) ...[
                                          Icon(
                                            Icons.attach_file_outlined,
                                            size: 20,
                                            color: colors.iconMuted,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$attachmentsCount',
                                            style: TextStyle(
                                              color: colors.textSecondary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                        if (hasAttachments && hasSubtasks)
                                          const SizedBox(width: 12),
                                        if (hasSubtasks) ...[
                                          TaskProgressIndicator.mini(
                                            percent: completionPercent,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '$completedSubtasks/$totalSubtasks',
                                            style: TextStyle(
                                              color: colors.textSecondary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
