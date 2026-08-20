import 'package:flutter/material.dart';
import 'package:tasky/features/settings/presentation/views/widgets/settings_view_body.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: SettingsViewBody());
  }
}
