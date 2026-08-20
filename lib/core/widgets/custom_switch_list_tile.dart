import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomSwitchListTile extends StatelessWidget {
  const CustomSwitchListTile({
    super.key,
    required this.title,
    required this.onSwitched,
    required this.isSwitched,
    this.leading,
  });
  final String title;
  final Widget? leading;
  final ValueChanged<bool> onSwitched;
  final bool isSwitched;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: const VisualDensity(
        horizontal: VisualDensity.minimumDensity,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: context.color.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w400,
        ),
      ),
      trailing: Switch(
        thumbColor: WidgetStatePropertyAll(context.color.textPrimary),
        activeThumbColor: context.color.activeTrack,
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return context.color.activeTrack;
          }
          return context.color.inactiveTrack;
        }),
        value: isSwitched,
        onChanged: onSwitched,
      ),
      leading: leading,
    );
  }
}
