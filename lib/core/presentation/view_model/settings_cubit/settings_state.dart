import 'package:flutter/material.dart';

class SettingsState {
  final bool isOnline;
  final ThemeMode themeMode;
  final DateTime? lastSyncedAt;
  final bool isSyncing;
  final bool isOnBoardingSeen;
  final String languageCode;
  final bool notificationsEnabled;
  final bool compressImages;
  final bool hideContent;

  const SettingsState({
    this.isOnline = true,
    this.themeMode = ThemeMode.system,
    this.lastSyncedAt,
    this.isSyncing = false,
    this.isOnBoardingSeen = false,
    this.languageCode = 'en',
    this.notificationsEnabled = false,
    this.compressImages = true,
    this.hideContent = true,
  });

  SettingsState copyWith({
    bool? isOnline,
    ThemeMode? themeMode,
    DateTime? lastSyncedAt,
    bool? isSyncing,
    bool clearLastSynced = false,
    bool? isOnBoardingSeen,
    String? languageCode,
    bool? notificationsEnabled,
    bool? compressImages,
    bool? hideContent,
  }) {
    return SettingsState(
      isOnline: isOnline ?? this.isOnline,
      themeMode: themeMode ?? this.themeMode,
      lastSyncedAt: clearLastSynced
          ? null
          : (lastSyncedAt ?? this.lastSyncedAt),
      isSyncing: isSyncing ?? this.isSyncing,
      isOnBoardingSeen: isOnBoardingSeen ?? this.isOnBoardingSeen,
      languageCode: languageCode ?? this.languageCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      compressImages: compressImages ?? this.compressImages,
      hideContent: hideContent ?? this.hideContent,
    );
  }
}
