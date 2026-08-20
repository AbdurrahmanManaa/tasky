import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/category_cubit/category_cubit.dart';

class ActiveFiltersBar extends StatelessWidget {
  final Set<int> currentCategoryIds;
  final bool currentHighPriorityOnly;
  final bool currentHasAttachments;
  final bool currentHasSubtasks;
  final bool currentHasReminders;
  final TaskSortOption currentSortOption;
  final List<Map<String, dynamic>> predefinedCategories;
  final Function(
    Set<int> categoryIds,
    bool highPriority,
    bool hasAttachments,
    bool hasSubtasks,
    bool hasReminders,
    TaskSortOption sortOption,
  )
  onFiltersChanged;
  const ActiveFiltersBar({
    super.key,
    required this.currentCategoryIds,
    required this.currentHighPriorityOnly,
    required this.currentHasAttachments,
    required this.currentHasSubtasks,
    required this.currentHasReminders,
    required this.currentSortOption,
    required this.predefinedCategories,
    required this.onFiltersChanged,
  });

  String _getSortLabel(TaskSortOption option) {
    switch (option) {
      case TaskSortOption.newestFirst:
        return 'sort.newest_first'.tr();
      case TaskSortOption.oldestFirst:
        return 'sort.oldest_first'.tr();
      case TaskSortOption.recentlyUpdated:
        return 'sort.recently_updated'.tr();
    }
  }

