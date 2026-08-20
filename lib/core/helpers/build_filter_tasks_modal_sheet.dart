import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/helpers/build_modal_bottom_sheet.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/categories_wrap.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_switch_list_tile.dart';
import 'package:tasky/core/widgets/header_title.dart';

void buildFilterTasksModalSheet({
  required BuildContext context,
  required Set<int> selectedCategoryIds,
  required bool showHighPriorityOnly,
  required bool hasAttachments,
  required bool hasSubtasks,
  required bool hasReminders,
  required TaskSortOption currentSortOption,
  required void Function(
    Set<int> categoryIds,
    bool highPriority,
    bool hasAttachments,
    bool hasSubtasks,
    bool hasReminders,
    TaskSortOption sortOption,
  )
  onApplyFilters,
}) {
  Set<int> tempSelectedIds = Set.from(selectedCategoryIds);
  bool tempHighPriority = showHighPriorityOnly;
  bool tempHasAttachments = hasAttachments;
  bool tempHasSubtasks = hasSubtasks;
  bool tempHasReminders = hasReminders;
  TaskSortOption tempSortOption = currentSortOption;

  buildModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: kHorizontalPadding,
              right: kHorizontalPadding,
              top: kHorizontalPadding,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_outlined,
                        color: context.color.iconPrimary,
                      ),
                    ),
                    HeaderTitle(title: 'tasks.filter_tasks'.tr()),
                    TextButton(
                      onPressed: () {
                        onApplyFilters(
                          {},
                          false,
                          false,
                          false,
                          false,
                          TaskSortOption.newestFirst,
                        );
                        Navigator.pop(context);
                      },
                      child: Text(
                        'general.reset'.tr(),
                        style: TextStyle(
                          color: context.color.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                CustomSwitchListTile(
                  title: 'tasks.label_high_priority_only'.tr(),
                  isSwitched: tempHighPriority,
                  onSwitched: (value) {
                    setState(() => tempHighPriority = value);
                  },
                ),
                CustomSwitchListTile(
                  title: 'tasks.label_has_attachments'.tr(),
                  isSwitched: tempHasAttachments,
                  onSwitched: (value) {
                    setState(() => tempHasAttachments = value);
                  },
                ),
                CustomSwitchListTile(
                  title: 'tasks.label_has_subtasks'.tr(),
                  isSwitched: tempHasSubtasks,
                  onSwitched: (value) {
                    setState(() => tempHasSubtasks = value);
                  },
                ),
                CustomSwitchListTile(
                  title: 'tasks.label_has_reminders'.tr(),
                  isSwitched: tempHasReminders,
                  onSwitched: (value) {
                    setState(() => tempHasReminders = value);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'sort.title'.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: context.color.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<TaskSortOption>(
                  initialValue: tempSortOption,
                  dropdownColor: context.color.background,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: TaskSortOption.newestFirst,
                      child: Text('sort.newest_first'.tr()),
                    ),
                    DropdownMenuItem(
                      value: TaskSortOption.oldestFirst,
                      child: Text('sort.oldest_first'.tr()),
                    ),
                    DropdownMenuItem(
                      value: TaskSortOption.recentlyUpdated,
                      child: Text('sort.recently_updated'.tr()),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => tempSortOption = value);
                  },
                ),
                const SizedBox(height: 16),
                CategoriesWrap(
                  allowMultipleSelection: true,
                  selectedCategoryIsarIds: tempSelectedIds,
                  onChanged: (updated) {
                    setState(() => tempSelectedIds = updated);
                  },
                  showAddButton: false,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  title: 'tasks.apply_filter'.tr(),
                  onPressed: () {
                    onApplyFilters(
                      tempSelectedIds,
                      tempHighPriority,
                      tempHasAttachments,
                      tempHasSubtasks,
                      tempHasReminders,
                      tempSortOption,
                    );
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      );
    },
  );
}
