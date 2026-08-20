import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthFormState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthFormInitial extends AuthFormState {}

class AuthFormLoading extends AuthFormState {}

class AuthFormSuccess extends AuthFormState {}

class AuthNeedsVerification extends AuthFormState {
  final String email;
  final OtpType type;
  AuthNeedsVerification(this.email, this.type);

  @override
  List<Object?> get props => [email, type];
}

class AuthFormError extends AuthFormState {
  final String message;
  AuthFormError(this.message);

  @override
  List<Object?> get props => [message];
}
