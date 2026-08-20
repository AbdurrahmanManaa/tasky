import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class DateTimePickers {
  DateTimePickers._();

  static Widget _buildPickerTheme(BuildContext context, Widget child) {
    final colors = context.color;
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme(
          brightness: Theme.of(context).brightness,
          primary: colors.primary,
          onPrimary: colors.textPrimary,
          surface: colors.surface,
          onSurface: colors.textPrimary,
          secondary: colors.primary,
          onSecondary: colors.textPrimary,
          error: colors.error,
          onError: colors.textPrimary,
        ),
      ),
      child: child,
    );
  }

  static Future<DateTime?> pickDate({
    required BuildContext context,
    required DateTime? initialDate,
    bool isEditMode = true,
  }) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now().toUtc(),
      firstDate: isEditMode
          ? DateTime.now().toUtc().subtract(const Duration(days: 365))
          : DateTime.now().toUtc(),
      lastDate: DateTime.now().toUtc().add(const Duration(days: 365)),
      builder: (context, child) => _buildPickerTheme(context, child!),
    );

    if (pickedDate == null) return null;

    final currentHours = initialDate?.hour ?? TimeOfDay.now().hour;
    final currentMinutes = initialDate?.minute ?? TimeOfDay.now().minute;

    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      currentHours,
      currentMinutes,
    );
  }

  static Future<DateTime?> pickTime({
    required BuildContext context,
    required DateTime? baseDate,
  }) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: baseDate != null
          ? TimeOfDay.fromDateTime(baseDate)
          : TimeOfDay.now(),
      builder: (context, child) => _buildPickerTheme(context, child!),
    );

    if (pickedTime == null) return null;

    final base = baseDate ?? DateTime.now().toUtc();
    return DateTime(
      base.year,
      base.month,
      base.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  static Future<DateTime?> pickFullDateTime({
    required BuildContext context,
    required DateTime? initialDateTime,
    bool isEditMode = true,
  }) async {
    final dateResult = await pickDate(
      context: context,
      initialDate: initialDateTime,
      isEditMode: isEditMode,
    );

    if (dateResult == null || !context.mounted) return null;

    final timeResult = await pickTime(context: context, baseDate: dateResult);

    return timeResult;
  }
}
