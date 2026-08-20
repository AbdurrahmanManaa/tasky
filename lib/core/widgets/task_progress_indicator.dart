import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:tasky/core/utils/app_colors.dart';

class TaskProgressIndicator extends StatelessWidget {
  const TaskProgressIndicator({
    super.key,
    required this.percent,
    this.radius = 25,
    this.lineWidth = 4.0,
    this.showPercentageText = true,
    this.fontSize = 14,
  });

  const TaskProgressIndicator.mini({
    super.key,
    required this.percent,
    this.radius = 11,
    this.lineWidth = 3.0,
    this.showPercentageText = false,
    this.fontSize = 8,
  });

  final double percent;
  final double radius;
  final double lineWidth;
  final bool showPercentageText;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final textColor = colors.textPrimary;
    final primaryColor = colors.primary;
    final progressColor = colors.progressBackground;

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: lineWidth,
      percent: percent,
      progressColor: primaryColor,
      backgroundColor: progressColor,
      circularStrokeCap: CircularStrokeCap.round,
      center: showPercentageText
          ? Text(
              '${(percent * 100).toInt()}%',
              style: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
              ),
            )
          : null,
    );
  }
}
