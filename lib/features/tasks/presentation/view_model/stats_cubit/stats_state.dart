part of 'stats_cubit.dart';

enum StatsFilter { today, thisWeek, thisMonth, allTime }

abstract class StatsState extends Equatable {
  const StatsState();

  @override
  List<Object?> get props => [];
}

class StatsInitial extends StatsState {}

class StatsLoaded extends StatsState {
  final StatsFilter selectedFilter;
  final int completedCount;
  final int trashedCount;
  final int overdueCount;

  final int highPriorityCount;
  final int normalPriorityCount;

  const StatsLoaded({
    required this.selectedFilter,
    required this.completedCount,
    required this.trashedCount,
    required this.overdueCount,
    required this.highPriorityCount,
    required this.normalPriorityCount,
  });

  double get total => (completedCount + trashedCount + overdueCount).toDouble();

  @override
  List<Object?> get props => [
    selectedFilter,
    completedCount,
    trashedCount,
    overdueCount,
    highPriorityCount,
    normalPriorityCount,
  ];
}

class StatsError extends StatsState {
  final String message;
  const StatsError(this.message);

  @override
  List<Object?> get props => [message];
}
