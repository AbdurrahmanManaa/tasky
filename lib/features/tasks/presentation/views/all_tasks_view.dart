import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/features/tasks/presentation/view_model/all_tasks_cubit/all_tasks_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/all_tasks_view_body.dart';

class AllTasksView extends StatelessWidget {
  const AllTasksView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<AllTasksCubit>(),
      child: const SafeArea(child: AllTasksViewBody()),
    );
  }
}
