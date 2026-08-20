import 'package:dartz/dartz.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/repos/category_repo.dart';

class CategoryRepoImpl implements CategoryRepo {
  final IsarService isarService;

  CategoryRepoImpl(this.isarService);

  @override
  Future<Either<Failure, void>> saveCategory(
    CategoryModel category,
    String userId,
  ) async {
    try {
      await isarService.saveCategory(category, userId);
      SyncService.performImmediatePush();
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(int id) async {
    try {
      await isarService.markCategoryForPermanentDelete(id);
      SyncService.performImmediatePush();
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Stream<List<CategoryModel>>> watchCategories(String userId) {
    try {
      final stream = isarService.watchCategories(userId);
      return Right(stream);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
