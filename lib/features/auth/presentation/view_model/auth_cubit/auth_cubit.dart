import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/features/auth/data/repos/auth_repo.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthFormState> {
  final AuthRepo repo;

  AuthCubit(this.repo) : super(AuthFormInitial());

  Future<void> signInAnonymously() async {
    emit(AuthFormLoading());

    final result = await repo.signInAnonymously();

    result.fold(
      (failure) => emit(AuthFormError(failure.message)),
      (user) => emit(AuthFormSuccess()),
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    String? motivationQuote,
  }) async {
    emit(AuthFormLoading());

    final result = await repo.signUp(
      email: email,
      password: password,
      name: name,
      motivationQuote: motivationQuote,
    );

    result.fold(
      (failure) => emit(AuthFormError(failure.message)),

      (user) => emit(AuthNeedsVerification(email, OtpType.signup)),
    );
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(AuthFormLoading());

    final result = await repo.signIn(email: email, password: password);

    result.fold((failure) {
      if (failure.message.contains('Email not confirmed')) {
        emit(AuthNeedsVerification(email, OtpType.signup));
      } else {
        emit(AuthFormError(failure.message));
      }
    }, (user) => emit(AuthFormSuccess()));
  }

  Future<void> updateUser({
    String? newName,
    String? newEmail,
    String? newPassword,
    String? newMotivationQuote,
    String? newPhotoUrl,
  }) async {
    emit(AuthFormLoading());
    final result = await repo.updateUser(
      newName: newName,
      newEmail: newEmail,
      newPassword: newPassword,
      newMotivationQuote: newMotivationQuote,
      newPhotoUrl: newPhotoUrl,
    );

    result.fold((failure) => emit(AuthFormError(failure.message)), (_) {
      if (newEmail != null && newEmail.trim().isNotEmpty) {
        emit(AuthNeedsVerification(newEmail.trim(), OtpType.emailChange));
      } else {
        emit(AuthFormSuccess());
      }
    });
  }

  Future<void> resetPassword({required String email}) async {
    emit(AuthFormLoading());
    final result = await repo.resetPassword(email: email);
    result.fold(
      (failure) => emit(AuthFormError(failure.message)),
      (_) => emit(AuthNeedsVerification(email, OtpType.recovery)),
    );
  }

  Future<void> resendOtp({required String email, required OtpType type}) async {
    emit(AuthFormLoading());
    final result = await repo.resendOtp(email: email, type: type);
    result.fold(
      (failure) => emit(AuthFormError(failure.message)),
      (_) => emit(AuthNeedsVerification(email, type)),
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    emit(AuthFormLoading());
    final result = await repo.verifyOtp(email: email, token: token, type: type);
    result.fold(
      (failure) => emit(AuthFormError(failure.message)),
      (user) => emit(AuthFormSuccess()),
    );
  }
}
