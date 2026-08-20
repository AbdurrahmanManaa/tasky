import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.label,
    required this.color,
    required this.isDimmed,
    this.textColor,
  });
  final String label;
  final Color color;
  final bool isDimmed;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Chip(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: const VisualDensity(horizontal: -2, vertical: -2),
      padding: EdgeInsets.zero,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          color: textColor ?? context.color.textPrimary,
        ),
      ),
      backgroundColor: color.withValues(alpha: isDimmed ? 0.5 : 0.8),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
