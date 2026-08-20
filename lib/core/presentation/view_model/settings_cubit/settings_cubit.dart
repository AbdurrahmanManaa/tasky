import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';
import 'dart:developer' as dev;

class SettingsCubit extends HydratedCubit<SettingsState> {
  SettingsCubit() : super(const SettingsState()) {
    _initConnectivityListener();
  }

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  void _initConnectivityListener() async {
    final initialResults = await Connectivity().checkConnectivity();
    _updateConnectivityState(initialResults);

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) async {
      final wasOnline = state.isOnline;
      _updateConnectivityState(results);

      if (!wasOnline && state.isOnline) {
        dev.log(
          "SettingsCubit: Network status switched to ONLINE. Triggering reactive sync...",
        );
        await syncDatabase();
      }
    });
  }

  void _updateConnectivityState(List<ConnectivityResult> results) {
    final hasConnection =
        results.isNotEmpty && !results.contains(ConnectivityResult.none);
    if (state.isOnline != hasConnection) {
      emit(state.copyWith(isOnline: hasConnection));
    }
  }

  void toggleCompressImages(bool value) {
    emit(state.copyWith(compressImages: value));
  }

  void toggleHideContent(bool value) async {
    emit(state.copyWith(hideContent: value));
  }

  void completeOnBoarding() {
    emit(state.copyWith(isOnBoardingSeen: true));
  }

  void updateThemeMode(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
  }

  void updateLanguage(BuildContext context, String langCode) async {
    emit(state.copyWith(languageCode: langCode));
    await context.setLocale(Locale(langCode));
  }

  Future<bool> toggleNotifications(
    bool value, {
    VoidCallback? onSettingsRedirectRequired,
  }) async {
    if (!value) {
      emit(state.copyWith(notificationsEnabled: false));
      return false;
    }

    final bool isGranted = await NotificationService()
        .requestNotificationPermissions();

    if (isGranted) {
      emit(state.copyWith(notificationsEnabled: true));
      return true;
    } else {
      emit(state.copyWith(notificationsEnabled: false));
      if (onSettingsRedirectRequired != null) {
        onSettingsRedirectRequired();
      }
      return false;
    }
  }

  void setNotificationsEnabled(bool enabled) {
    emit(state.copyWith(notificationsEnabled: enabled));
  }

  Future<void> syncDatabase() async {
    if (state.isSyncing || !state.isOnline) return;
    emit(state.copyWith(isSyncing: true));

    final success = await SyncService.performSync();

    emit(
      state.copyWith(
        isSyncing: false,
        lastSyncedAt: success ? DateTime.now().toUtc() : state.lastSyncedAt,
      ),
    );
  }

  void updateSyncTimestamp(DateTime time) {
    emit(state.copyWith(isSyncing: false, lastSyncedAt: time));
  }

  void clearSession() {
    emit(state.copyWith(isSyncing: false, clearLastSynced: true));
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }

  @override
  SettingsState? fromJson(Map<String, dynamic> json) {
    final themeIndex = json['theme_mode'] as int?;
    final syncMillis = json['last_synced_at'] as int?;
    final onboardingSeen = json['is_onboarding_seen'] as bool?;
    final savedLanguage = json['language_code'] as String?;
    final notifications = json['notifications_enabled'] as bool?;
    final compressImages = json['compress_images'] as bool?;
    final hideContent = json['hide_content'] as bool?;

    return SettingsState(
      themeMode: themeIndex != null
          ? ThemeMode.values[themeIndex]
          : ThemeMode.system,
      lastSyncedAt: syncMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(syncMillis)
          : null,
      isSyncing: false,
      isOnline: true,
      isOnBoardingSeen: onboardingSeen ?? false,
      languageCode: savedLanguage ?? 'en',
      notificationsEnabled: notifications ?? false,
      compressImages: compressImages ?? true,
      hideContent: hideContent ?? true,
    );
  }

  @override
  Map<String, dynamic>? toJson(SettingsState state) {
    return {
      'theme_mode': state.themeMode.index,
      'last_synced_at': state.lastSyncedAt?.millisecondsSinceEpoch,
      'is_onboarding_seen': state.isOnBoardingSeen,
      'language_code': state.languageCode,
      'notifications_enabled': state.notificationsEnabled,
      'compress_images': state.compressImages,
      'hide_content': state.hideContent,
    };
  }
}
