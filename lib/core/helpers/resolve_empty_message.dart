import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

String resolveEmptyMessage({
  required BuildContext context,
  required List<TaskModel> result,
  required String searchQuery,
  required bool hasFilters,
  required int selectedTabIndex,
  bool isDashboard = false,
}) {
  if (result.isNotEmpty) return '';

  if (searchQuery.isNotEmpty) {
    return context.tr('emptyMessages.no_results');
  }

  if (hasFilters) {
    return context.tr('emptyMessages.no_filters_match');
  }

  if (isDashboard) {
    return context.tr('emptyMessages.no_tasks');
  }

  switch (selectedTabIndex) {
    case 1:
      return context.tr('emptyMessages.no_completed_tasks');
    case 2:
      return context.tr('emptyMessages.no_trash_tasks');
    case 0:
    default:
      return context.tr('emptyMessages.all_tasks_completed');
  }
}
