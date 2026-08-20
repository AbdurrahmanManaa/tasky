part of 'profile_cubit.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {}

final class ProfileFormModifiedStatus extends ProfileState {
  final bool isModified;
  const ProfileFormModifiedStatus({required this.isModified});

  @override
  List<Object?> get props => [isModified];
}

class ProfileUpdated extends ProfileState {
  final UserModel user;
  final bool isAvatarOnly;
  const ProfileUpdated(this.user, {this.isAvatarOnly = false});

  @override
  List<Object?> get props => [user, isAvatarOnly];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
