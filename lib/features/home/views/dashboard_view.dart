import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/features/home/views/widgets/dashboard_view_body.dart';
import 'package:tasky/features/tasks/presentation/view_model/dashboard_cubit/dashboard_cubit.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DashboardCubit>(),
      child: const SafeArea(child: DashboardViewBody()),
    );
  }
}
