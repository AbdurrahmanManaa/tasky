import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({super.key, this.child, this.onTap});
  final Widget? child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    const borderRadius = BorderRadius.all(Radius.circular(20));

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: isDarkMode ? BorderSide.none : BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}
