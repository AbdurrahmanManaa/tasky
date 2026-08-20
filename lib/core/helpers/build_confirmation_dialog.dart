import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

Future<bool?> buildConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  required String cancelText,
  required String confirmText,
  Color? confirmColor,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: context.color.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(
            color: context.color.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w400,
          ),
        ),
        content: Text(
          content,
          style: TextStyle(
            color: context.color.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: context.color.textPrimary,
            ),
            child: Text(
              cancelText,
              style: TextStyle(color: context.color.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: confirmColor ?? context.color.error,
            ),
            child: Text(
              confirmText,
              style: TextStyle(color: confirmColor ?? context.color.error),
            ),
          ),
        ],
      );
    },
  );
}
