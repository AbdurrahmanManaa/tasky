import 'package:dartz/dartz.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';

abstract class CategoryRepo {
  Future<Either<Failure, void>> saveCategory(
    CategoryModel category,
    String userId,
  );
  Future<Either<Failure, void>> deleteCategory(int id);
  Either<Failure, Stream<List<CategoryModel>>> watchCategories(String userId);
}
