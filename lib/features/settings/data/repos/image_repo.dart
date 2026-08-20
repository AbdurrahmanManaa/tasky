import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:tasky/core/errors/failures.dart';

abstract class ImageRepo {
  Future<Either<Failure, String>> uploadFile({
    required File file,
    required String bucket,
    required String filePath,
    bool upsert = false,
  });

  Future<Either<Failure, void>> deleteFile({
    required String bucket,
    required String filePath,
  });
  Future<Either<Failure, void>> deleteFiles({
    required String bucket,
    required List<String> filePaths,
  });
}
