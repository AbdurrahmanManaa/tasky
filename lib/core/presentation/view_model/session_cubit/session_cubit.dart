import 'dart:async';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar_community/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';
import 'package:tasky/features/auth/data/repos/auth_repo.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

part 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  final AuthRepo repo;
  final IsarService isarService;
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<UserModel?>? _userSubscription;

  bool _isExplicitSignOut = false;

  UserModel? _cachedUser;

  UserModel? get currentUser => _cachedUser;

  SessionCubit(this.repo, this.isarService) : super(SessionInitial()) {
    _initSession();
  }
  Future<void> _initSession() async {
    final initialSession = Supabase.instance.client.auth.currentSession;

    if (initialSession != null) {
      final supabaseUser = UserModel.fromSupabaseUser(initialSession.user);

      final localUser = await isarService.getLocalUser();

      if (localUser != null && localUser.id != supabaseUser.id) {
        log(
          "SessionCubit: Mismatched local user detected (${localUser.id} != ${supabaseUser.id}). Wiping cache.",
        );
        await isarService.clearUserData(localUser.id);
        _cachedUser = supabaseUser;
      } else {
        _cachedUser = localUser ?? supabaseUser;
      }

      final isAnonymous = initialSession.user.isAnonymous;
      if (isAnonymous) {
        final expirationDate = _cachedUser!.createdAt.add(
          const Duration(days: 30),
        );
        if (DateTime.now().toUtc().isAfter(expirationDate)) {
          await handleExpiredSession(supabaseUser.id);
          return;
        }
      }

      _startUserStream(supabaseUser.id);
      SyncService.registerSyncTask();

      emit(SessionAuthenticated(_cachedUser!, isPullingData: false));

      _backgroundDataPull();
    } else {
      final orphanedLocalUser = await isarService.getLocalUser();
      if (orphanedLocalUser != null) {
        log(
          "SessionCubit: Unauthenticated boot with orphaned local user. Clearing Isar.",
        );
        await isarService.clearUserData(orphanedLocalUser.id);
      }
      emit(const SessionUnauthenticated());
    }

    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      data,
    ) async {
      if (_isExplicitSignOut) return;

      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.passwordRecovery && session != null) {
        final recoveryUser = UserModel.fromSupabaseUser(session.user);
        _cachedUser = recoveryUser;
        emit(SessionPasswordRecovery(recoveryUser));
      } else if (session != null) {
        final authedUser = UserModel.fromSupabaseUser(session.user);

        final localUser = await isarService.getLocalUser();
        if (localUser != null && localUser.id != authedUser.id) {
          await isarService.clearUserData(localUser.id);
          _cachedUser = authedUser;
        } else {
          _cachedUser = localUser ?? authedUser;
        }

        if (_userSubscription == null) {
          _startUserStream(authedUser.id);
        }

        final isAnonymous = session.user.isAnonymous;
        if (isAnonymous) {
          final expirationDate = _cachedUser!.createdAt.add(
            const Duration(days: 30),
          );
          if (DateTime.now().toUtc().isAfter(expirationDate)) {
            await handleExpiredSession(authedUser.id);
            return;
          }
        }

        if (event == AuthChangeEvent.signedIn ||
            event == AuthChangeEvent.tokenRefreshed) {
          SyncService.registerSyncTask();
          emit(SessionAuthenticated(_cachedUser!, isPullingData: false));

          _backgroundDataPull();
        } else {
          emit(SessionAuthenticated(_cachedUser!));
        }
      } else {
        if (state is! SessionUnauthenticated) {
          _stopUserStream();
          if (_cachedUser != null) {
            await isarService.clearUserData(_cachedUser!.id);
          }
          _cachedUser = null;
          emit(const SessionUnauthenticated());
        }
      }
    });
  }

  Future<void> _backgroundDataPull() async {
    if (_cachedUser == null) return;

    final currentSession = Supabase.instance.client.auth.currentSession;
    final isAnonymous = currentSession?.user.isAnonymous ?? false;

    if (isAnonymous) return;

    final now = DateTime.now().toUtc();
    final userCreatedAt = _cachedUser!.createdAt.toUtc();
    final isFreshAccount = now.difference(userCreatedAt).inSeconds < 60;

    if (isFreshAccount) {
      log("SessionCubit: Fresh account detected. Skipping remote data pull.");
      return;
    }

    final localTaskCount = await isarService.isar.taskModels
        .filter()
        .userIdEqualTo(_cachedUser!.id)
        .count();

    final localCategoryCount = await isarService.isar.categoryModels
        .filter()
        .userIdEqualTo(_cachedUser!.id)
        .and()
        .isPredefinedEqualTo(false)
        .count();

    if (localTaskCount > 0 || localCategoryCount > 0) {
      log("SessionCubit: Local DB already populated. Bypassing pull UI state.");
      return;
    }

    emit(SessionAuthenticated(_cachedUser!, isPullingData: true));

    final pullSuccess = await SyncService.pullRemoteDataIfLocalEmpty();

    if (_isExplicitSignOut) return;

    if (pullSuccess == false) {
      emit(
        SessionAuthenticated(
          _cachedUser!,
          isPullingData: false,
          syncError: 'messages.data_fetched_failed'.tr(),
        ),
      );
    } else {
      emit(SessionAuthenticated(_cachedUser!, isPullingData: false));
    }
  }

  Future<void> handleExpiredSession(String userId) async {
    _isExplicitSignOut = true;
    _stopUserStream();

    try {
      await SyncService.cancelAll();
    } catch (_) {}

    try {
      await NotificationService().cancelAllTaskNotifications();
    } catch (_) {}

    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {}

    try {
      await isarService.clearUserData(userId);
    } catch (_) {}

    _cachedUser = null;
    _isExplicitSignOut = false;
    emit(
      const SessionUnauthenticated(
        message: 'Guest session expired and data has been cleaned up.',
      ),
    );
  }

  void _startUserStream(String userId) {
    _userSubscription?.cancel();

    _userSubscription = isarService.watchUser(userId).listen((updatedUser) {
      if (updatedUser != null && !_isExplicitSignOut) {
        _cachedUser = updatedUser;
        final currentPullState = state is SessionAuthenticated
            ? (state as SessionAuthenticated).isPullingData
            : false;
        emit(
          SessionAuthenticated(updatedUser, isPullingData: currentPullState),
        );
      }
    });
  }

  void _stopUserStream() {
    _userSubscription?.cancel();
    _userSubscription = null;
  }

  Future<void> clearUserTasksAndCategories() async {
    final user = currentUser;
    if (user == null) return;

    emit(SessionLoading());

    try {
      await NotificationService().cancelAllTaskNotifications();
      await isarService.clearTasksAndCategories(user.id);
      emit(
        SessionAuthenticated(
          user,
          message: 'Tasks and categories cleared successfully.',
        ),
      );
    } catch (e) {
      emit(SessionError(e.toString()));
      emit(SessionAuthenticated(user));
    }
  }

  Future<void> deleteAccount() async {
    final userId = currentUser?.id;
    if (userId == null) return;

    bool isGuestSession = false;
    if (state is SessionAuthenticated) {
      isGuestSession = (state as SessionAuthenticated).isGuest;
    }

    emit(SessionLoading());
    _isExplicitSignOut = true;
    _stopUserStream();

    try {
      await SyncService.performImmediatePush();

      final result = await repo.deleteAccount();
      await result.fold(
        (f) async {
          _isExplicitSignOut = false;
          _startUserStream(userId);
          emit(SessionError(f.message));
          if (currentUser != null) emit(SessionAuthenticated(currentUser!));
        },
        (_) async {
          try {
            await SyncService.cancelAll();
          } catch (_) {}

          try {
            await NotificationService().cancelAllTaskNotifications();
          } catch (_) {}

          await isarService.clearUserData(userId);
          emit(
            SessionUnauthenticated(
              message: isGuestSession
                  ? 'Guest session reset successfully.'
                  : 'Your account has been permanently deleted.',
            ),
          );
          _isExplicitSignOut = false;
        },
      );
    } catch (e) {
      _isExplicitSignOut = false;
      _startUserStream(userId);
      emit(SessionError(e.toString()));
      if (currentUser != null) emit(SessionAuthenticated(currentUser!));
    }
  }

  Future<void> signOut() async {
    final userId = currentUser?.id;
    if (userId == null) return;

    emit(SessionLoading());
    _isExplicitSignOut = true;
    _stopUserStream();

    try {
      await SyncService.performImmediatePush();

      final result = await repo.signOut();
      result.fold(
        (f) {
          _isExplicitSignOut = false;
          _startUserStream(currentUser!.id);
          emit(SessionError(f.message));
          if (currentUser != null) emit(SessionAuthenticated(currentUser!));
        },
        (_) async {
          try {
            await SyncService.cancelAll();
          } catch (_) {}

          try {
            await NotificationService().cancelAllTaskNotifications();
          } catch (_) {}

          await isarService.clearUserData(userId);

          _cachedUser = null;
          emit(
            const SessionUnauthenticated(message: 'Signed out successfully.'),
          );
          _isExplicitSignOut = false;
        },
      );
    } catch (e) {
      _isExplicitSignOut = false;
      _startUserStream(currentUser!.id);
      emit(SessionError(e.toString()));
      if (currentUser != null) emit(SessionAuthenticated(currentUser!));
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    _stopUserStream();
    return super.close();
  }
}
