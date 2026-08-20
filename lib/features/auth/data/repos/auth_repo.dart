import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';

abstract class AuthRepo {
  Future<Either<Failure, UserModel>> signInAnonymously();
  Future<Either<Failure, UserModel>> signUp({
    required String email,
    required String password,
    required String name,
    String? motivationQuote,
  });
  Future<Either<Failure, UserModel>> signIn({
    required String email,
    required String password,
  });
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, UserModel>> updateUser({
    String? newName,
    String? newEmail,
    String? newPassword,
    String? newMotivationQuote,
    String? newPhotoUrl,
    bool clearPhotoUrl = false,
  });
  Future<Either<Failure, void>> resetPassword({required String email});
  Future<Either<Failure, void>> resendOtp({
    required String email,
    required OtpType type,
  });
  Future<Either<Failure, UserModel>> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  });
  Future<Either<Failure, void>> deleteAccount();
}
