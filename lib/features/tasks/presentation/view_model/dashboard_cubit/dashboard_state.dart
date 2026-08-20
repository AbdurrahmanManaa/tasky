part of 'dashboard_cubit.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {}

final class DashboardSuccess extends DashboardState {
  final List<TaskModel> highPriorityTasks;
  final List<TaskModel> normalPriorityTasks;
  final double completionPercentage;
  final int totalTasksCount;
  final int completedTasksCount;

  const DashboardSuccess({
    required this.highPriorityTasks,
    required this.normalPriorityTasks,
    required this.completionPercentage,
    required this.totalTasksCount,
    required this.completedTasksCount,
  });

  @override
  List<Object?> get props => [
    highPriorityTasks,
    normalPriorityTasks,
    completionPercentage,
    totalTasksCount,
    completedTasksCount,
  ];
}

final class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
