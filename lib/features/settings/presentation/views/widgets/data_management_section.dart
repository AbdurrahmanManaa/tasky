import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/custom_settings_tile.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/core/widgets/require_online_guard.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

class DataManagementSection extends StatelessWidget {
  const DataManagementSection({super.key});

  Future<void> _exportUserData(String userId) async {
    final tasks = await IsarService().isar.taskModels
        .filter()
        .userIdEqualTo(userId)
        .findAll();
    final categories = await IsarService().isar.categoryModels
        .filter()
        .userIdEqualTo(userId)
        .and()
        .isPredefinedEqualTo(false)
        .findAll();

    final exportMap = {
      "exported_at": DateTime.now().toUtc().toIso8601String(),
      "categories": categories.map((c) => c.toJson()).toList(),
      "tasks": tasks.map((t) => t.toJson()).toList(),
    };

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/tasky_backup.json');
    await file.writeAsString(jsonEncode(exportMap));

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'settings.data_management.export_share_msg'.tr(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();
    final user = sessionState.user;
    final isGuest = sessionState.isGuest;
    final colors = context.color;

    final state = context.watch<SettingsCubit>().state;
    final isOnline = state.isOnline;

    if (isGuest) {
      return CustomContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeaderTitle(title: 'settings.data_management.title'.tr()),
            CustomSettingsTile(
              icon: Icons.refresh_outlined,
              title: 'settings.data_management.reset_guest'.tr(),
              subtitle: 'settings.data_management.reset_guest_desc'.tr(),
              textColor: colors.error,
              iconColor: colors.error,
              onTap: () async {
                final result = await buildConfirmationDialog(
                  context: context,
                  title: 'confirmDialog.reset_guest_title'.tr(),
                  content: 'confirmDialog.reset_guest_confirm'.tr(),
                  cancelText: 'general.cancel'.tr(),
                  confirmText: 'settings.data_management.reset_guest'.tr(),
                );
                if (result == true && context.mounted) {
                  await context.read<SessionCubit>().deleteAccount();
                }
              },
            ),
          ],
        ),
      );
    }
    return StreamBuilder<bool>(
      stream: IsarService().watchIsStorageEmpty(user.id),
      initialData: false,
      builder: (context, snapshot) {
        final bool isStorageEmpty = snapshot.data ?? false;

        return CustomContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderTitle(title: 'settings.data_management.title'.tr()),
              CustomSettingsTile(
                icon: Icons.file_download_outlined,
                title: 'settings.data_management.export_data'.tr(),
                subtitle: isStorageEmpty
                    ? 'settings.data_management.export_empty_desc'.tr()
                    : 'settings.data_management.export_data_desc'.tr(),
                textColor: isStorageEmpty ? colors.textMuted : null,
                iconColor: isStorageEmpty ? colors.iconMuted : null,
                showTrailing: !isStorageEmpty,
                onTap: isStorageEmpty
                    ? null
                    : () async {
                        await _exportUserData(user.id);
                      },
              ),
              const Divider(height: 16),
              CustomSettingsTile(
                icon: Icons.layers_clear_outlined,
                title: 'settings.data_management.clear_data'.tr(),
                subtitle: isStorageEmpty
                    ? 'settings.data_management.clear_empty_desc'.tr()
                    : 'settings.data_management.clear_data_desc'.tr(),
                textColor: isStorageEmpty ? colors.textMuted : colors.error,
                iconColor: isStorageEmpty ? colors.iconMuted : colors.error,
                showTrailing: !isStorageEmpty,
                onTap: isStorageEmpty
                    ? null
                    : () async {
                        final result = await buildConfirmationDialog(
                          context: context,
                          title: 'confirmDialog.clear_data_title'.tr(),
                          content: 'confirmDialog.clear_data_confirm'.tr(),
                          confirmText: 'settings.data_management.clear_data'
                              .tr(),
                          cancelText: 'general.cancel'.tr(),
                        );

                        if (result == true && context.mounted) {
                          await context
                              .read<SessionCubit>()
                              .clearUserTasksAndCategories();
                        }
                      },
              ),
              const Divider(height: 16),
              CustomSettingsTile(
                icon: Icons.logout_outlined,
                title: 'settings.data_management.logout'.tr(),
                subtitle: 'settings.data_management.logout_desc'.tr(),
                onTap: () async {
                  final sessionCubit = context.read<SessionCubit>();
                  final result = await buildConfirmationDialog(
                    context: context,
                    title: 'confirmDialog.logout_title'.tr(),
                    content: 'confirmDialog.logout_confirm'.tr(),
                    confirmText: 'settings.data_management.logout'.tr(),
                    cancelText: 'general.cancel'.tr(),
                  );
                  if (result == true) {
                    await sessionCubit.signOut();
                  }
                },
              ),
              const Divider(height: 16),
              RequireOnlineGuard(
                isOnline: isOnline,
                offlineErrorMessage: 'offline_errors.delete_account'.tr(),
                child: CustomSettingsTile(
                  icon: Icons.delete_outlined,
                  title: 'settings.data_management.delete_account'.tr(),
                  subtitle: 'settings.data_management.delete_account_desc'.tr(),
                  textColor: context.color.error,
                  iconColor: context.color.error,
                  onTap: () async {
                    final result = await buildConfirmationDialog(
                      context: context,
                      title: 'confirmDialog.delete_account_title'.tr(),
                      content: 'confirmDialog.delete_account_confirm'.tr(),
                      cancelText: 'general.cancel'.tr(),
                      confirmText: 'settings.data_management.delete_account'
                          .tr(),
                    );
                    if (result == true && context.mounted) {
                      await context.read<SessionCubit>().deleteAccount();
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
