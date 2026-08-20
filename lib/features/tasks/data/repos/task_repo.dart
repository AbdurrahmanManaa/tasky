import 'package:dartz/dartz.dart';
import 'package:tasky/core/errors/failures.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';

abstract class TaskRepo {
  Future<Either<Failure, TaskModel>> saveTask(TaskModel task, String userId);
  Future<Either<Failure, void>> softDeleteTask(int id);
  Future<Either<Failure, void>> deleteTask(int id);
  Either<Failure, Stream<List<TaskModel>>> watchTasks(
    String userId, {
    bool isTrashed = false,
  });
  Future<Either<Failure, TaskModel?>> getTaskById(int id);
  Either<Failure, Stream<TaskModel?>> watchTaskById(int id);
}
