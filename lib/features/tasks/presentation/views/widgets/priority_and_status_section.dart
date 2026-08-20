import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/custom_switch_list_tile.dart';

class PriorityAndStatusSection extends StatelessWidget {
  final bool isReadOnly;
  final bool isHighPriority;
  final ValueChanged<bool> onPriorityChanged;

  const PriorityAndStatusSection({
    super.key,
    required this.isReadOnly,
    required this.isHighPriority,
    required this.onPriorityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!isReadOnly || isHighPriority)
          CustomSwitchListTile(
            title: 'tasks.label_high_priority'.tr(),
            onSwitched: onPriorityChanged,
            isSwitched: isHighPriority,
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
