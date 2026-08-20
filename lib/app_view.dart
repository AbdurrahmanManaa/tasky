import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:privacy_screen/privacy_screen.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/helpers/config_loading.dart';
import 'package:tasky/core/helpers/on_generate_route.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:tasky/core/presentation/views/change_password_view.dart';
import 'package:tasky/core/presentation/views/main_view.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/widgets/quick_add_task_modal_sheet.dart';
import 'package:tasky/features/auth/presentation/views/signin_view.dart';
import 'package:tasky/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/views/task_form_view.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class AppView extends StatefulWidget {
  const AppView({super.key});

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  final QuickActions _quickActions = const QuickActions();
  bool _isInitialNavDone = false;

  @override
  void initState() {
    super.initState();
    _setupNotificationActionListener();
    _checkColdStartNotification();
    _setupQuickActions();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final initialHideContent = context
          .read<SettingsCubit>()
          .state
          .hideContent;
      _applyPrivacyScreen(initialHideContent);
    });
  }

  Future<void> _applyPrivacyScreen(bool hide) async {
    try {
      if (hide) {
        await PrivacyScreen.instance.enable(
          androidOptions: const PrivacyAndroidOptions(enableSecure: true),
          backgroundColor: const Color(0xFF181818),
        );
      } else {
        await PrivacyScreen.instance.disable();
      }
    } catch (e) {
      debugPrint("Failed to toggle privacy screen: $e");
    }
  }

  void _setupQuickActions() {
    _quickActions.initialize((String shortcutType) {
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;

      if (shortcutType == 'action_add_task') {
        navigator.pushNamed(TaskFormView.routeName);
      } else if (shortcutType == 'action_quick_add') {
        final context = navigator.overlay?.context;
        if (context != null) {
          QuickAddTaskModalSheet.show(context);
        }
      }
    });

    _quickActions.setShortcutItems(<ShortcutItem>[
      const ShortcutItem(
        type: 'action_add_task',
        localizedTitle: 'Add New Task',
        icon: 'add_new_task_icon',
      ),
      const ShortcutItem(
        type: 'action_quick_add',
        localizedTitle: 'Quick Add Task',
        icon: 'quick_add_task_icon',
      ),
    ]);
  }

  void _setupNotificationActionListener() {
    NotificationService().onActionClick = (String? actionId, String? payload) {
      _handleNotificationAction(actionId: actionId, payload: payload);
    };
  }

  Future<void> _handleNotificationAction({
    required String? actionId,
    required String? payload,
  }) async {
    if (payload == null) return;

    final int? isarId = int.tryParse(payload);
    if (isarId == null) return;

    try {
      if (actionId == 'action_complete' || actionId == 'action_snooze') {
        log(
          "Action button trigger '$actionId' skipped in foreground (handled via Isolate).",
        );
        return;
      }

      final isarService = getIt<IsarService>();
      final TaskModel? fullTaskModel = await isarService.getTaskById(isarId);

      if (fullTaskModel == null) {
        log(
          "Notification Click Warning: Task record not found for Isar ID: $isarId",
        );
        return;
      }

      navigatorKey.currentState?.pushNamed(
        TaskFormView.routeName,
        arguments: fullTaskModel,
      );
    } catch (e) {
      log("Error handling notification routing: $e");
    }
  }

  Future<void> _checkColdStartNotification() async {
    final String? launchPayload = await NotificationService()
        .getAppLaunchPayload();

    if (launchPayload != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await Future.delayed(const Duration(milliseconds: 250));
        _handleNotificationAction(actionId: null, payload: launchPayload);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = context.watch<SettingsCubit>().state;
    final themeMode = settingsState.themeMode;
    final isOnBoardingSeen = settingsState.isOnBoardingSeen;

    final String initialRoute;
    if (context.read<SessionCubit>().state is SessionAuthenticated) {
      initialRoute = MainView.routeName;
      _isInitialNavDone = true;
    } else {
      initialRoute = isOnBoardingSeen
          ? SignInView.routeName
          : OnBoardingView.routeName;
    }

    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) =>
          previous.hideContent != current.hideContent,
      listener: (context, state) {
        _applyPrivacyScreen(state.hideContent);
      },
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        themeMode: themeMode,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: AppColorScheme.light.background,
          extensions: const [AppColorScheme.light],
          fontFamily: 'Poppins',
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColorScheme.dark.background,
          extensions: const [AppColorScheme.dark],
          fontFamily: 'Poppins',
        ),
        onGenerateRoute: onGenerateRoute,
        initialRoute: initialRoute,
        builder: (nestedContext, child) {
          configLoading(nestedContext);
          final easyLoadingBuilder = EasyLoading.init();

          Widget appContent = BlocListener<SessionCubit, SessionState>(
            listenWhen: (previous, current) {
              final isTypeChanged = previous.runtimeType != current.runtimeType;

              final hasNewAuthMessage =
                  current is SessionAuthenticated && current.message != null;
              final hasNewUnauthMessage =
                  current is SessionUnauthenticated && current.message != null;
              final isError = current is SessionError;
              final isLoading = current is SessionLoading;

              bool syncStateChanged = false;
              if (previous is SessionAuthenticated &&
                  current is SessionAuthenticated) {
                syncStateChanged =
                    previous.isPullingData != current.isPullingData ||
                    previous.syncError != current.syncError ||
                    previous.message != current.message;
              }

              return isTypeChanged ||
                  hasNewAuthMessage ||
                  hasNewUnauthMessage ||
                  isError ||
                  isLoading ||
                  syncStateChanged;
            },
            listener: (listenerContext, state) {
              final navigator = navigatorKey.currentState;

              if (state is SessionLoading) {
                EasyLoading.show();
                return;
              }

              if (state is SessionAuthenticated && state.isPullingData) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  EasyLoading.show(status: 'messages.data_fetching'.tr());
                });
              }

              if (state is SessionError) {
                EasyLoading.dismiss();
                buildSnackbar(listenerContext, state.message, isError: true);
                return;
              }

              if (state is SessionAuthenticated && state.syncError != null) {
                buildSnackbar(listenerContext, state.syncError!, isError: true);
              }

              if (state is SessionAuthenticated && state.message != null) {
                buildSnackbar(listenerContext, state.message!);
              }

              if (navigator == null) return;

              if (state is SessionPasswordRecovery) {
                EasyLoading.dismiss();
                _isInitialNavDone = true;
                navigator.pushNamedAndRemoveUntil(
                  ChangePasswordView.routeName,
                  (route) => false,
                );
              } else if (state is SessionAuthenticated) {
                if (!state.isPullingData) {
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    await Future.delayed(const Duration(milliseconds: 600));
                    EasyLoading.dismiss();
                  });
                }
                if (!_isInitialNavDone) {
                  _isInitialNavDone = true;
                  navigator.pushNamedAndRemoveUntil(
                    MainView.routeName,
                    (route) => false,
                  );
                }
              } else if (state is SessionUnauthenticated) {
                EasyLoading.dismiss();
                _isInitialNavDone = false;
                context.read<SettingsCubit>().clearSession();
                if (state.message != null) {
                  buildSnackbar(listenerContext, state.message!);
                }
                navigator.pushNamedAndRemoveUntil(
                  SignInView.routeName,
                  (route) => false,
                );
              }
            },
            child: child,
          );

          return easyLoadingBuilder(nestedContext, appContent);
        },
      ),
    );
  }
}
