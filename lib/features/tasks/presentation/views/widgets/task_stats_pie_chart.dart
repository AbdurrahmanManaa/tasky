import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/presentation/view_model/stats_cubit/stats_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/legend_item_list.dart';

class TaskStatsPieChart extends StatefulWidget {
  final StatsLoaded state;

  const TaskStatsPieChart({super.key, required this.state});

  @override
  State<TaskStatsPieChart> createState() => _TaskStatsPieChartState();
}

class _TaskStatsPieChartState extends State<TaskStatsPieChart> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final colors = context.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'statistics.status_breakdown'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      _touchedPieIndex = -1;
                      return;
                    }
                    _touchedPieIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              sectionsSpace: 4,
              centerSpaceRadius: 40,
              sections: () {
                final List<PieChartSectionData> sections = [];
                int dynamicIndex = 0;

                if (state.completedCount > 0) {
                  final isTouched = _touchedPieIndex == dynamicIndex;
                  sections.add(
                    PieChartSectionData(
                      color: colors.primary,
                      value: state.completedCount.toDouble(),
                      title:
                          '${((state.completedCount / state.total) * 100).toStringAsFixed(1)}%',
                      radius: isTouched ? 50.0 : 40.0,
                      titleStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                        fontSize: isTouched ? 14 : 12,
                      ),
                    ),
                  );
                  dynamicIndex++;
                }

                if (state.overdueCount > 0) {
                  final isTouched = _touchedPieIndex == dynamicIndex;
                  sections.add(
                    PieChartSectionData(
                      color: colors.error,
                      value: state.overdueCount.toDouble(),
                      title:
                          '${((state.overdueCount / state.total) * 100).toStringAsFixed(1)}%',
                      radius: isTouched ? 50.0 : 40.0,
                      titleStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                        fontSize: isTouched ? 14 : 12,
                      ),
                    ),
                  );
                  dynamicIndex++;
                }

                if (state.trashedCount > 0) {
                  final isTouched = _touchedPieIndex == dynamicIndex;
                  sections.add(
                    PieChartSectionData(
                      color: colors.textHint,
                      value: state.trashedCount.toDouble(),
                      title:
                          '${((state.trashedCount / state.total) * 100).toStringAsFixed(1)}%',
                      radius: isTouched ? 50.0 : 40.0,
                      titleStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                        fontSize: isTouched ? 14 : 12,
                      ),
                    ),
                  );
                  dynamicIndex++;
                }

                return sections;
              }(),
            ),
          ),
        ),
        const SizedBox(height: 20),
        LegendItemList(colors: colors, state: state),
      ],
    );
  }
}
