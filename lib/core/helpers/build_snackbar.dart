import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:tasky/core/utils/app_colors.dart';

void buildSnackbar(
  BuildContext context,
  String message, {
  bool isError = false,
  String? actionLabel,
  VoidCallback? onActionPressed,
  Duration duration = const Duration(seconds: 4),
  ValueListenable<double>? progressListenable,
  double? fixedProgress,
}) {
  final scaffoldMessenger = ScaffoldMessenger.of(context);

  scaffoldMessenger.removeCurrentSnackBar();
  scaffoldMessenger.showSnackBar(
    SnackBar(
      persist: false,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: context.color.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (actionLabel != null && onActionPressed != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    scaffoldMessenger.hideCurrentSnackBar();
                    onActionPressed();
                  },
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      color: context.color.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (progressListenable != null || fixedProgress != null) ...[
            const SizedBox(height: 10),
            if (progressListenable != null)
              ValueListenableBuilder<double>(
                valueListenable: progressListenable,
                builder: (context, value, child) {
                  return LinearPercentIndicator(
                    padding: EdgeInsets.zero,
                    percent: value.clamp(0.0, 1.0),
                    lineHeight: 4.0,
                    barRadius: const Radius.circular(2),
                    backgroundColor: context.color.textPrimary.withValues(
                      alpha: 0.2,
                    ),
                    progressColor: context.color.textPrimary,
                  );
                },
              )
            else
              LinearPercentIndicator(
                padding: EdgeInsets.zero,
                percent: (fixedProgress ?? 0.0).clamp(0.0, 1.0),
                lineHeight: 4.0,
                barRadius: const Radius.circular(2),
                backgroundColor: context.color.textPrimary.withValues(
                  alpha: 0.2,
                ),
                progressColor: context.color.textPrimary,
              ),
          ],
        ],
      ),
      backgroundColor: isError ? context.color.error : context.color.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
    ),
  );
}
