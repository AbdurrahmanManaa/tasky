import 'package:flutter/material.dart';
import 'package:tasky/features/home/views/dashboard_view.dart';
import 'package:tasky/features/settings/presentation/views/settings_view.dart';
import 'package:tasky/features/tasks/presentation/views/all_tasks_view.dart';
import 'package:tasky/features/tasks/presentation/views/task_statistics_view.dart';

class MainViewBody extends StatelessWidget {
  const MainViewBody({super.key, required int currentView})
    : _currentView = currentView;

  final int _currentView;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _currentView,
      children: const [
        DashboardView(),
        AllTasksView(),
        TaskStatisticsView(),
        SettingsView(),
      ],
    );
  }
}
