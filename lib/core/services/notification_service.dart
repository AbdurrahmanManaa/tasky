import 'dart:developer';
import 'dart:io';
import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  log("Background isolate received tap action: ${response.actionId}");

  if (response.payload == null) return;
  final int? isarId = int.tryParse(response.payload!);
  if (isarId == null) return;

  try {
    WidgetsFlutterBinding.ensureInitialized();
    tz.initializeTimeZones();

    try {
      final tempDir = await Directory.systemTemp.createTemp(
        'background_bloc_storage',
      );
      HydratedBloc.storage = await HydratedStorage.build(
        storageDirectory: HydratedStorageDirectory(tempDir.path),
      );
    } catch (e) {
      debugPrint("HydratedStorage initialize skipped in background thread: $e");
    }

    if (!getIt.isRegistered<IsarService>()) {
      await setupServiceLocator();
    }

    final isarService = getIt<IsarService>();
    final TaskModel? task = await isarService.getTaskById(isarId);

    if (task != null) {
      final headlessCubit = getIt<TaskFormCubit>();

      if (response.actionId == 'action_snooze') {
        const snoozeDuration = Duration(minutes: 10);
        final nowUtc = DateTime.now().toUtc();
        final newReminderUtc = nowUtc.add(snoozeDuration);

        int originalOffsetMinutes = 0;
        if (task.dueAt != null && task.reminderAt != null) {
          originalOffsetMinutes = task.dueAt!
              .difference(task.reminderAt!)
              .inMinutes;
        }
        if (originalOffsetMinutes < 0) originalOffsetMinutes = 0;

        final newDueDateUtc = task.dueAt != null
            ? newReminderUtc.add(Duration(minutes: originalOffsetMinutes))
            : newReminderUtc;

        final snoozedTask = task.copyWith(
          reminderAt: newReminderUtc,
          dueAt: newDueDateUtc,
          isSynced: false,
          updatedAt: nowUtc,
        );

        await headlessCubit.saveTask(snoozedTask, notificationsEnabled: true);

        await _showBackgroundToast(
          message: "Task snoozed for 10 minutes",
          backgroundColor: const Color(0xFF282828),
        );
      } else if (response.actionId == 'action_complete') {
        await headlessCubit.toggleComplete(task);

        await _showBackgroundToast(
          message: "Task marked as completed",
          backgroundColor: const Color(0xFF15B86C),
        );
      }
    }
  } catch (e, stacktrace) {
    debugPrint("Silent background isolate execution error: $e\n$stacktrace");
  }
}

