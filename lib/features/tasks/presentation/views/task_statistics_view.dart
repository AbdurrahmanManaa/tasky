import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/features/tasks/presentation/view_model/stats_cubit/stats_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_statistics_view_body.dart';

class TaskStatisticsView extends StatelessWidget {
  const TaskStatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StatsCubit>(
      create: (context) => getIt<StatsCubit>(),
      child: const SafeArea(child: TaskStatisticsViewBody()),
    );
  }
}
