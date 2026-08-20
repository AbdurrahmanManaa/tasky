import 'dart:developer';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:tasky/core/errors/exceptions.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:uuid/uuid.dart';

class IsarService {
  static late Isar _isar;

  Isar get isar => _isar;

  Future<void> initialize() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      _isar = await Isar.open([
        UserModelSchema,
        TaskModelSchema,
        CategoryModelSchema,
      ], directory: dir.path);

      ensureSystemCategories().catchError((e) => log("Seed failed: $e"));
    } else {
      _isar = Isar.getInstance()!;
    }
  }

  Future<void> runLocalLifecycleCleanup(String userId) async {
    try {
      await isar.writeTxn(() async {
        final now = DateTime.now().toUtc();
        final sevenDaysAgo = now.subtract(const Duration(days: 7));
        final thirtyDaysAgo = now.subtract(const Duration(days: 30));

        final expiredCompletedTasks = await isar.taskModels
            .filter()
            .userIdEqualTo(userId)
            .isCompletedEqualTo(true)
            .isTrashedEqualTo(false)
            .isDeletedEqualTo(false)
            .updatedAtLessThan(sevenDaysAgo)
            .findAll();

        for (var task in expiredCompletedTasks) {
          await isar.taskModels.put(
            task.copyWith(
              isTrashed: true,
              trashedAt: now,
              isSynced: false,
              updatedAt: now,
            ),
          );
        }

        final expiredTrashTasks = await isar.taskModels
            .filter()
            .userIdEqualTo(userId)
            .isTrashedEqualTo(true)
            .isDeletedEqualTo(false)
            .trashedAtLessThan(thirtyDaysAgo)
            .findAll();

        for (var task in expiredTrashTasks) {
          await isar.taskModels.put(
            task.copyWith(isDeleted: true, isSynced: false, updatedAt: now),
          );
        }
      });
      log("IsarService: Completed local offline lifecycle verification task.");
    } catch (e) {
      log("IsarService Error: local cleanup lifecycle pass failed - $e");
    }
  }

  Future<void> savePulledData({
    required List<TaskModel> tasks,
    required List<CategoryModel> categories,
  }) async {
    try {
      await isar.writeTxn(() async {
        await isar.categoryModels.putAll(categories);

        for (var task in tasks) {
          var updatedTask = task;

          if (task.categoryIds.isNotEmpty) {
            final List<int> localIsarIds = [];

            for (String remoteUuid in task.categoryIds) {
              final matchedCategory = await isar.categoryModels
                  .filter()
                  .idEqualTo(remoteUuid)
                  .findFirst();

              if (matchedCategory != null) {
                localIsarIds.add(matchedCategory.isarId);
              }
            }

            updatedTask = task.copyWith(categoryIsarIds: localIsarIds);
          }

          await isar.taskModels.put(updatedTask);
        }
      });
    } on IsarError catch (e) {
      log('Isar Error in savePulledData: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in savePulledData: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> ensureSystemCategories() async {
    final existingCount = await isar.categoryModels
        .filter()
        .isPredefinedEqualTo(true)
        .count();

    if (existingCount == 0) {
      final categories = predefinedCategories.map((data) {
        return CategoryModel.fromJson(data);
      }).toList();

      await isar.writeTxn(() => isar.categoryModels.putAll(categories));
    }
  }

  Future<List<TaskModel>> getUnsyncedTasks(String userId) async {
    return await isar.taskModels
        .filter()
        .userIdEqualTo(userId)
        .isSyncedEqualTo(false)
        .findAll();
  }

  Future<List<CategoryModel>> getUnsyncedCategories(String userId) async {
    return await isar.categoryModels
        .filter()
        .userIdEqualTo(userId)
        .isSyncedEqualTo(false)
        .and()
        .isPredefinedEqualTo(false)
        .findAll();
  }

  Future<void> finalizeSync({
    required List<int> taskIdsToMarkSynced,
    required List<int> taskIdsToDelete,
    required List<int> categoryIdsToMarkSynced,
    required List<int> categoryIdsToDelete,
  }) async {
    await isar.writeTxn(() async {
      if (taskIdsToMarkSynced.isNotEmpty) {
        final tasks = await isar.taskModels.getAll(taskIdsToMarkSynced);
        for (var t in tasks.whereType<TaskModel>()) {
          final updatedTask = t.copyWith(isSynced: true);
          await isar.taskModels.put(updatedTask);
        }
      }
      await isar.taskModels.deleteAll(taskIdsToDelete);

      if (categoryIdsToMarkSynced.isNotEmpty) {
        final categories = await isar.categoryModels.getAll(
          categoryIdsToMarkSynced,
        );
        for (var c in categories.whereType<CategoryModel>()) {
          final updatedCategory = c.copyWith(isSynced: true);
          await isar.categoryModels.put(updatedCategory);
        }
      }
      await isar.categoryModels.deleteAll(categoryIdsToDelete);
    });
  }

  Future<void> hardDeleteSyncedItems({
    required List<int> taskIsarIds,
    required List<int> categoryIsarIds,
  }) async {
    try {
      await isar.writeTxn(() async {
        if (taskIsarIds.isNotEmpty) {
          await isar.taskModels.deleteAll(taskIsarIds);
        }
        if (categoryIsarIds.isNotEmpty) {
          await isar.categoryModels.deleteAll(categoryIsarIds);
        }
      });
    } catch (e) {
      log('Exception in hardDeleteSyncedItems: $e');
    }
  }

  Future<UserModel?> getLocalUser() async {
    return await isar.userModels.where().findFirst();
  }

  Future<void> saveUser(UserModel user) async {
    try {
      await isar.writeTxn(() async {
        final existing = await isar.userModels
            .filter()
            .idEqualTo(user.id)
            .findFirst();
        var updatedUser = user;
        if (existing != null) {
          updatedUser = user.copyWith(
            isarId: existing.isarId,
            localImagePath: user.localImagePath,
          );
        }
        await isar.userModels.put(updatedUser);
      });
    } on IsarError catch (e) {
      log('Isar Error in saveUser: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in saveUser: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<TaskModel> saveTask(TaskModel task, String userId) async {
    try {
      late TaskModel finalSavedTask;
      await isar.writeTxn(() async {
        final now = DateTime.now().toUtc();

        final bool isNew =
            task.isarId == Isar.autoIncrement || task.isarId == 0;

        final updatedSubtasks = task.subtasks.map((subtask) {
          final isSubtaskNew = subtask.id == null || subtask.id!.isEmpty;
          return subtask.copyWith(
            id: isSubtaskNew ? const Uuid().v4() : subtask.id,
            createdAt: isSubtaskNew
                ? (subtask.createdAt ?? now)
                : subtask.createdAt,
            editedAt: subtask.editedAt,
          );
        }).toList();

        final updatedAttachments = task.attachments.map((attachment) {
          final isAttachmentNew =
              attachment.id == null || attachment.id!.isEmpty;
          return attachment.copyWith(
            id: isAttachmentNew ? const Uuid().v4() : attachment.id,
            uploadedAt: isAttachmentNew ? now : attachment.uploadedAt,
          );
        }).toList();

        var updatedTask = task.copyWith(
          userId: userId,
          id: isNew ? const Uuid().v4() : task.id,
          createdAt: isNew ? now : task.createdAt,
          updatedAt: now,
          subtasks: updatedSubtasks,
          attachments: updatedAttachments,
          isSynced: false,
        );

        if (updatedTask.categoryIsarIds.isNotEmpty) {
          final categories = await isar.categoryModels.getAll(
            updatedTask.categoryIsarIds,
          );
          final categoriesToUpdate = <CategoryModel>[];
          final List<String> categoryRemoteIds = [];

          for (var category in categories) {
            if (category != null) {
              final copiedCategory = category.copyWith(
                userId: category.isPredefined ? null : userId,
                lastUsedAt: now,
                updatedAt: now,
                isSynced: false,
              );

              categoryRemoteIds.add(copiedCategory.id);
              categoriesToUpdate.add(copiedCategory);
            }
          }

          updatedTask = updatedTask.copyWith(categoryIds: categoryRemoteIds);

          if (categoriesToUpdate.isNotEmpty) {
            await isar.categoryModels.putAll(categoriesToUpdate);
          }
        }

        await isar.taskModels.put(updatedTask);
        finalSavedTask = updatedTask;
      });
      return finalSavedTask;
    } on IsarError catch (e) {
      log('Isar Error in saveTask: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in saveTask: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> saveCategory(CategoryModel category, String userId) async {
    try {
      await isar.writeTxn(() async {
        final now = DateTime.now().toUtc();
        final bool isNew =
            category.isarId == Isar.autoIncrement || category.isarId == 0;

        final updatedCategory = category.copyWith(
          userId: category.isPredefined ? null : userId,
          id: (isNew && !category.isPredefined)
              ? const Uuid().v4()
              : category.id,
          createdAt: isNew ? now : category.createdAt,
          updatedAt: now,
          isSynced: false,
        );

        await isar.categoryModels.put(updatedCategory);
      });
    } on IsarError catch (e) {
      log('Isar Error in saveCategory: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in saveCategory: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> softDeleteTask(int id) async {
    try {
      await isar.writeTxn(() async {
        final task = await isar.taskModels.get(id);
        if (task != null) {
          final updatedTask = task.copyWith(
            isTrashed: true,
            trashedAt: DateTime.now().toUtc(),
            isSynced: false,
            updatedAt: DateTime.now().toUtc(),
          );
          await isar.taskModels.put(updatedTask);
        }
      });
    } on IsarError catch (e) {
      log('Isar Error in softDeleteTask: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in softDeleteTask: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> markTaskForPermanentDelete(int id) async {
    try {
      await isar.writeTxn(() async {
        final task = await isar.taskModels.get(id);
        if (task != null) {
          final updatedTask = task.copyWith(
            isDeleted: true,
            isSynced: false,
            updatedAt: DateTime.now().toUtc(),
          );
          await isar.taskModels.put(updatedTask);
        }
      });
    } on IsarError catch (e) {
      log('Isar Error in markTaskForPermanentDelete: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in markTaskForPermanentDelete: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> markCategoryForPermanentDelete(int id) async {
    try {
      await isar.writeTxn(() async {
        final category = await isar.categoryModels.get(id);
        if (category != null) {
          if (category.isPredefined) {
            throw CustomException('System categories are permanent.');
          }

          final updatedCategory = category.copyWith(
            isDeleted: true,
            isSynced: false,
            updatedAt: DateTime.now().toUtc(),
          );

          await isar.categoryModels.put(updatedCategory);
        }
      });
    } on IsarError catch (e) {
      log('Isar Error in markCategoryForPermanentDelete: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in markCategoryForPermanentDelete: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Stream<UserModel?> watchUser(String userId) {
    try {
      return isar.userModels
          .filter()
          .idEqualTo(userId)
          .watch(fireImmediately: true)
          .map((users) => users.isNotEmpty ? users.first : null);
    } on IsarError catch (e) {
      log('Isar Error in watchUser: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in watchUser: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<TaskModel?> getTaskById(int isarId) async {
    try {
      return await isar.taskModels.get(isarId);
    } on IsarError catch (e) {
      log('Isar Error in getTaskById: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in getTaskById: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Stream<List<TaskModel>> watchTasksForStats(
    String userId,
    DateTime sinceDate,
  ) {
    try {
      return isar.taskModels
          .filter()
          .userIdEqualTo(userId)
          .isDeletedEqualTo(false)
          .createdAtGreaterThan(sinceDate)
          .watch(fireImmediately: true);
    } on IsarError catch (e) {
      log('Isar Error in watchTasksForStats: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in watchTasksForStats: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Stream<List<TaskModel>> watchTasks(String userId, {bool isTrashed = false}) {
    try {
      return isar.taskModels
          .filter()
          .userIdEqualTo(userId)
          .isTrashedEqualTo(isTrashed)
          .isDeletedEqualTo(false)
          .watch(fireImmediately: true)
          .map((taskList) {
            return taskList..sort((a, b) {
              if (a.isCompleted != b.isCompleted) {
                return a.isCompleted ? 1 : -1;
              }

              if (a.isOverdue != b.isOverdue) {
                return a.isOverdue ? -1 : 1;
              }

              if (a.isHighPriority != b.isHighPriority) {
                return a.isHighPriority ? -1 : 1;
              }

              int updateCompare = (b.updatedAt).compareTo(a.updatedAt);
              if (updateCompare != 0) return updateCompare;

              return (b.createdAt).compareTo(a.createdAt);
            });
          });
    } on IsarError catch (e) {
      log('Isar Error in watchTasks: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in watchTasks: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Stream<List<CategoryModel>> watchCategories(String userId) {
    try {
      return isar.categoryModels
          .filter()
          .group((q) => q.userIdEqualTo(userId).or().userIdIsNull())
          .and()
          .isDeletedEqualTo(false)
          .sortByLastUsedAtDesc()
          .thenByName()
          .watch(fireImmediately: true);
    } on IsarError catch (e) {
      log('Isar Error in watchCategories: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in watchCategories: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Stream<bool> watchIsStorageEmpty(String userId) {
    try {
      final tasksStream = isar.taskModels
          .filter()
          .userIdEqualTo(userId)
          .isDeletedEqualTo(false)
          .watch(fireImmediately: true);

      final categoriesStream = isar.categoryModels
          .filter()
          .userIdEqualTo(userId)
          .and()
          .isPredefinedEqualTo(false)
          .and()
          .isDeletedEqualTo(false)
          .watch(fireImmediately: true);

      return Rx.combineLatest2<List<TaskModel>, List<CategoryModel>, bool>(
        tasksStream,
        categoriesStream,
        (tasks, categories) => tasks.isEmpty && categories.isEmpty,
      );
    } on IsarError catch (e) {
      log('Isar Error in watchIsStorageEmpty: ${e.toString()}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in watchIsStorageEmpty: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> _performClearTasksAndCategories(String userId) async {
    final now = DateTime.now().toUtc();

    final userTasks = await isar.taskModels
        .filter()
        .userIdEqualTo(userId)
        .findAll();
    if (userTasks.isNotEmpty) {
      final updatedTasks = userTasks.map((task) {
        return task.copyWith(isDeleted: true, isSynced: false, updatedAt: now);
      }).toList();

      await isar.taskModels.putAll(updatedTasks);
    }

    final userCategories = await isar.categoryModels
        .filter()
        .userIdEqualTo(userId)
        .and()
        .isPredefinedEqualTo(false)
        .findAll();

    if (userCategories.isNotEmpty) {
      final updatedCategories = userCategories.map((category) {
        return category.copyWith(
          isDeleted: true,
          isSynced: false,
          updatedAt: now,
        );
      }).toList();

      await isar.categoryModels.putAll(updatedCategories);
    }
  }

  Future<void> clearTasksAndCategories(String userId) async {
    try {
      await isar.writeTxn(() => _performClearTasksAndCategories(userId));
    } on IsarError catch (e) {
      log('Isar Error in clearTasksAndCategories: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in clearTasksAndCategories: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> clearUserData(String userId) async {
    try {
      await isar.writeTxn(() async {
        await isar.userModels.filter().idEqualTo(userId).deleteAll();

        await isar.taskModels.filter().userIdEqualTo(userId).deleteAll();

        await isar.categoryModels.filter().userIdEqualTo(userId).deleteAll();
      });
    } on IsarError catch (e) {
      log('Isar Error in clearUserData: ${e.message}');
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in clearUserData: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }
}
