import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

enum SyncVisualState { syncing, synced, unsynced }

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({
    super.key,
    required this.isSyncing,
    required this.lastSyncedAt,
    this.size = 20,
    this.forceDot = false,
  });

  final bool isSyncing;
  final DateTime? lastSyncedAt;
  final double size;
  final bool forceDot;

  SyncVisualState get _currentVisualState {
    if (isSyncing) return SyncVisualState.syncing;
    if (lastSyncedAt != null) return SyncVisualState.synced;
    return SyncVisualState.unsynced;
  }

  @override
  Widget build(BuildContext context) {
    final isMiniBadge = forceDot || size <= 14;
    final state = _currentVisualState;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: () {
        switch (state) {
          case SyncVisualState.syncing:
            return isMiniBadge
                ? SizedBox(
                    key: const ValueKey('syncing_dot'),
                    width: size,
                    height: size,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.color.primary,
                      ),
                    ),
                  )
                : SizedBox(
                    key: const ValueKey('syncing_icon'),
                    width: size,
                    height: size,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.color.primary,
                      ),
                    ),
                  );

          case SyncVisualState.synced:
            return isMiniBadge
                ? Container(
                    key: const ValueKey('synced_dot'),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: context.color.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.color.surface,
                        width: 1.5,
                      ),
                    ),
                  )
                : Icon(
                    Icons.check_circle_outline,
                    key: const ValueKey('synced_icon'),
                    color: context.color.primary.withValues(alpha: 0.8),
                    size: size,
                  );

          case SyncVisualState.unsynced:
            return isMiniBadge
                ? Container(
                    key: const ValueKey('unsynced_dot'),
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: context.color.textMuted.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.color.surface,
                        width: 1.5,
                      ),
                    ),
                  )
                : Icon(
                    Icons.sync_problem_outlined,
                    key: const ValueKey('unsynced_icon'),
                    color: context.color.textMuted.withValues(alpha: 0.5),
                    size: size,
                  );
        }
      }(),
    );
  }
}
