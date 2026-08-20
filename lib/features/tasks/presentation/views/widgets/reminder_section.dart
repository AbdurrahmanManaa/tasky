import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_switch_list_tile.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_form_view_body.dart';

class ReminderSection extends StatelessWidget {
  final bool isReadOnly;
  final bool isNotificationOff;
  final DateTime? selectedDueDate;
  final bool isReminderEnabled;
  final TextEditingController dateController;
  final TextEditingController timeController;
  final TextEditingController offsetController;
  final FocusNode offsetFocusNode;
  final OffsetUnit selectedUnit;
  final String reminderSummary;
  final bool isReminderTimeValid;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final ValueChanged<bool> onReminderToggleChanged;
  final ValueChanged<OffsetUnit?> onUnitChanged;

  const ReminderSection({
    super.key,
    required this.isReadOnly,
    required this.isNotificationOff,
    required this.selectedDueDate,
    required this.isReminderEnabled,
    required this.dateController,
    required this.timeController,
    required this.offsetController,
    required this.offsetFocusNode,
    required this.selectedUnit,
    required this.reminderSummary,
    required this.isReminderTimeValid,
    required this.onPickDate,
    required this.onPickTime,
    required this.onReminderToggleChanged,
    required this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeaderTitle(title: 'reminder.title'.tr()),
        const SizedBox(height: 8),
        Opacity(
          opacity: (isNotificationOff && !isReadOnly) ? 0.4 : 1.0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      controller: dateController,
                      hintText: 'reminder.select_date'.tr(),
                      readOnly: true,
                      onTap: isReadOnly ? null : onPickDate,
                      prefixIcon: Icon(
                        Icons.calendar_month,
                        size: 20,
                        color: selectedDueDate != null
                            ? colors.primary
                            : colors.iconSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextFormField(
                      controller: timeController,
                      hintText: 'reminder.select_time'.tr(),
                      readOnly: true,
                      onTap: isReadOnly ? null : onPickTime,
                      prefixIcon: Icon(
                        Icons.access_time,
                        size: 20,
                        color: selectedDueDate != null
                            ? colors.primary
                            : colors.iconSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (selectedDueDate != null &&
                  (!isReadOnly || isReminderEnabled)) ...[
                CustomSwitchListTile(
                  title: 'reminder.enable_alert_toggle'.tr(),
                  isSwitched: isReminderEnabled,
                  onSwitched: onReminderToggleChanged,
                ),
                if (isReminderEnabled) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: AbsorbPointer(
                          absorbing: isReadOnly,
                          child: CustomTextFormField(
                            controller: offsetController,
                            focusNode: offsetFocusNode,
                            readOnly: isReadOnly,
                            keyboardType: TextInputType.number,
                            hintText: '0',
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(2),
                            ],
                            validator: (value) {
                              if (!isReminderTimeValid) {
                                return 'reminder.validation_past_time'.tr();
                              }

                              final int parsedOffset =
                                  int.tryParse(value ?? '') ?? 0;

                              if (selectedUnit == OffsetUnit.minutes &&
                                  parsedOffset > 90) {
                                return 'reminder.error_max_minutes'.tr();
                              }
                              if (selectedUnit == OffsetUnit.hours &&
                                  parsedOffset > 24) {
                                return 'reminder.error_max_hours'.tr();
                              }
                              if (selectedUnit == OffsetUnit.days &&
                                  parsedOffset > 30) {
                                return 'reminder.error_max_days'.tr();
                              }

                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<OffsetUnit>(
                          initialValue: selectedUnit,
                          dropdownColor: colors.surface,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.surface,
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: isDarkMode
                                    ? Colors.transparent
                                    : colors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: isDarkMode
                                    ? Colors.transparent
                                    : colors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: colors.primary),
                            ),
                          ),
                          items: OffsetUnit.values.map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(
                                'reminder.${unit.name}'.tr(),
                                style: TextStyle(color: colors.textPrimary),
                              ),
                            );
                          }).toList(),
                          onChanged: isReadOnly ? null : onUnitChanged,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
              if (isNotificationOff ||
                  (selectedDueDate != null && isReminderEnabled)) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    isNotificationOff
                        ? 'settings.preferences.notifications_disabled_warning'
                              .tr()
                        : reminderSummary,
                    style: TextStyle(
                      color: isNotificationOff ? colors.error : colors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
