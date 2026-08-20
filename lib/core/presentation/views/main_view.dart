import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/custom_speed_dial.dart';
import 'package:tasky/core/widgets/custom_navigation_bar.dart';
import 'package:tasky/core/widgets/root_will_pop_scope.dart';
import 'package:tasky/core/presentation/views/widgets/main_view_body.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  static const String routeName = '/main';

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _currentView = 0;

  @override
  Widget build(BuildContext context) {
    return RootWillPopScope(
      child: Scaffold(
        floatingActionButton: _currentView == 3 || _currentView == 2
            ? null
            : const CustomSpeedDial(),
        bottomNavigationBar: CustomNavigationBar(
          currentIndex: _currentView,
          onTap: (value) => setState(() => _currentView = value),
        ),
        body: MainViewBody(currentView: _currentView),
      ),
    );
  }
}
