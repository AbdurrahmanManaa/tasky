import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/custom_error_widget.dart';
import 'package:tasky/features/tasks/presentation/view_model/stats_cubit/stats_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_stats_bar_chart.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_stats_pie_chart.dart';

class TaskStatisticsViewBody extends StatefulWidget {
  const TaskStatisticsViewBody({super.key});

  @override
  State<TaskStatisticsViewBody> createState() => _TaskStatisticsViewBodyState();
}

class _TaskStatisticsViewBodyState extends State<TaskStatisticsViewBody> {
  final GlobalKey _shareKey = GlobalKey();

  Future<void> _shareStatsSnapshot() async {
    try {
      final RenderRepaintBoundary? boundary =
          _shareKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) return;
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/tasky_statistics.png');
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'statistics.share_message'.tr(),
        ),
      );
    } catch (e) {
      debugPrint("Error sharing stats snapshot: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return BlocBuilder<StatsCubit, StatsState>(
      builder: (context, state) {
        if (state is StatsLoaded) {
          if (state.total == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: kHorizontalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'statistics.title'.tr(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.share, color: colors.iconPrimary),
                            onPressed: state.total == 0
                                ? null
                                : _shareStatsSnapshot,
                          ),
                          const SizedBox(width: 8),
                          DropdownButton<StatsFilter>(
                            value: state.selectedFilter,
                            underline: const SizedBox(),
                            dropdownColor: colors.surface,
                            style: TextStyle(color: colors.textPrimary),
                            iconEnabledColor: colors.iconPrimary,
                            items: [
                              DropdownMenuItem(
                                value: StatsFilter.today,
                                child: Text('statistics.filter_today'.tr()),
                              ),
                              DropdownMenuItem(
                                value: StatsFilter.thisWeek,
                                child: Text('statistics.filter_this_week'.tr()),
                              ),
                              DropdownMenuItem(
                                value: StatsFilter.thisMonth,
                                child: Text(
                                  'statistics.filter_this_month'.tr(),
                                ),
                              ),
                              DropdownMenuItem(
                                value: StatsFilter.allTime,
                                child: Text('statistics.filter_all_time'.tr()),
                              ),
                            ],
                            onChanged: (filter) {
                              if (filter != null) {
                                context.read<StatsCubit>().changeFilter(filter);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  Expanded(
                    child: CustomErrorWidget(
                      text: 'emptyMessages.no_tasks_in_filter'.tr(),
                    ),
                  ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'statistics.title'.tr(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.share_outlined,
                            color: colors.iconPrimary,
                          ),
                          onPressed: state.total == 0
                              ? null
                              : _shareStatsSnapshot,
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<StatsFilter>(
                          value: state.selectedFilter,
                          underline: const SizedBox(),
                          dropdownColor: colors.surface,
                          style: TextStyle(color: colors.textPrimary),
                          iconEnabledColor: colors.iconPrimary,
                          items: [
                            DropdownMenuItem(
                              value: StatsFilter.today,
                              child: Text('statistics.filter_today'.tr()),
                            ),
                            DropdownMenuItem(
                              value: StatsFilter.thisWeek,
                              child: Text('statistics.filter_this_week'.tr()),
                            ),
                            DropdownMenuItem(
                              value: StatsFilter.thisMonth,
                              child: Text('statistics.filter_this_month'.tr()),
                            ),
                            DropdownMenuItem(
                              value: StatsFilter.allTime,
                              child: Text('statistics.filter_all_time'.tr()),
                            ),
                          ],
                          onChanged: (filter) {
                            if (filter != null) {
                              context.read<StatsCubit>().changeFilter(filter);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                RepaintBoundary(
                  key: _shareKey,
                  child: Container(
                    color: colors.background,
                    child: Column(
                      children: [
                        CustomContainer(child: TaskStatsPieChart(state: state)),
                        const SizedBox(height: 16),
                        CustomContainer(child: TaskStatsBarChart(state: state)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        if (state is StatsError) {
          return CustomErrorWidget(text: state.message);
        }
        return const SizedBox.shrink();
      },
    );
  }
}
