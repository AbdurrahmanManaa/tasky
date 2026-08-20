import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final List<Widget> destinations = [
      NavigationDestination(
        icon: Icon(
          Icons.home_outlined,
          color: context.color.textSecondary,
          size: 28,
        ),
        selectedIcon: Icon(Icons.home, color: context.color.primary, size: 28),
        label: "labels.dashboard".tr(),
      ),
      NavigationDestination(
        icon: Icon(
          Icons.assignment_outlined,
          color: context.color.textSecondary,
          size: 28,
        ),
        selectedIcon: Icon(
          Icons.assignment,
          color: context.color.primary,
          size: 28,
        ),
        label: "labels.all_tasks".tr(),
      ),
      NavigationDestination(
        icon: Icon(
          Icons.pie_chart_outline,
          size: 28,
          color: context.color.textSecondary,
        ),
        selectedIcon: Icon(
          Icons.pie_chart,
          color: context.color.primary,
          size: 28,
        ),
        label: "labels.statistics".tr(),
      ),
      NavigationDestination(
        icon: Icon(
          Icons.settings_outlined,
          color: context.color.textSecondary,
          size: 28,
        ),
        selectedIcon: Icon(
          Icons.settings,
          color: context.color.primary,
          size: 28,
        ),
        label: "labels.settings".tr(),
      ),
    ];

    final WidgetStateProperty<TextStyle> labelTextStyle =
        WidgetStateProperty.resolveWith<TextStyle>((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: colors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            );
          }
          return TextStyle(
            color: colors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        });
    return NavigationBar(
      backgroundColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      elevation: 0,
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: destinations,
      labelTextStyle: labelTextStyle,
    );
  }
}
