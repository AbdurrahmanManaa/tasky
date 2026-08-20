import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/data/repos/task_repo.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final TaskRepo taskRepo;
  final SessionCubit sessionCubit;
  StreamSubscription<List<TaskModel>>? _subscription;
  Timer? _overdueHeartbeatTimer;

  DashboardCubit(this.taskRepo, this.sessionCubit) : super(DashboardInitial()) {
    initDashboardMonitoring();
  }

  void initDashboardMonitoring() {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    _subscription?.cancel();
    _overdueHeartbeatTimer?.cancel();

    _overdueHeartbeatTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      initDashboardMonitoring();
    });

    final result = taskRepo.watchTasks(user.id, isTrashed: false);

    result.fold((failure) => emit(DashboardError(failure.message)), (stream) {
      _subscription = stream.listen((allTasks) {
        final activeItems = allTasks.where((t) => !t.isCompleted).toList();

        final highPriority = activeItems
            .where((t) => t.isHighPriority)
            .take(4)
            .toList();

        final normalPriority = activeItems
            .where((t) => !t.isHighPriority)
            .take(6)
            .toList();

        final totalCount = allTasks.length;
        final completedCount = allTasks.where((t) => t.isCompleted).length;
        final percentage = totalCount == 0
            ? 0.0
            : (completedCount / totalCount);

        emit(
          DashboardSuccess(
            highPriorityTasks: highPriority,
            normalPriorityTasks: normalPriority,
            completionPercentage: percentage,
            totalTasksCount: totalCount,
            completedTasksCount: completedCount,
          ),
        );
      }, onError: (e) => emit(DashboardError(e.toString())));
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

    result.fold((failure) => emit(DashboardError(failure.message)), (_) async {
      await NotificationService().cancelTaskNotification(task);

      if (reminderAt != null) {
        await NotificationService().scheduleTaskNotification(updatedTask);
      }
    });
  }

  Future<void> togglePriority(TaskModel task) async {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    final updatedTask = task.copyWith(
      isHighPriority: !task.isHighPriority,
      isSynced: false,
      updatedAt: DateTime.now().toUtc(),
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    if (result.isLeft()) {
      result.leftMap((f) => emit(DashboardError(f.message)));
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
    result.fold((f) => emit(DashboardError(f.message)), (_) async {
      if (isTrashed) {
        await NotificationService().cancelTaskNotification(updatedTask);
      }
    });
  }

  Future<void> deleteTask(int isarId) async {
    final result = await taskRepo.deleteTask(isarId);
    if (result.isLeft()) {
      result.leftMap((f) => emit(DashboardError(f.message)));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    _overdueHeartbeatTimer?.cancel();
    return super.close();
  }
}
