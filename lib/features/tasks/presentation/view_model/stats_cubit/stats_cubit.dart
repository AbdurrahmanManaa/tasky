import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

part 'stats_state.dart';

class StatsCubit extends Cubit<StatsState> {
  final IsarService _isarService;
  final SessionCubit _sessionCubit;

  final _filterSubject = BehaviorSubject<StatsFilter>.seeded(
    StatsFilter.thisWeek,
  );
  StreamSubscription? _subscription;

  StatsCubit(this._isarService, this._sessionCubit) : super(StatsInitial()) {
    _initDataPipeline();
  }

  void changeFilter(StatsFilter filter) {
    _filterSubject.add(filter);
  }

  void _initDataPipeline() {
    final user = _sessionCubit.currentUser;
    if (user == null) {
      emit(const StatsError('No active user session found.'));
      return;
    }

    _subscription = _filterSubject
        .switchMap((filter) {
          final now = DateTime.now().toUtc();
          late DateTime sinceDate;

          switch (filter) {
            case StatsFilter.today:
              sinceDate = DateTime(now.year, now.month, now.day);
              break;
            case StatsFilter.thisWeek:
              sinceDate = now.subtract(Duration(days: now.weekday - 1));
              break;
            case StatsFilter.thisMonth:
              sinceDate = DateTime(now.year, now.month, 1);
              break;
            case StatsFilter.allTime:
              sinceDate = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
              break;
          }

          return _isarService
              .watchTasksForStats(user.id, sinceDate)
              .map((tasks) => _processMetrics(tasks, filter));
        })
        .listen(
          (loadedState) => emit(loadedState),
          onError: (error) => emit(StatsError(error.toString())),
        );
  }

  StatsState _processMetrics(List<TaskModel> tasks, StatsFilter filter) {
    int completed = 0;
    int trashed = 0;
    int overdue = 0;

    int highPriority = 0;
    int normalPriority = 0;

    for (var task in tasks) {
      if (task.isTrashed) {
        trashed++;
      } else if (task.isCompleted) {
        completed++;
      } else if (task.isOverdue) {
        overdue++;
      }

      if (!task.isTrashed) {
        if (task.isHighPriority) {
          highPriority++;
        } else {
          normalPriority++;
        }
      }
    }

    return StatsLoaded(
      selectedFilter: filter,
      completedCount: completed,
      trashedCount: trashed,
      overdueCount: overdue,
      highPriorityCount: highPriority,
      normalPriorityCount: normalPriority,
    );
  }

  @override
  Future<void> close() {
    _filterSubject.close();
    _subscription?.cancel();
    return super.close();
  }
}
