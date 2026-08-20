part of 'session_cubit.dart';

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

class SessionLoading extends SessionState {}

final class SessionInitial extends SessionState {}

final class SessionAuthenticated extends SessionState {
  final UserModel user;
  final String? message;
  final String? syncError;
  final bool isPullingData;

  const SessionAuthenticated(
    this.user, {
    this.message,
    this.syncError,
    this.isPullingData = false,
  });

  bool get isGuest =>
      Supabase.instance.client.auth.currentUser?.isAnonymous ?? false;

  @override
  List<Object?> get props => [user, message, syncError, isPullingData];
}

class SessionError extends SessionState {
  final String message;
  const SessionError(this.message);
  @override
  List<Object?> get props => [message];
}

class SessionPasswordRecovery extends SessionState {
  final UserModel user;
  const SessionPasswordRecovery(this.user);

  @override
  List<Object?> get props => [user];
}

final class SessionUnauthenticated extends SessionState {
  final String? message;

  const SessionUnauthenticated({this.message});

  @override
  List<Object?> get props => [message];
}