Future<void> _showBackgroundToast({
  required String message,
  required Color backgroundColor,
}) async {
  try {
    await Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
    );
  } catch (e) {
    debugPrint("Failed to show background toast: $e");
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  void Function(String? actionId, String? payload)? onActionClick;

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin =>
      _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    try {
      final TimezoneInfo timeZoneInfo =
          await FlutterTimezone.getLocalTimezone();

      final String timeZoneName = timeZoneInfo.identifier;

      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      log(
        "Failed to discover native timezone location, falling back to UTC: $e",
      );
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('notification_icon');
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _decrementBadgeCount();
        if (onActionClick != null) {
          onActionClick!(response.actionId, response.payload);
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    if (Platform.isAndroid) {
      await _androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'high_priority_tasks_channel',
          'High Priority Tasks',
          description:
              'Notifications for critical tasks that require immediate attention',
          importance: Importance.max,
          sound: RawResourceAndroidNotificationSound('task_tone'),
          playSound: true,
          enableVibration: true,
        ),
      );

      await _androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'normal_priority_tasks_channel',
          'Normal Tasks',
          description: 'Silent notifications for standard and routine tasks',
          importance: Importance.defaultImportance,
          playSound: false,
          enableVibration: false,
        ),
      );
    }
  }

  Future<void> updateAppBadge(int count) async {
    try {
      final bool isSupported = await AppBadgePlus.isSupported();
      if (isSupported) {
        AppBadgePlus.updateBadge(count < 0 ? 0 : count);
      }
    } catch (e) {
      log("Error updating launcher badge: $e");
    }
  }

  Future<void> _decrementBadgeCount() async {
    try {
      await updateAppBadge(0);
    } catch (e) {
      log("Error cleaning badges: $e");
    }
  }

  Future<String?> getAppLaunchPayload() async {
    final NotificationAppLaunchDetails? launchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
      _decrementBadgeCount();
      return launchDetails.notificationResponse?.payload;
    }
    return null;
  }

  Future<bool> requestNotificationPermissions() async {
    if (Platform.isAndroid) {
      final bool? granted = await _androidPlugin
          ?.requestNotificationsPermission();
      if (granted ?? false) {
        final bool exactAlarmGranted = await _requestAndroidExactAlarms();
        if (!exactAlarmGranted) {
          log("Exact Alarms permission not granted on Android.");
        }
        return true;
      }
      return false;
    }
    return false;
  }

  Future<bool> _requestAndroidExactAlarms() async {
    try {
      final bool? exactAlarmsGranted = await _androidPlugin
          ?.requestExactAlarmsPermission();
      return exactAlarmsGranted ?? false;
    } catch (e) {
      log("Error requesting exact alarms permission: $e");
      return false;
    }
  }

  Future<void> scheduleTaskNotification(TaskModel task) async {
    if (task.reminderAt == null) return;

    final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(
      task.reminderAt!.toUtc(),
      tz.local,
    );

    final tz.TZDateTime nowLocal = tz.TZDateTime.now(tz.local);

    log("⏰ Scheduling Debug for '${task.title}':");
    log("   -> Task Database Target (UTC): ${task.reminderAt!.toUtc()}");
    log("   -> Target Phone Local Time:    $tzScheduledDate");
    log("   -> Current Phone Local Time:   $nowLocal");

    if (tzScheduledDate.isBefore(nowLocal)) {
      log("❌ Scheduling skipped: Calculated time is in the PAST.");
      return;
    }

    log("🚀 Passing to Android exact alarm system with ID: ${task.isarId}");

    const String soundName = 'task_tone';
    AndroidNotificationDetails androidDetails;
    bool isHighPriority = task.isHighPriority == true;

    if (isHighPriority) {
      androidDetails = const AndroidNotificationDetails(
        'high_priority_tasks_channel',
        'High Priority Tasks',
        icon: 'notification_icon',
        color: Color(0xFF15B86C),
        channelDescription:
            'Notifications for critical tasks that require immediate attention',
        importance: Importance.max,
        priority: Priority.high,
        sound: RawResourceAndroidNotificationSound(soundName),
        playSound: true,
        enableVibration: true,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'action_complete',
            'Mark as Complete',
            showsUserInterface: false,
            cancelNotification: true,
          ),
          AndroidNotificationAction(
            'action_snooze',
            'Snooze (10m)',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      );
    } else {
      androidDetails = const AndroidNotificationDetails(
        'normal_priority_tasks_channel',
        'Normal Tasks',
        icon: 'notification_icon',
        color: Color(0xFF15B86C),
        channelDescription:
            'Silent notifications for standard and routine tasks',
        importance: Importance.low,
        priority: Priority.low,
        playSound: false,
        enableVibration: false,
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'action_complete',
            'Mark as Complete',
            showsUserInterface: false,
            cancelNotification: true,
          ),
        ],
      );
    }

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    try {
      await _localNotifications.zonedSchedule(
        id: task.isarId,
        scheduledDate: tzScheduledDate,
        notificationDetails: platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: task.title,
        body: task.description ?? '',
        payload: task.isarId.toString(),
      );
      log("🚀 Successfully passed to Android exact alarm system!");
    } catch (e) {
      log("⚠️ Exact alarm scheduling failed ($e), falling back to inexact...");
      await _localNotifications.zonedSchedule(
        id: task.isarId,
        scheduledDate: tzScheduledDate,
        notificationDetails: platformDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: task.title,
        body: task.description ?? '',
        payload: task.isarId.toString(),
      );
    }
  }

  Future<void> cancelTaskNotification(TaskModel task) async {
    await _localNotifications.cancel(id: task.isarId);
  }

  Future<void> cancelAllTaskNotifications() async {
    await _localNotifications.cancelAll();
    _decrementBadgeCount();
  }
}
