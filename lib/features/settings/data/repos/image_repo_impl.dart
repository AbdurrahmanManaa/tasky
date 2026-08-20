import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/core/services/supabase_storage_service.dart';
import 'package:tasky/features/settings/data/repos/image_repo.dart';

class ImageRepoImpl implements ImageRepo {
  final SupabaseStorageService service;

  ImageRepoImpl(this.service);

  @override
  Future<Either<Failure, String>> uploadFile({
    required File file,
    required String bucket,
    required String filePath,
    bool upsert = false,
  }) async {
    try {
      final url = await service.uploadFile(
        file: file,
        bucket: bucket,
        filePath: filePath,
        upsert: upsert,
      );
      return Right(url);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteFile({
    required String bucket,
    required String filePath,
  }) async {
    try {
      await service.deleteFile(bucket: bucket, filePath: filePath);
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteFiles({
    required String bucket,
    required List<String> filePaths,
  }) async {
    try {
      await service.deleteFiles(bucket: bucket, filePaths: filePaths);
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
