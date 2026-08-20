import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/enums/task_enums.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/services/home_widget_service.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/data/repos/task_repo.dart';

part 'all_tasks_state.dart';

class AllTasksCubit extends Cubit<AllTasksState> {
  final TaskRepo taskRepo;
  final SessionCubit sessionCubit;
  StreamSubscription<List<TaskModel>>? _subscription;
  Timer? _overdueHeartbeatTimer;

  bool? _isCompleted;
  bool? _isHighPriority;
  bool? _hasAttachments;
  bool? _hasSubtasks;
  bool? _hasReminders;
  List<int>? _categoryIds;
  bool _isTrashed = false;
  TaskSortOption _sortOption = TaskSortOption.newestFirst;

  AllTasksCubit(this.taskRepo, this.sessionCubit) : super(AllTasksInitial());

  void getTasks({
    bool? isCompleted,
    bool? isHighPriority,
    bool? hasAttachments,
    bool? hasSubtasks,
    bool? hasReminders,
    List<int>? categoryIds,
    required bool isTrashed,
    required TaskSortOption sortOption,
  }) {
    _isCompleted = isCompleted;
    _isHighPriority = isHighPriority;
    _hasAttachments = hasAttachments;
    _hasSubtasks = hasSubtasks;
    _hasReminders = hasReminders;
    _categoryIds = categoryIds;
    _sortOption = sortOption;

    if (_isTrashed != isTrashed || _subscription == null) {
      _isTrashed = isTrashed;
      _startStreamMonitoring();
    } else {
      _startStreamMonitoring();
    }
  }

  void _startStreamMonitoring() {
    final user = sessionCubit.currentUser;
    if (user == null) {
      emit(const AllTasksError("User session not found"));
      return;
    }

    _subscription?.cancel();
    _overdueHeartbeatTimer?.cancel();

    _overdueHeartbeatTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _startStreamMonitoring();
    });

    final result = taskRepo.watchTasks(user.id, isTrashed: _isTrashed);

    result.fold((failure) => emit(AllTasksError(failure.message)), (stream) {
      _subscription = stream.listen((rawTasks) async {
        final filteredTasks = rawTasks.where((task) {
          if (_isCompleted != null && task.isCompleted != _isCompleted) {
            return false;
          }
          if (_isHighPriority != null &&
              task.isHighPriority != _isHighPriority) {
            return false;
          }
          if (_hasAttachments != null && _hasAttachments!) {
            if (task.attachments.isEmpty) return false;
          }
          if (_hasSubtasks != null && _hasSubtasks!) {
            if (task.subtasks.isEmpty) return false;
          }
          if (_hasReminders != null && _hasReminders!) {
            if (task.reminderAt == null) return false;
          }
          if (_categoryIds != null && _categoryIds!.isNotEmpty) {
            final hasMatchingCategory = task.categoryIsarIds.any(
              (id) => _categoryIds!.contains(id),
            );
            if (!hasMatchingCategory) return false;
          }
          return true;
        }).toList();

        switch (_sortOption) {
          case TaskSortOption.newestFirst:
            filteredTasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            break;
          case TaskSortOption.oldestFirst:
            filteredTasks.sort((a, b) => a.createdAt.compareTo(b.createdAt));
            break;
          case TaskSortOption.recentlyUpdated:
            filteredTasks.sort((a, b) {
              final dateA = a.updatedAt;
              final dateB = b.updatedAt;
              return dateB.compareTo(dateA);
            });
            break;
        }

        emit(AllTasksSuccess(filteredTasks));

        final widgetTasks = rawTasks
            .where((t) => !t.isCompleted && !t.isTrashed)
            .map((t) => t.title)
            .toList();

        await updateTaskWidget(widgetTasks);
      }, onError: (e) => emit(AllTasksError(e.toString())));
    });
  }

  Future<void> updateTaskDates({
    required TaskModel task,
    required DateTime? dueAt,
    required DateTime? reminderAt,
  }) async {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    final updatedTask = task.copyWith(
      dueAt: dueAt,
      reminderAt: reminderAt,
      updatedAt: DateTime.now().toUtc(),
      isSynced: false,
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    result.fold((f) => emit(AllTasksError(f.message)), (savedTask) async {
      final notificationService = NotificationService();
      await notificationService.cancelTaskNotification(task);
      if (!savedTask.isCompleted &&
          !savedTask.isTrashed &&
          savedTask.reminderAt != null) {
        await notificationService.scheduleTaskNotification(savedTask);
      }
    });
  }

  Future<void> toggleComplete(TaskModel task) async {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now().toUtc(),
      isSynced: false,
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    result.fold((f) => emit(AllTasksError(f.message)), (savedTask) async {
      if (updatedTask.isCompleted) {
        await NotificationService().cancelTaskNotification(savedTask);
      }
    });
  }

  Future<void> duplicateTask(TaskModel original) async {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    final clone = original.duplicate();

    final result = await taskRepo.saveTask(clone, user.id);
    if (result.isLeft()) {
      result.leftMap((f) => emit(AllTasksError(f.message)));
    }
  }

  Future<void> updateTaskTrashStatus({
    required TaskModel task,
    required bool isTrashed,
  }) async {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    final updatedTask = task.copyWith(
      isTrashed: isTrashed,
      updatedAt: DateTime.now().toUtc(),
      isSynced: false,
      trashedAt: isTrashed ? DateTime.now().toUtc() : null,
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    result.fold((f) => emit(AllTasksError(f.message)), (savedTask) async {
      if (isTrashed) {
        await NotificationService().cancelTaskNotification(savedTask);
      }
    });
  }

  Future<void> deleteTask(int isarId) async {
    final result = await taskRepo.deleteTask(isarId);
    if (result.isLeft()) {
      result.leftMap((f) => emit(AllTasksError(f.message)));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _overdueHeartbeatTimer?.cancel();
    return super.close();
  }
}
