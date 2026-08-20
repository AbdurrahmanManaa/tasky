import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/utils/app_assets.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/custom_settings_tile.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/core/widgets/require_online_guard.dart';
import 'package:tasky/core/widgets/sync_indicator.dart';

class PreferencesSection extends StatefulWidget {
  const PreferencesSection({super.key});

  @override
  State<PreferencesSection> createState() => _PreferencesSectionState();
}

class _PreferencesSectionState extends State<PreferencesSection> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatTimeAgo(DateTime? dateTime) {
    if (dateTime == null) {
      return 'settings.preferences.sync_never'.tr();
    }
    final difference = DateTime.now().toUtc().difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'settings.preferences.sync_just_now'.tr();
    }
    if (difference.inMinutes < 60) {
      return 'settings.preferences.sync_minutes_ago'.tr(
        namedArgs: {'count': difference.inMinutes.toString()},
      );
    }
    if (difference.inHours < 24) {
      return 'settings.preferences.sync_hours_ago'.tr(
        namedArgs: {'count': difference.inHours.toString()},
      );
    }
    return 'settings.preferences.sync_days_ago'.tr(
      namedArgs: {'count': difference.inDays.toString()},
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();
    final isGuest = sessionState.isGuest;

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) =>
          previous.themeMode != current.themeMode ||
          previous.languageCode != current.languageCode ||
          previous.notificationsEnabled != current.notificationsEnabled ||
          previous.isSyncing != current.isSyncing ||
          previous.isOnline != current.isOnline ||
          previous.compressImages != current.compressImages,
      builder: (context, state) {
        final colors = context.color;
        final isDarkMode = state.themeMode == ThemeMode.system
            ? View.of(context).platformDispatcher.platformBrightness ==
                  Brightness.dark
            : state.themeMode == ThemeMode.dark;
        final currentLang = state.languageCode;
        final cubit = context.read<SettingsCubit>();

        return CustomContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderTitle(title: 'settings.preferences.title'.tr()),
              const SizedBox(height: 16),
              CustomSettingsTile(
                icon: Icons.notifications_active_outlined,
                title: 'settings.preferences.notifications_title'.tr(),
                subtitle: 'settings.preferences.notifications_subtitle'.tr(),
                trailing: Switch.adaptive(
                  value: state.notificationsEnabled,
                  activeTrackColor: context.color.activeTrack,
                  inactiveTrackColor: context.color.inactiveTrack,
                  activeThumbColor: context.color.textPrimary,
                  thumbColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return context.color.textPrimary;
                    }
                    return context.color.textPrimary;
                  }),
                  onChanged: (bool value) async {
                    final settingsCubit = context.read<SettingsCubit>();

                    final bool isSuccessfullyEnabled = await settingsCubit
                        .toggleNotifications(
                          value,
                          onSettingsRedirectRequired: () async {
                            await buildConfirmationDialog(
                              context: context,
                              title:
                                  'confirmDialog.notification_permission_title'
                                      .tr(),
                              content:
                                  'notification_permission_confirm.permission_confirm'
                                      .tr(),
                              cancelText: 'general.cancel'.tr(),
                              confirmText: 'general.ok'.tr(),
                              confirmColor: context.color.primary,
                            );
                          },
                        );

                    if (value == true && !isSuccessfullyEnabled) {
                      if (mounted) {
                        setState(() {});
                      }
                    }
                  },
                ),
              ),
              const Divider(height: 32),
              Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.imagesDarkModeSettings,
                    colorFilter: ColorFilter.mode(
                      colors.iconPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'settings.preferences.appearance'.tr(),
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text('settings.preferences.theme_light'.tr()),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text('settings.preferences.theme_dark'.tr()),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text('settings.preferences.theme_system'.tr()),
                    ),
                  ],
                  showSelectedIcon: false,
                  selected: {state.themeMode},
                  onSelectionChanged: (Set<ThemeMode> newSelection) {
                    context.read<SettingsCubit>().updateThemeMode(
                      newSelection.first,
                    );
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: colors.primary,
                    selectedForegroundColor: colors.textPrimary,
                    side: BorderSide(color: colors.border, width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const Divider(height: 24),
              CustomSettingsTile(
                icon: Icons.language_outlined,
                title: 'settings.preferences.language'.tr(),
                subtitle: 'settings.preferences.language_subtitle'.tr(),
                trailing: Material(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: PopupMenuButton<String>(
                    tooltip: '',
                    offset: const Offset(0, 40),
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (String newValue) {
                      context.read<SettingsCubit>().updateLanguage(
                        context,
                        newValue,
                      );
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'en',
                        child: Text(
                          'languages.english'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'ar',
                        child: Text(
                          'languages.arabic'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: isDarkMode
                            ? null
                            : Border.all(color: colors.border, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentLang == 'ar'
                                ? 'languages.arabic'.tr()
                                : 'languages.english'.tr(),
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: colors.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (!isGuest) ...[
                const Divider(height: 24),
                CustomSettingsTile(
                  icon: Icons.sync_outlined,
                  title: 'settings.preferences.cloud_sync'.tr(),
                  subtitle: state.isSyncing
                      ? 'settings.preferences.syncing_data'.tr()
                      : _formatTimeAgo(state.lastSyncedAt),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SyncIndicator(
                        isSyncing: state.isSyncing,
                        lastSyncedAt: state.lastSyncedAt,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: state.isSyncing
                            ? const SizedBox.shrink()
                            : RequireOnlineGuard(
                                isOnline: state.isOnline,
                                offlineErrorMessage: 'offline_errors.sync_tasks'
                                    .tr(),
                                child: TextButton(
                                  onPressed: () async {
                                    await context
                                        .read<SettingsCubit>()
                                        .syncDatabase();
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor: context.color.primary
                                        .withValues(alpha: 0.1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: isDarkMode
                                          ? BorderSide.none
                                          : BorderSide(
                                              color: colors.border,
                                              width: 1,
                                            ),
                                    ),
                                  ),
                                  child: Text(
                                    'settings.preferences.sync_now'.tr(),
                                    style: TextStyle(
                                      color: context.color.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 24),
                CustomSettingsTile(
                  icon: Icons.image_outlined,
                  title: 'settings.preferences.compress_images'.tr(),
                  subtitle: 'settings.preferences.compress_images_subtitle'
                      .tr(),
                  trailing: Switch.adaptive(
                    value: state.compressImages,
                    activeTrackColor: context.color.activeTrack,
                    inactiveTrackColor: context.color.inactiveTrack,
                    thumbColor: WidgetStateProperty.resolveWith(
                      (states) => context.color.textPrimary,
                    ),
                    onChanged: (val) => cubit.toggleCompressImages(val),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
