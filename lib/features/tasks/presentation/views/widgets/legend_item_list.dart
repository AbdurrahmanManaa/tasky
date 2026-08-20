import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/legend_item_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/stats_cubit/stats_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/legend_item.dart';

class LegendItemList extends StatelessWidget {
  const LegendItemList({super.key, required this.colors, required this.state});

  final AppColorScheme colors;
  final StatsLoaded state;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        final List<LegendItemModel> items = [
          LegendItemModel(
            indicatorColor: colors.primary,
            label: 'statistics.status_completed'.tr(),
            count: state.completedCount,
            countColor: colors.textSecondary,
            labelColor: colors.textPrimary,
          ),
          LegendItemModel(
            indicatorColor: colors.error,
            label: 'statistics.status_overdue'.tr(),
            count: state.overdueCount,
            countColor: colors.textSecondary,
            labelColor: colors.textPrimary,
          ),
          LegendItemModel(
            indicatorColor: colors.textHint,
            label: 'statistics.status_trashed'.tr(),
            count: state.trashedCount,
            countColor: colors.textSecondary,
            labelColor: colors.textPrimary,
          ),
        ];
        return LegendItem(legendItemModel: items[index]);
      },
    );
  }
}
