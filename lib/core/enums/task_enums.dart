enum TaskViewType { dashboard, allTasks, completed, trash }

enum TaskType { highPriority, regular }

enum TaskMenuAction {
  toggleComplete,
  togglePriority,
  duplicate,
  moveToTrash,
  restore,
  deletePermanently,
  rescheduleToday,
  rescheduleTomorrow,
  rescheduleCustom,
}

enum TaskActionType {
  add,
  update,
  softDelete,
  restore,
  delete,
  duplicate,
  toggleComplete,
  togglePriority,
}

enum TaskSortOption { newestFirst, oldestFirst, recentlyUpdated }
