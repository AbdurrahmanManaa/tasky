import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar_community/isar.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/data/repos/task_repo.dart';

part 'task_form_state.dart';

class TaskFormCubit extends Cubit<TaskFormState> {
  final TaskRepo taskRepo;
  final SessionCubit sessionCubit;

  bool _isFormModified = false;
  bool get isFormModified => _isFormModified;

  TaskFormCubit(this.taskRepo, this.sessionCubit) : super(TaskFormInitial());

  void updateModificationStatus(bool modified) {
    if (_isFormModified != modified) {
      _isFormModified = modified;
      emit(TaskFormModifiedStatus(isModified: modified));
    }
  }

  Future<void> saveTask(
    TaskModel task, {
    required bool notificationsEnabled,
  }) async {
    final user = sessionCubit.currentUser;
    if (user == null) {
      emit(const TaskFormError("User not authenticated"));
      return;
    }

    final bool isUpdate = task.isarId != Isar.autoIncrement && task.isarId != 0;

    final result = await taskRepo.saveTask(task, user.id);

    await result.fold((failure) async => emit(TaskFormError(failure.message)), (
      savedTask,
    ) async {
      if (notificationsEnabled &&
          task.reminderAt != null &&
          !task.isCompleted &&
          !task.isTrashed) {
        try {
          await NotificationService().scheduleTaskNotification(savedTask);
        } catch (e) {
          log("Non-blocking notification scheduling error: $e");
        }
      } else if (isUpdate || savedTask.isCompleted || savedTask.isTrashed) {
        await NotificationService().cancelTaskNotification(savedTask);
      }

      _isFormModified = false;

      emit(
        TaskFormActionSuccess(
          messageKey: isUpdate
              ? "messages.task_updated_success"
              : "messages.task_added_success",
        ),
      );
    });
  }

  Future<void> toggleComplete(TaskModel task) async {
    final user = sessionCubit.currentUser;
    if (user == null) {
      return emit(const TaskFormError("User not authenticated"));
    }

    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      isSynced: false,
      updatedAt: DateTime.now().toUtc(),
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    await result.fold((failure) async => emit(TaskFormError(failure.message)), (
      savedTask,
    ) async {
      if (updatedTask.isCompleted) {
        await NotificationService().cancelTaskNotification(savedTask);
      } else if (savedTask.reminderAt != null && !savedTask.isTrashed) {
        try {
          await NotificationService().scheduleTaskNotification(savedTask);
        } catch (e) {
          log("Non-blocking notification scheduling error: $e");
        }
      }
      _isFormModified = false;
      emit(
        TaskFormActionSuccess(
          messageKey: !task.isCompleted
              ? "messages.task_completed"
              : "messages.task_reopened",
        ),
      );
    });
  }

  Future<void> togglePriority(TaskModel task) async {
    final user = sessionCubit.currentUser;
    if (user == null) {
      return emit(const TaskFormError("User not authenticated"));
    }

    final updatedTask = task.copyWith(
      isHighPriority: !task.isHighPriority,
      isSynced: false,
      updatedAt: DateTime.now().toUtc(),
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    result.fold((failure) => emit(TaskFormError(failure.message)), (savedTask) {
      _isFormModified = false;
      emit(const TaskFormActionSuccess());
    });
  }

  Future<void> duplicateTask(TaskModel originalTask) async {
    final user = sessionCubit.currentUser;
    if (user == null) {
      return emit(const TaskFormError("User not authenticated"));
    }

    try {
      final duplicatedTask = originalTask.duplicate();
      final result = await taskRepo.saveTask(duplicatedTask, user.id);

      result.fold((failure) => emit(TaskFormError(failure.message)), (
        savedTask,
      ) {
        _isFormModified = false;
        emit(
          const TaskFormActionSuccess(
            messageKey: "messages.task_duplicated_success",
          ),
        );
      });
    } catch (e) {
      emit(TaskFormError(e.toString()));
    }
  }

  Future<void> updateTaskTrashStatus({
    required TaskModel task,
    required bool isTrashed,
  }) async {
    final user = sessionCubit.currentUser;
    if (user == null) {
      return emit(const TaskFormError("User not authenticated"));
    }

    final updatedTask = task.copyWith(
      isTrashed: isTrashed,
      isSynced: false,
      updatedAt: DateTime.now().toUtc(),
      trashedAt: isTrashed ? DateTime.now().toUtc() : null,
    );

    final result = await taskRepo.saveTask(updatedTask, user.id);
    await result.fold((failure) async => emit(TaskFormError(failure.message)), (
      savedTask,
    ) async {
      if (isTrashed) {
        await NotificationService().cancelTaskNotification(savedTask);
      } else if (savedTask.reminderAt != null && !savedTask.isCompleted) {
        try {
          await NotificationService().scheduleTaskNotification(savedTask);
        } catch (e) {
          log("Non-blocking notification scheduling error: $e");
        }
      }
      _isFormModified = false;
      emit(
        TaskFormActionSuccess(
          messageKey: isTrashed
              ? "messages.task_moved_to_trash"
              : "messages.task_restored",
        ),
      );
    });
  }

  Future<void> deleteTask(int id) async {
    final result = await taskRepo.deleteTask(id);
    result.fold((failure) => emit(TaskFormError(failure.message)), (_) {
      _isFormModified = false;
      emit(const TaskFormActionSuccess(messageKey: "messages.task_deleted"));
    });
  }
}
