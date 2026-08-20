import 'package:dartz/dartz.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/data/repos/task_repo.dart';

class TaskRepoImpl implements TaskRepo {
  final IsarService isarService;

  TaskRepoImpl(this.isarService);

  @override
  Either<Failure, Stream<TaskModel?>> watchTaskById(int id) {
    try {
      final stream = isarService.isar.taskModels.watchObject(
        id,
        fireImmediately: true,
      );
      return Right(stream);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskModel>> saveTask(
    TaskModel task,
    String userId,
  ) async {
    try {
      final savedTask = await isarService.saveTask(task, userId);
      SyncService.performImmediatePush();
      return Right(savedTask);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskModel?>> getTaskById(int id) async {
    try {
      final task = await isarService.getTaskById(id);
      return Right(task);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> softDeleteTask(int id) async {
    try {
      await isarService.softDeleteTask(id);
      SyncService.performImmediatePush();
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(int id) async {
    try {
      await isarService.markTaskForPermanentDelete(id);
      SyncService.performImmediatePush();
      return const Right(null);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Either<Failure, Stream<List<TaskModel>>> watchTasks(
    String userId, {
    bool isTrashed = false,
  }) {
    try {
      final stream = isarService.watchTasks(userId, isTrashed: isTrashed);
      return Right(stream);
    } on CustomException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
