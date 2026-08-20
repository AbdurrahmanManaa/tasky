import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/supabase_auth_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';
import 'package:tasky/features/auth/data/repos/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final SupabaseAuthService service;
  final IsarService isarService;
  AuthRepoImpl(this.service, this.isarService);

  @override
  Future<Either<Failure, UserModel>> signInAnonymously() async {
    try {
      final user = await service.signInAnonymously();
      await isarService.saveUser(user);
      return Right(user);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signUp({
    required String email,
    required String password,
    required String name,
    String? motivationQuote,
  }) async {
    try {
      final user = await service.signUp(
        email: email,
        password: password,
        name: name,
        motivationQuote: motivationQuote,
      );
      await isarService.saveUser(user);
      return Right(user);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final user = await service.signIn(email: email, password: password);
      await isarService.saveUser(user);
      return Right(user);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await SyncService.cancelAll();
      await service.signOut();
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> updateUser({
    String? newName,
    String? newEmail,
    String? newPassword,
    String? newMotivationQuote,
    String? newPhotoUrl,
    bool clearPhotoUrl = false,
  }) async {
    try {
      final user = await service.updateUser(
        newName: newName,
        newEmail: newEmail,
        newPassword: newPassword,
        newMotivationQuote: newMotivationQuote,
        newPhotoUrl: newPhotoUrl,
        clearPhotoUrl: clearPhotoUrl,
      );
      final cachedUser = await isarService.getLocalUser();
      if (cachedUser != null && cachedUser.id == user.id) {
        if (cachedUser.localImagePath == "p_image_removed") {
          user.localImagePath = null;
          user.photoUrl = null;
        } else {
          user.localImagePath = cachedUser.localImagePath;
        }
      }

      if (clearPhotoUrl) {
        user.photoUrl = null;
      }

      await isarService.saveUser(user);
      return Right(user);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({required String email}) async {
    try {
      await service.resetPassword(email: email);
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resendOtp({
    required String email,
    required OtpType type,
  }) async {
    try {
      await service.resendOtp(email: email, type: type);
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserModel>> verifyOtp({
    required String email,
    required String token,
    required OtpType type,
  }) async {
    try {
      final user = await service.verifyOtp(
        email: email,
        token: token,
        type: type,
      );
      await isarService.saveUser(user);
      return Right(user);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await service.callRpc('delete_user');
      await service.signOut();
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
