import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/sync_indicator.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';

class DataSyncStatusBanner extends StatelessWidget {
  const DataSyncStatusBanner({super.key, required this.isSynced});

  final bool isSynced;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        final isProcessing = !isSynced && settingsState.isSyncing;

        Color statusColor;
        String statusMessage;

        if (isSynced) {
          statusColor = context.color.primary;
          statusMessage = 'sync.cloud_synced'.tr();
        } else if (isProcessing) {
          statusColor = Colors.blueAccent;
          statusMessage = 'sync.syncing_now'.tr();
        } else {
          statusColor = const Color(0xFFFF9F0A);
          statusMessage = 'sync.local_only'.tr();
        }

        return Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SyncIndicator(
                  isSyncing: isProcessing,
                  lastSyncedAt: isSynced ? DateTime.now().toUtc() : null,
                  size: 14,
                ),
                const SizedBox(width: 8),
                Text(
                  statusMessage,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
