import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/presentation/view_model/stats_cubit/stats_cubit.dart';

class TaskStatsBarChart extends StatefulWidget {
  final StatsLoaded state;

  const TaskStatsBarChart({super.key, required this.state});

  @override
  State<TaskStatsBarChart> createState() => _TaskStatsBarChartState();
}

class _TaskStatsBarChartState extends State<TaskStatsBarChart> {
  int _touchedBarIndex = -1;

  double _calculateMaxY(StatsLoaded state) {
    int maxVal = state.normalPriorityCount > state.highPriorityCount
        ? state.normalPriorityCount
        : state.highPriorityCount;
    return maxVal == 0 ? 5 : (maxVal + 2).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final colors = context.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'statistics.workload_by_priority'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _calculateMaxY(state),
              barTouchData: BarTouchData(
                enabled: true,
                touchCallback: (FlTouchEvent event, barTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        barTouchResponse == null ||
                        barTouchResponse.spot == null) {
                      _touchedBarIndex = -1;
                      return;
                    }
                    _touchedBarIndex =
                        barTouchResponse.spot!.touchedBarGroupIndex;
                  });
                },
                handleBuiltInTouches: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (group) => colors.surface,
                  tooltipBorder: BorderSide(color: colors.border),
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  tooltipMargin: 8,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final isTouched = groupIndex == _touchedBarIndex;
                    return BarTooltipItem(
                      '${rod.toY.toInt()}',
                      TextStyle(
                        color: isTouched ? colors.primary : colors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: isTouched ? 16 : 14,
                      ),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final isTouched = value.toInt() == _touchedBarIndex;
                      final style = TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isTouched ? colors.primary : colors.textPrimary,
                      );
                      switch (value.toInt()) {
                        case 0:
                          return Text(
                            'statistics.priority_normal'.tr(),
                            style: style,
                          );
                        case 1:
                          return Text(
                            'statistics.priority_high'.tr(),
                            style: style,
                          );
                        default:
                          return const Text('');
                      }
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) => Text(
                      '${value.toInt()}',
                      style: TextStyle(color: colors.textMuted, fontSize: 12),
                    ),
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [
                    BarChartRodData(
                      toY: state.normalPriorityCount.toDouble(),
                      color: _touchedBarIndex == 0
                          ? colors.progressBackground.withValues(alpha: 0.8)
                          : colors.progressBackground,
                      width: _touchedBarIndex == 0 ? 32 : 26,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 1,
                  barRods: [
                    BarChartRodData(
                      toY: state.highPriorityCount.toDouble(),
                      color: colors.primary,
                      width: _touchedBarIndex == 1 ? 32 : 26,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
