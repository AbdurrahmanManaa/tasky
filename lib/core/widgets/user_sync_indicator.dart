import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:tasky/core/widgets/sync_indicator.dart';

class UserSyncIndicator extends StatelessWidget {
  const UserSyncIndicator({
    super.key,
    required this.isSynced,
    this.indicatorSize = 18,
    this.positionOffset = 0,
    this.forceDot = false,
    this.hasBorder = true,
  });

  final bool isSynced;
  final double indicatorSize;
  final double positionOffset;
  final bool forceDot;
  final bool hasBorder;

  @override
  Widget build(BuildContext context) {
    final double paddingValue = indicatorSize == 14 ? 2.0 : 3.0;
    final double containerSize = indicatorSize + (paddingValue * 2);

    return Container(
      width: containerSize,
      height: containerSize,
      padding: EdgeInsets.all(paddingValue),
      decoration: BoxDecoration(
        color: context.color.surface,
        shape: BoxShape.circle,
        border: hasBorder
            ? Border.all(color: context.color.surface, width: 1.5)
            : null,
      ),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          final bool activeSyncDisplay = isSynced || settingsState.isSyncing;

          return SyncIndicator(
            isSyncing: settingsState.isSyncing,
            lastSyncedAt: activeSyncDisplay
                ? (settingsState.lastSyncedAt ?? DateTime.now().toUtc())
                : null,
            size: indicatorSize,
            forceDot: forceDot,
          );
        },
      ),
    );
  }
}
