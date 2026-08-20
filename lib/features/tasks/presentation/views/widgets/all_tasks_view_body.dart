import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/helpers/build_filter_tasks_modal_sheet.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/helpers/date_time_pickers.dart';
import 'package:tasky/core/helpers/resolve_empty_message.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_error_widget.dart';
import 'package:tasky/core/widgets/custom_sliver_app_bar.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/tasks_section.dart';
import 'package:tasky/core/widgets/theme_mode_toggle.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/all_tasks_cubit/all_tasks_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/active_filters_bar.dart';

class AllTasksViewBody extends StatefulWidget {
  const AllTasksViewBody({super.key});

  @override
  State<AllTasksViewBody> createState() => _AllTasksViewBodyState();
}

class _AllTasksViewBodyState extends State<AllTasksViewBody> {
  final Map<int, Set<int>> _tabCategoryFilters = {0: {}, 1: {}, 2: {}};
  final Map<int, bool> _tabHighPriorityFilters = {0: false, 1: false, 2: false};
  final Map<int, bool> _tabHasAttachmentsFilters = {
    0: false,
    1: false,
    2: false,
  };
  final Map<int, bool> _tabHasSubtasksFilters = {0: false, 1: false, 2: false};
  final Map<int, bool> _tabHasRemindersFilters = {0: false, 1: false, 2: false};
  final Map<int, TaskSortOption> _tabSortFilters = {
    0: TaskSortOption.newestFirst,
    1: TaskSortOption.newestFirst,
    2: TaskSortOption.newestFirst,
  };
  final Set<TaskModel> selectedTasks = {};
  String searchQuery = '';
  late final TextEditingController _searchController;
  int _selectedTabIndex = 0;

  Set<int> get _currentCategoryIds =>
      _tabCategoryFilters[_selectedTabIndex] ?? {};
  bool get _currentHighPriorityOnly =>
      _tabHighPriorityFilters[_selectedTabIndex] ?? false;
  bool get _currentHasAttachments =>
      _tabHasAttachmentsFilters[_selectedTabIndex] ?? false;
  bool get _currentHasSubtasks =>
      _tabHasSubtasksFilters[_selectedTabIndex] ?? false;
  bool get _currentHasReminders =>
      _tabHasRemindersFilters[_selectedTabIndex] ?? false;
  TaskSortOption get _currentSortOption =>
      _tabSortFilters[_selectedTabIndex] ?? TaskSortOption.newestFirst;
  bool get isSelectionMode => selectedTasks.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();