  IconData _getSortIcon(TaskSortOption option) {
    switch (option) {
      case TaskSortOption.newestFirst:
        return Icons.arrow_downward_rounded;
      case TaskSortOption.oldestFirst:
        return Icons.arrow_upward_rounded;
      case TaskSortOption.recentlyUpdated:
        return Icons.update_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSortingActive = currentSortOption != TaskSortOption.newestFirst;

    final hasActiveFilters =
        currentCategoryIds.isNotEmpty ||
        currentHighPriorityOnly ||
        isSortingActive;

    final categoryState = context.read<CategoryCubit>().state;
    final isCategorySuccess = categoryState is CategorySuccess;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: hasActiveFilters
          ? Container(
              height: 38,
              margin: const EdgeInsets.only(top: 12),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: kHorizontalPadding,
                ),
                children: [
                  if (currentSortOption != TaskSortOption.newestFirst)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: Icon(
                          _getSortIcon(currentSortOption),
                          size: 16,
                          color: context.color.primary,
                        ),
                        label: Text(_getSortLabel(currentSortOption)),
                        labelStyle: TextStyle(
                          color: context.color.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: context.color.primary.withValues(
                          alpha: 0.06,
                        ),
                        side: BorderSide(
                          color: context.color.primary.withValues(alpha: 0.2),
                          width: 1,
                        ),
                        deleteIcon: Icon(
                          Icons.refresh_rounded,
                          size: 16,
                          color: context.color.primary,
                        ),
                        onDeleted: () {
                          onFiltersChanged(
                            currentCategoryIds,
                            currentHighPriorityOnly,
                            currentHasAttachments,
                            currentHasSubtasks,
                            currentHasReminders,
                            TaskSortOption.newestFirst,
                          );
                        },
                      ),
                    ),
                  if (currentHighPriorityOnly)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        label: Text('tasks.label_high_priority_only'.tr()),
                        labelStyle: TextStyle(
                          color: context.color.primary,
                          fontSize: 12,
                        ),
                        backgroundColor: context.color.primary.withValues(
                          alpha: 0.1,
                        ),
                        deleteIcon: Icon(
                          Icons.cancel,
                          size: 16,
                          color: context.color.primary,
                        ),
                        onDeleted: () {
                          onFiltersChanged(
                            currentCategoryIds,
                            false,
                            currentHasAttachments,
                            currentHasSubtasks,
                            currentHasReminders,
                            currentSortOption,
                          );
                        },
                      ),
                    ),
                  if (currentHasAttachments)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: Icon(
                          Icons.attach_file_rounded,
                          size: 16,
                          color: context.color.primary,
                        ),
                        label: Text('tasks.label_has_attachments'.tr()),
                        labelStyle: TextStyle(
                          color: context.color.primary,
                          fontSize: 12,
                        ),
                        backgroundColor: context.color.primary.withValues(
                          alpha: 0.1,
                        ),
                        deleteIcon: Icon(
                          Icons.cancel,
                          size: 16,
                          color: context.color.primary,
                        ),
                        onDeleted: () {
                          onFiltersChanged(
                            currentCategoryIds,
                            currentHighPriorityOnly,
                            false,
                            currentHasSubtasks,
                            currentHasReminders,
                            currentSortOption,
                          );
                        },
                      ),
                    ),
                  if (currentHasSubtasks)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: Icon(
                          Icons.account_tree_outlined,
                          size: 16,
                          color: context.color.primary,
                        ),
                        label: Text('tasks.label_has_subtasks'.tr()),
                        labelStyle: TextStyle(
                          color: context.color.primary,
                          fontSize: 12,
                        ),
                        backgroundColor: context.color.primary.withValues(
                          alpha: 0.1,
                        ),
                        deleteIcon: Icon(
                          Icons.cancel,
                          size: 16,
                          color: context.color.primary,
                        ),
                        onDeleted: () {
                          onFiltersChanged(
                            currentCategoryIds,
                            currentHighPriorityOnly,
                            currentHasAttachments,
                            false,
                            currentHasReminders,
                            currentSortOption,
                          );
                        },
                      ),
                    ),
                  if (currentHasReminders)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        avatar: Icon(
                          Icons.notifications_active_outlined,
                          size: 16,
                          color: context.color.primary,
                        ),
                        label: Text('tasks.label_has_reminders'.tr()),
                        labelStyle: TextStyle(
                          color: context.color.primary,
                          fontSize: 12,
                        ),
                        backgroundColor: context.color.primary.withValues(
                          alpha: 0.1,
                        ),
                        deleteIcon: Icon(
                          Icons.cancel,
                          size: 16,
                          color: context.color.primary,
                        ),
                        onDeleted: () {
                          onFiltersChanged(
                            currentCategoryIds,
                            currentHighPriorityOnly,
                            currentHasAttachments,
                            currentHasSubtasks,
                            false,
                            currentSortOption,
                          );
                        },
                      ),
                    ),
                  ...currentCategoryIds.map((categoryId) {
                    CategoryModel? matchingCategory;

                    if (isCategorySuccess) {
                      matchingCategory = categoryState.categories.firstWhere(
                        (cat) => cat.isarId == categoryId,
                        orElse: () =>
                            CategoryModel()
                              ..name = 'labels.unknown_category'.tr(),
                      );
                    } else {
                      try {
                        final localData = predefinedCategories.firstWhere(
                          (element) => element['name'].hashCode == categoryId,
                        );
                        matchingCategory = CategoryModel.fromJson(localData);
                      } catch (_) {
                        matchingCategory = CategoryModel()
                          ..name = "Category #$categoryId";
                      }
                    }

                    final displayTitle = matchingCategory.isPredefined
                        ? 'categories.${matchingCategory.name.toLowerCase()}'
                              .tr()
                        : matchingCategory.name;

                    final chipColor = matchingCategory.colorValue != 0
                        ? Color(matchingCategory.colorValue)
                        : context.color.primary;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        label: Text(displayTitle),
                        labelStyle: TextStyle(
                          color: chipColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: chipColor.withValues(alpha: 0.12),
                        side: BorderSide(
                          color: chipColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                        deleteIcon: Icon(
                          Icons.cancel,
                          size: 16,
                          color: chipColor,
                        ),
                        onDeleted: () {
                          final updatedIds = Set<int>.from(currentCategoryIds)
                            ..remove(categoryId);
                          onFiltersChanged(
                            updatedIds,
                            currentHighPriorityOnly,
                            currentHasAttachments,
                            currentHasSubtasks,
                            currentHasReminders,
                            currentSortOption,
                          );
                        },
                      ),
                    );
                  }),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
