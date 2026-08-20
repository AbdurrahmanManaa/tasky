import 'dart:developer';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';

class SupabaseAuthService {
  final SupabaseClient supabase;
  SupabaseAuthService(this.supabase);

  Future<UserModel> signInAnonymously() async {
    try {
      final response = await supabase.auth.signInAnonymously();
      final user = response.user;

      if (user == null) {
        throw CustomException('Anonymous sign in failed: User data is empty.');
      }

      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (e) {
      log(
        'Auth Exception in SupabaseAuthService.signInAnonymously: ${e.toString()}',
      );
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.signInAnonymously: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    String? motivationQuote,
  }) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'motivation_quote': motivationQuote},
      );
      final user = response.user;

      if (user == null) {
        throw CustomException('Sign up failed: User data is empty.');
      }

      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (e) {
      log('Auth Exception in SupabaseAuthService.signUp: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.signUp: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;

      if (user == null) {
        throw CustomException('Sign in failed: User data is empty.');
      }

      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (e) {
      log('Auth Exception in SupabaseAuthService.signIn: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.signIn: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> signOut() async {
    try {
      await supabase.auth.signOut(scope: SignOutScope.global);
    } on AuthRetryableFetchException catch (e) {
      log(
        'Offline detected during sign-out. Clearing local session only: ${e.message}',
      );
      await supabase.auth.signOut(scope: SignOutScope.local);
    } on AuthException catch (e) {
      log('Auth Exception in SupabaseAuthService.signOut: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log(
        'Network exception in SupabaseAuthService.signOut, clearing local: $e',
      );
      try {
        await supabase.auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        throw CustomException('Failed to clear local session.');
      }
    }
  }

  Future<UserModel> updateUser({
    String? newName,
    String? newEmail,
    String? newPassword,
    String? newMotivationQuote,
    String? newPhotoUrl,
    bool clearPhotoUrl = false,
  }) async {
    final Map<String, dynamic> data = {};

    if (newName != null) data['name'] = newName;
    if (newMotivationQuote != null) {
      data['motivation_quote'] = newMotivationQuote;
    }
    if (clearPhotoUrl || (newPhotoUrl != null && newPhotoUrl.isEmpty)) {
      data['photo_url'] = null;
    } else if (newPhotoUrl != null) {
      data['photo_url'] = newPhotoUrl;
    }
    try {
      final response = await supabase.auth.updateUser(
        UserAttributes(email: newEmail, password: newPassword, data: data),
      );

      final user = response.user;

      if (user == null) {
        throw CustomException('Update user failed: User data is empty.');
      }

      final updatedModel = UserModel.fromSupabaseUser(user);

      if (clearPhotoUrl) {
        updatedModel.photoUrl = null;
      }

      return updatedModel;
    } on AuthException catch (e) {
      log('Auth Exception in SupabaseAuthService.updateUser: ${e.toString()}');
      if (e.message.contains('email_exists') || e.statusCode == '422') {
        throw CustomException('This email is already registered.');
      }
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.updateUser: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> resetPassword({required String email}) async {
    try {
      await supabase.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      log(
        'Auth Exception in SupabaseAuthService.resetPassword: ${e.toString()}',
      );
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.resetPassword: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> resendOtp({required String email, required OtpType type}) async {
    try {
      await supabase.auth.resend(email: email, type: type);
    } on AuthException catch (e) {
      log('Auth Exception in SupabaseAuthService.resendOtp: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.resendOtp: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<UserModel> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    try {
      final response = await supabase.auth.verifyOTP(
        email: email,
        token: token,
        type: type,
      );

      final user = response.user;

      if (user == null) {
        throw CustomException('Verify OTP failed: User data is empty.');
      }
      return UserModel.fromSupabaseUser(user);
    } on AuthException catch (e) {
      log('Auth Exception in SupabaseAuthService.verifyOtp: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseAuthService.verifyOtp: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> callRpc(
    String functionName, {
    Map<String, dynamic>? params,
  }) async {
    try {
      await supabase.rpc(functionName, params: params);
    } catch (e) {
      throw CustomException(e.toString());
    }
  }
}