    _searchController.addListener(() {
      setState(() {
        searchQuery = _searchController.text.trim().toLowerCase();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchTasksForCurrentTab();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelectAll(List<TaskModel> visibleTasks) {
    setState(() {
      if (visibleTasks.every((task) => selectedTasks.contains(task))) {
        selectedTasks.removeAll(visibleTasks);
      } else {
        selectedTasks.addAll(visibleTasks);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      selectedTasks.clear();
    });
  }

  void _toggleTaskSelection(TaskModel task) {
    HapticFeedback.vibrate();
    setState(() {
      if (selectedTasks.contains(task)) {
        selectedTasks.remove(task);
      } else {
        selectedTasks.add(task);
      }
    });
  }

  Future<TaskMenuAction?> _showRescheduleBottomSheet() async {
    return showModalBottomSheet<TaskMenuAction>(
      context: context,
      useSafeArea: true,
      backgroundColor: context.color.surface,
      builder: (modalContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                leading: Icon(
                  Icons.calendar_today,
                  color: context.color.iconPrimary,
                ),
                title: Text(
                  'general.reschedule_today'.tr(),
                  style: TextStyle(color: context.color.textPrimary),
                ),
                onTap: () => Navigator.pop(
                  modalContext,
                  TaskMenuAction.rescheduleToday,
                ), // Pass action back directly
              ),
              ListTile(
                leading: Icon(
                  Icons.wb_twilight,
                  color: context.color.iconPrimary,
                ),
                title: Text(
                  'general.reschedule_tomorrow'.tr(),
                  style: TextStyle(color: context.color.textPrimary),
                ),
                onTap: () => Navigator.pop(
                  modalContext,
                  TaskMenuAction.rescheduleTomorrow,
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: context.color.iconPrimary,
                ),
                title: Text(
                  'general.reschedule_custom'.tr(),
                  style: TextStyle(color: context.color.textPrimary),
                ),
                onTap: () => Navigator.pop(
                  modalContext,
                  TaskMenuAction.rescheduleCustom,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBatchAction(TaskMenuAction action) async {
    final cubit = context.read<AllTasksCubit>();
    final taskList = selectedTasks.toList();
    final now = DateTime.now().toUtc();

    switch (action) {
      case TaskMenuAction.toggleComplete:
        final message = taskList.first.isCompleted
            ? 'messages.tasks_reopened'.tr()
            : 'messages.tasks_completed'.tr();

        await Future.wait(taskList.map((task) => cubit.toggleComplete(task)));

        _clearSelection();

        if (mounted) {
          buildSnackbar(context, message);
        }

        break;

      case TaskMenuAction.duplicate:
        final singleTask = taskList.first;

        await cubit.duplicateTask(singleTask);

        _clearSelection();

        if (mounted) {
          buildSnackbar(context, 'messages.task_duplicated_success'.tr());
        }

        break;

      case TaskMenuAction.moveToTrash:
        await Future.wait(
          taskList.map(
            (task) => cubit.updateTaskTrashStatus(task: task, isTrashed: true),
          ),
        );

        _clearSelection();

        if (mounted) {
          buildSnackbar(context, 'messages.tasks_moved_to_trash'.tr());
        }

        break;

      case TaskMenuAction.restore:
        await Future.wait(
          taskList.map(
            (task) => cubit.updateTaskTrashStatus(task: task, isTrashed: false),
          ),
        );

        _clearSelection();

        if (mounted) {
          buildSnackbar(context, 'messages.tasks_restored'.tr());
        }

        break;

      case TaskMenuAction.deletePermanently:
        final result = await buildConfirmationDialog(
          context: context,

          title: 'confirmDialog.delete_multiple_tasks_title'.tr(),

          content: 'confirmDialog.delete_multiple_tasks_confirm'.tr(),

          cancelText: 'general.cancel'.tr(),

          confirmText: 'general.delete'.tr(),
        );

        if (result == true) {
          await Future.wait(
            taskList.map((task) => cubit.deleteTask(task.isarId)),
          );

          _clearSelection();

          if (mounted) {
            buildSnackbar(context, 'messages.tasks_deleted'.tr());
          }
        }

        break;

      case TaskMenuAction.togglePriority:
        break;

      case TaskMenuAction.rescheduleToday:
        if (taskList.isEmpty) return;
        final task = taskList.first;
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
        _clearSelection();
        if (mounted) {
          buildSnackbar(context, 'messages.rescheduled_to_today'.tr());
        }
        break;

      case TaskMenuAction.rescheduleTomorrow:
        if (taskList.isEmpty) return;
        final task = taskList.first;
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
        _clearSelection();
        if (mounted) {
          buildSnackbar(context, 'messages.rescheduled_to_tomorrow'.tr());
        }
        break;

      case TaskMenuAction.rescheduleCustom:
        if (taskList.isEmpty || !mounted) return;
        final task = taskList.first;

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
          _clearSelection();
          if (mounted) buildSnackbar(context, 'messages.task_rescheduled'.tr());
        }
        break;
    }
  }

  String _getSearchHintText() {
    switch (_selectedTabIndex) {
      case 0:
        return 'fields.search_active'.tr();
      case 1:
        return 'fields.search_completed'.tr();
      case 2:
        return 'fields.search_trashed'.tr();
      default:
        return 'fields.search_tasks'.tr();
    }
  }

  void _fetchTasksForCurrentTab() {
    final isTrashTab = _selectedTabIndex == 2;

    final isActiveTab = _selectedTabIndex == 0;

    context.read<AllTasksCubit>().getTasks(
      isCompleted: isTrashTab ? null : !isActiveTab,
      isHighPriority: _currentHighPriorityOnly ? true : null,
      hasAttachments: _currentHasAttachments ? true : null,
      hasSubtasks: _currentHasSubtasks ? true : null,
      hasReminders: _currentHasReminders ? true : null,
      categoryIds: _currentCategoryIds.isNotEmpty
          ? _currentCategoryIds.toList()
          : null,
      isTrashed: isTrashTab,
      sortOption: _currentSortOption,
    );
  }

  void _setFilters({
    required Set<int> ids,
    required bool highPriority,
    required bool hasAttachments,
    required bool hasSubtasks,
    required bool hasReminders,
    required TaskSortOption sortOption,
  }) {
    setState(() {
      _tabCategoryFilters[_selectedTabIndex] = Set.from(ids);
      _tabHighPriorityFilters[_selectedTabIndex] = highPriority;
      _tabHasAttachmentsFilters[_selectedTabIndex] = hasAttachments;
      _tabHasSubtasksFilters[_selectedTabIndex] = hasSubtasks;
      _tabHasRemindersFilters[_selectedTabIndex] = hasReminders;
      _tabSortFilters[_selectedTabIndex] = sortOption;
    });
    _fetchTasksForCurrentTab();
  }

  Widget _buildAppBarContent(List<TaskModel> visibleTasks) {
    if (isSelectionMode) {
      final bool isTrashTab = _selectedTabIndex == 2;
      final bool isOnlyOneSelected = selectedTasks.length == 1;
      final bool isAllSelected =
          visibleTasks.isNotEmpty &&
          visibleTasks.every((task) => selectedTasks.contains(task));

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.close, color: context.color.textPrimary),
              onPressed: _clearSelection,
            ),
            const SizedBox(width: 8),
            Text(
              '${selectedTasks.length}',
              style: TextStyle(
                color: context.color.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            if (visibleTasks.length > 1)
              IconButton(
                icon: Icon(
                  isAllSelected ? Icons.library_add_check : Icons.crop_din,
                ),
                tooltip: isAllSelected
                    ? 'general.deselect_all'.tr()
                    : 'general.select_all'.tr(),
                onPressed: () => _toggleSelectAll(visibleTasks),
              ),
            if (isTrashTab) ...[
              IconButton(
                icon: Icon(
                  Icons.restore_rounded,
                  color: context.color.iconPrimary,
                ),
                onPressed: () => _handleBatchAction(TaskMenuAction.restore),
              ),
              IconButton(
                icon: Icon(Icons.delete_forever, color: context.color.error),
                onPressed: () =>
                    _handleBatchAction(TaskMenuAction.deletePermanently),
              ),
            ] else ...[
              if (isOnlyOneSelected)
                IconButton(
                  icon: Icon(
                    Icons.calendar_month,
                    color: context.color.iconPrimary,
                  ),
                  tooltip: 'general.reschedule_task'.tr(),
                  onPressed: () async {
                    final selectedAction = await _showRescheduleBottomSheet();
                    if (selectedAction != null && mounted) {
                      if (selectedAction == TaskMenuAction.rescheduleCustom) {
                        await Future.delayed(const Duration(milliseconds: 200));
                      }

                      if (mounted) {
                        _handleBatchAction(selectedAction);
                      }
                    }
                  },
                ),
              IconButton(
                icon: Icon(
                  selectedTasks.every((t) => t.isCompleted)
                      ? Icons.radio_button_unchecked
                      : Icons.task_alt,
                  color: context.color.iconPrimary,
                ),
                onPressed: () =>
                    _handleBatchAction(TaskMenuAction.toggleComplete),
              ),
              if (isOnlyOneSelected)
                IconButton(
                  icon: Icon(Icons.copy, color: context.color.iconPrimary),
                  onPressed: () => _handleBatchAction(TaskMenuAction.duplicate),
                ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: context.color.error),
                onPressed: () => _handleBatchAction(TaskMenuAction.moveToTrash),
              ),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 40),
          Expanded(
            child: Center(
              child: Text(
                "labels.all_tasks".tr(),
                style: TextStyle(
                  color: context.color.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const ThemeModeToggle(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: BlocBuilder<AllTasksCubit, AllTasksState>(
        builder: (context, state) {
          if (state is AllTasksSuccess) {
            final filteredBySearch = state.tasks.where((t) {
              if (searchQuery.isEmpty) return true;

              return t.title.toLowerCase().contains(searchQuery) ||
                  (t.description?.toLowerCase().contains(searchQuery) ?? false);
            }).toList();

            final highPriorityTasks = filteredBySearch
                .where((task) => task.isHighPriority)
                .toList();

            final regularTasks = filteredBySearch
                .where((task) => !task.isHighPriority)
                .toList();

            final message = resolveEmptyMessage(
              context: context,
              result: filteredBySearch,
              searchQuery: searchQuery,
              hasFilters:
                  _currentCategoryIds.isNotEmpty || _currentHighPriorityOnly,
              selectedTabIndex: _selectedTabIndex,
            );

            final currentViewType = _selectedTabIndex == 2
                ? TaskViewType.trash
                : (_selectedTabIndex == 1
                      ? TaskViewType.completed
                      : TaskViewType.allTasks);

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 4)),
                CustomSliverAppBar(
                  pinned: true,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(
                      key: ValueKey<bool>(isSelectionMode),
                      child: _buildAppBarContent(filteredBySearch),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: kHorizontalPadding,
                    ),
                    child: CustomTextFormField(
                      keyboardType: TextInputType.text,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: InkWell(
                        splashFactory: NoSplash.splashFactory,
                        overlayColor: WidgetStateProperty.all(
                          Colors.transparent,
                        ),
                        onTap: () {
                          buildFilterTasksModalSheet(
                            context: context,
                            selectedCategoryIds: _currentCategoryIds,
                            showHighPriorityOnly: _currentHighPriorityOnly,
                            hasAttachments: _currentHasAttachments,
                            hasSubtasks: _currentHasSubtasks,
                            hasReminders: _currentHasReminders,
                            currentSortOption: _currentSortOption,
                            onApplyFilters:
                                (
                                  categoryIds,
                                  highPriority,
                                  hasAttachments,
                                  hasSubtasks,
                                  hasReminders,
                                  sortOption,
                                ) {
                                  _setFilters(
                                    ids: categoryIds,
                                    highPriority: highPriority,
                                    hasAttachments: hasAttachments,
                                    hasSubtasks: hasSubtasks,
                                    hasReminders: hasReminders,
                                    sortOption: sortOption,
                                  );
                                },
                          );
                        },
                        child: Icon(
                          Icons.filter_list_alt,
                          color: context.color.iconSecondary,
                        ),
                      ),
                      controller: _searchController,
                      isSearchField: true,
                      hintText: _getSearchHintText(),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ActiveFiltersBar(
                    currentCategoryIds: _currentCategoryIds,
                    currentHighPriorityOnly: _currentHighPriorityOnly,
                    currentHasAttachments: _currentHasAttachments,
                    currentHasSubtasks: _currentHasSubtasks,
                    currentHasReminders: _currentHasReminders,
                    currentSortOption: _currentSortOption,
                    predefinedCategories: predefinedCategories,
                    onFiltersChanged:
                        (
                          updatedIds,
                          highPriority,
                          hasAttachments,
                          hasSubtasks,
                          hasReminders,
                          sortOption,
                        ) {
                          _setFilters(
                            ids: updatedIds,
                            highPriority: highPriority,
                            hasAttachments: hasAttachments,
                            hasSubtasks: hasSubtasks,
                            hasReminders: hasReminders,
                            sortOption: sortOption,
                          );
                        },
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverAppBar(
                  pinned: true,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  toolbarHeight: 48,
                  automaticallyImplyLeading: false,
                  backgroundColor: context.color.background,
                  surfaceTintColor: Colors.transparent,
                  titleSpacing: 0,
                  title: TabBar(
                    splashFactory: NoSplash.splashFactory,
                    padding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                    labelColor: context.color.primary,
                    unselectedLabelColor: context.color.textPrimary.withValues(
                      alpha: 0.7,
                    ),
                    indicatorColor: context.color.primary,
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: const TextStyle(fontSize: 14),
                    onTap: (index) {
                      setState(() {
                        _selectedTabIndex = index;
                        _searchController.clear();
                        searchQuery = '';
                        selectedTasks.clear();
                      });
                      _fetchTasksForCurrentTab();
                    },
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(
                        text: _selectedTabIndex == 0
                            ? '${'tabs.active'.tr()} (${state.tasks.length})'
                            : 'tabs.active'.tr(),
                      ),
                      Tab(
                        text: _selectedTabIndex == 1
                            ? '${'tabs.completed'.tr()} (${state.tasks.length})'
                            : 'tabs.completed'.tr(),
                      ),
                      Tab(
                        text: _selectedTabIndex == 2
                            ? '${'tabs.trash'.tr()} (${state.tasks.length})'
                            : 'tabs.trash'.tr(),
                      ),
                    ],
                  ),
                ),
                if ((_selectedTabIndex == 1 || _selectedTabIndex == 2) &&
                    state.tasks.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: kHorizontalPadding,
                        right: kHorizontalPadding,
                        top: 8,
                      ),
                      child: Text(
                        _selectedTabIndex == 1
                            ? 'tabs.completed_instruction'.tr()
                            : 'tabs.trash_instruction'.tr(),
                        style: TextStyle(
                          color: context.color.textHint,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                if (highPriorityTasks.isNotEmpty)
                  TasksSection(
                    viewType: currentViewType,
                    taskType: TaskType.highPriority,
                    tasks: highPriorityTasks,
                    selectedTasks: selectedTasks.toList(),
                    isSelectionMode: isSelectionMode,
                    onToggleSelection: _toggleTaskSelection,
                  ),
                if (regularTasks.isNotEmpty)
                  TasksSection(
                    viewType: currentViewType,
                    taskType: TaskType.regular,
                    tasks: regularTasks,
                    selectedTasks: selectedTasks.toList(),
                    isSelectionMode: isSelectionMode,
                    onToggleSelection: _toggleTaskSelection,
                  ),
                if (message.isNotEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: CustomErrorWidget(text: message),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 65)),
              ],
            );
          } else if (state is AllTasksError) {
            return CustomErrorWidget(text: state.message);
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
