import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomSettingsTile extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final Color? textColor;
  final Widget? trailing;
  final bool showTrailing;
  final VoidCallback? onTap;

  const CustomSettingsTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.textColor,
    this.trailing,
    this.showTrailing = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      onTap: onTap,
      leading: icon != null
          ? Icon(icon, color: iconColor ?? context.color.iconPrimary, size: 24)
          : null,
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? context.color.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: context.color.textSecondary,
              ),
            )
          : null,
      trailing: _buildTrailing(context),
    );
  }

  Widget? _buildTrailing(BuildContext context) {
    if (!showTrailing) return null;

    return trailing ??
        Icon(Icons.arrow_forward_rounded, color: context.color.iconPrimary);
  }
}
