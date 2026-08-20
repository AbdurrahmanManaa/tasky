part of 'all_tasks_cubit.dart';

sealed class AllTasksState extends Equatable {
  const AllTasksState();

  @override
  List<Object?> get props => [];
}

final class AllTasksInitial extends AllTasksState {}

final class AllTasksSuccess extends AllTasksState {
  final List<TaskModel> tasks;

  const AllTasksSuccess(this.tasks);

  @override
  List<Object?> get props => [tasks];
}

final class AllTasksError extends AllTasksState {
  final String message;

  const AllTasksError(this.message);

  @override
  List<Object?> get props => [message];
}
