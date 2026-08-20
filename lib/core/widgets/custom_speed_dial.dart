import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/quick_add_task_modal_sheet.dart';
import 'package:tasky/features/tasks/presentation/views/task_form_view.dart';

class CustomSpeedDial extends StatelessWidget {
  const CustomSpeedDial({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = context.locale.languageCode == 'ar';

    return SpeedDial(
      elevation: 0,
      icon: Icons.add,
      activeIcon: Icons.close,
      backgroundColor: context.color.primary,
      foregroundColor: context.color.iconPrimary,
      overlayColor: Colors.black,
      overlayOpacity: 0.6,
      spacing: 12,
      spaceBetweenChildren: 12,
      switchLabelPosition: isRtl,
      children: [
        SpeedDialChild(
          child: const Icon(Icons.add_task),
          backgroundColor: context.color.surface,
          foregroundColor: context.color.iconPrimary,
          label: "tasks.add_new_task".tr(),
          labelStyle: TextStyle(color: context.color.textPrimary),
          onTap: () {
            Navigator.pushNamed(context, TaskFormView.routeName);
          },
        ),
        SpeedDialChild(
          child: const Icon(Icons.bolt),
          backgroundColor: context.color.surface,
          foregroundColor: context.color.iconPrimary,
          label: "tasks.quick_add_task".tr(),
          labelStyle: TextStyle(color: context.color.textPrimary),
          onTap: () {
            QuickAddTaskModalSheet.show(context);
          },
        ),
      ],
    );
  }
}
