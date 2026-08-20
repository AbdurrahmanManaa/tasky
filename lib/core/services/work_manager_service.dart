import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/utils/backend_endpoints.dart';
import 'package:tasky/features/auth/data/repos/auth_repo.dart';
import 'package:tasky/features/settings/data/repos/image_repo.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:workmanager/workmanager.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:developer' as dev;

const String kSyncTaskName = "com.tasky.syncTask";
const String kUniqueSyncTaskIdentifier = "tasky_periodic_sync";

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    switch (taskName) {
      case kSyncTaskName:
        dev.log("Workmanager: Started background sync task");

        WidgetsFlutterBinding.ensureInitialized();

        try {
          final _ = HydratedBloc.storage;
          dev.log(
            "Workmanager Isolate: HydratedStorage was already initialized.",
          );
        } catch (_) {
          try {
            final appDocDir = await getApplicationDocumentsDirectory();
            HydratedBloc.storage = await HydratedStorage.build(
              storageDirectory: HydratedStorageDirectory(appDocDir.path),
            );
            dev.log(
              "Workmanager Isolate: HydratedStorage initialized successfully.",
            );
          } catch (e) {
            dev.log("Workmanager Isolate: HydratedStorage build failed - $e");
          }
        }

        try {
          if (!getIt.isRegistered<IsarService>()) {
            await setupServiceLocator();
          }
        } catch (e) {
          dev.log("Workmanager Isolate: Service locator injection failed - $e");
          return Future.value(false);
        }

        final connectivityResult = await Connectivity().checkConnectivity();
        final hasConnection = connectivityResult.any(
          (result) => result != ConnectivityResult.none,
        );

        if (hasConnection) {
          final isSuccess = await SyncService.performSync();
          dev.log(
            "Workmanager: Background periodic sync success state = $isSuccess",
          );

          if (isSuccess) {
            try {
              if (getIt.isRegistered<SettingsCubit>()) {
                getIt<SettingsCubit>().updateSyncTimestamp(
                  DateTime.now().toUtc(),
                );
                dev.log(
                  "Workmanager Isolate: Synchronized Hydrated Settings timestamp downstream.",
                );
              }
            } catch (e) {
              dev.log(
                "Workmanager Isolate: UI State context update bypassed (App is likely terminated) - $e",
              );
            }
          }
          return Future.value(isSuccess);
        }
    }
    return Future.value(true);
  });
}

class SyncService {
  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher);
  }

  static Future<void> registerSyncTask() async {
    final supabase = Supabase.instance.client;
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null || currentUser.isAnonymous) {
      dev.log(
        "SyncService: Aborting worker setup. No authenticated registered user found.",
      );
      return;
    }

    await Workmanager().registerPeriodicTask(
      kUniqueSyncTaskIdentifier,
      kSyncTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }

  static Future<bool> _checkAndHandleAuthEviction(
    Object exception,
    String userId,
  ) async {
    bool isAuthError = false;

    if (exception is AuthException) {
      if (exception.statusCode == '401' || exception.statusCode == '403') {
        isAuthError = true;
      }
    } else if (exception is PostgrestException) {
      if (exception.code == '401' ||
          exception.code == '403' ||
          exception.code == 'PGRST100') {
        isAuthError = true;
      }
    }

    if (isAuthError) {
      dev.log(
        "SyncService Critical: Detected user eviction from backend server. Forcing local logout.",
      );
      if (getIt.isRegistered<SessionCubit>()) {
        await getIt<SessionCubit>().handleExpiredSession(userId);
      }
      return true;
    }
    return false;
  }

  static Future<bool> performSync() async {
    final isarService = getIt<IsarService>();
    final supabase = getIt<SupabaseClient>();
    final imageRepo = getIt<ImageRepo>();
    final authRepo = getIt<AuthRepo>();

    final isAnonymous = supabase.auth.currentUser?.isAnonymous ?? false;
    if (isAnonymous) {
      dev.log(
        "SyncService: performSync structural cancellation triggered (Guest session).",
      );
      return true;
    }

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;

    await isarService.runLocalLifecycleCleanup(userId);

    bool cleanSyncCompleted = true;

    final tasksToHardDelete = <int>[];
    final tasksToMarkSynced = <int>[];
    final categoriesToHardDelete = <int>[];
    final categoriesToMarkSynced = <int>[];

    try {
      final localUser = await isarService.getLocalUser();
      if (localUser != null && !localUser.isSynced) {
        dev.log("SyncService: Found unsynced user profile mutations.");

        bool localStateChanged = false;

        String getUserFileExt(String? localPath) {
          if (localPath != null && localPath.contains('.')) {
            final ext = localPath.split('.').last.toLowerCase();
            if (ext.isNotEmpty && !ext.contains('/')) return ext;
          }
          return 'jpg';
        }

        String addCacheBuster(String rawUrl) {
          final cleanUrl = rawUrl.split('?').first.split('#').first;
          return '$cleanUrl?t=${DateTime.now().toUtc().millisecondsSinceEpoch}';
        }

        if (localUser.localImagePath == "p_image_removed") {
          try {
            final ext = getUserFileExt(localUser.photoUrl);
            final avatarStoragePath = '$userId/avatar.$ext';

            await imageRepo.deleteFile(
              bucket: BackendEndpoints.imagesBucket,
              filePath: avatarStoragePath,
            );
            localUser.photoUrl = null;
            localUser.localImagePath = null;
            localStateChanged = true;
          } catch (e) {
            dev.log("SyncService: Profile image deletion warning: $e");
            final handled = await _checkAndHandleAuthEviction(e, userId);
            if (handled) return false;
            cleanSyncCompleted = false;
          }
        } else if (localUser.localImagePath != null &&
            !localUser.localImagePath!.startsWith('http')) {
          final localFile = File(localUser.localImagePath!);
          if (await localFile.exists()) {
            final ext = getUserFileExt(localUser.localImagePath);
            final avatarStoragePath = '$userId/avatar.$ext';

            final uploadResult = await imageRepo.uploadFile(
              file: localFile,
              bucket: BackendEndpoints.imagesBucket,
              filePath: avatarStoragePath,
              upsert: true,
            );
            uploadResult.fold(
              (failure) {
                dev.log(
                  "SyncService: User profile avatar upload failed: ${failure.message}",
                );
                cleanSyncCompleted = false;
              },
              (remoteUrl) async {
                localUser.photoUrl = addCacheBuster(remoteUrl);
                localUser.localImagePath = null;
                localStateChanged = true;

                await isarService.saveUser(localUser);
                dev.log(
                  "SyncService: Image uploaded successfully. Remote URL cached: ${localUser.photoUrl}",
                );
              },
            );
          }
        }

        if (cleanSyncCompleted || localStateChanged) {
          final result = await authRepo.updateUser(
            newName: localUser.name,
            newMotivationQuote: localUser.motivationQuote,
            newPhotoUrl: localUser.photoUrl,
            clearPhotoUrl: localUser.photoUrl == null,
          );

          result.fold(
            (failure) async {
              dev.log(
                "SyncService: Failed pushing profile metadata fields: ${failure.message}",
              );
              cleanSyncCompleted = false;
            },
            (updatedUser) async {
              localUser.isSynced = true;
              await isarService.saveUser(localUser);
              dev.log(
                "SyncService: Profile changes fully pushed upstream and saved locally.",
              );
            },
          );
        }
      }

      final allUnsyncedCats = await isarService.getUnsyncedCategories(userId);
      final deletedCatIds = allUnsyncedCats
          .where((c) => c.isDeleted)
          .map((c) => c.id)
          .toSet();

      for (var cat in allUnsyncedCats) {
        try {
          if (cat.isDeleted) {
            await supabase.from('categories').delete().eq('id', cat.id);
            categoriesToHardDelete.add(cat.isarId);
            dev.log("SyncService: Successfully deleted category: ${cat.name}");
          } else {
            await supabase.from('categories').upsert(cat.toJson());
            categoriesToMarkSynced.add(cat.isarId);
            dev.log("SyncService: Successfully upserted category: ${cat.name}");
          }
        } catch (e) {
          dev.log("SyncService: Error syncing category ${cat.name}: $e");
          final handled = await _checkAndHandleAuthEviction(e, userId);
          if (handled) return false;
          cleanSyncCompleted = false;
        }
      }

      final unsyncedTasks = await isarService.getUnsyncedTasks(userId);
      for (var task in unsyncedTasks) {
        final validCategoryIds = task.categoryIds
            .where((id) => !deletedCatIds.contains(id))
            .toList();

        bool attachmentsChanged = false;

        String? extractBucketPath(String? url, String bucketName) {
          if (url == null || url.isEmpty) return null;

          try {
            final uri = Uri.parse(url);
            final pathWithoutQuery = uri.path;

            final bucketMarker = '/$bucketName/';
            if (pathWithoutQuery.contains(bucketMarker)) {
              return pathWithoutQuery.split(bucketMarker).last;
            }
          } catch (e) {
            dev.log("SyncService: Error parsing attachment URL: $e");
          }

          return null;
        }

        if (task.attachments.isNotEmpty) {
          String getAttachmentExtension(Attachment attachment) {
            final local = attachment.localFilePath;
            if (local != null &&
                local != "a_file_removed" &&
                local.contains('.')) {
              final ext = local.split('.').last.toLowerCase();
              if (ext.isNotEmpty && !ext.contains('/')) return ext;
            }

            final name = attachment.name;
            if (name != null && name.contains('.')) {
              final ext = name.split('.').last.toLowerCase();
              if (ext.isNotEmpty && !ext.contains('/')) return ext;
            }

            final url = attachment.fileUrl;
            if (url != null && url.contains('.')) {
              final cleanUrl = url.split('?').first.split('#').first;
              final ext = cleanUrl.split('.').last.toLowerCase();
              if (ext.isNotEmpty && !ext.contains('/')) return ext;
            }

            return 'jpg';
          }

          String addCacheBuster(String rawUrl) {
            final cleanUrl = rawUrl.split('?').first.split('#').first;
            return '$cleanUrl?t=${DateTime.now().toUtc().millisecondsSinceEpoch}';
          }

          final pathsToDelete = <String>[];

          for (var attachment in task.attachments) {
            final localPath = attachment.localFilePath;
            final fileExt = getAttachmentExtension(attachment);
            final attachmentId = attachment.id;

            final originalPath =
                extractBucketPath(
                  attachment.fileUrl,
                  BackendEndpoints.attachmentsBucket,
                ) ??
                '$userId/${task.id}/$attachmentId.$fileExt';

            if (localPath == "a_file_removed" && attachment.id != null) {
              if (originalPath.isNotEmpty) pathsToDelete.add(originalPath);

              attachment.fileUrl = null;
              attachment.localFilePath = null;
              attachmentsChanged = true;
            } else if (localPath != null &&
                localPath != "a_file_removed" &&
                !localPath.startsWith('http')) {
              final localFile = File(localPath);
              if (await localFile.exists()) {
                final uploadResult = await imageRepo.uploadFile(
                  file: localFile,
                  bucket: BackendEndpoints.attachmentsBucket,
                  filePath: originalPath,
                  upsert: true,
                );

                uploadResult.fold(
                  (failure) {
                    dev.log(
                      "SyncService: Attachment upload failed: ${failure.message}",
                    );
                    cleanSyncCompleted = false;
                  },
                  (remoteUrl) {
                    attachment.fileUrl = addCacheBuster(remoteUrl);
                    attachment.localFilePath = null;
                    attachmentsChanged = true;
                    dev.log(
                      "SyncService: Attachment uploaded. URL: ${attachment.fileUrl}",
                    );
                  },
                );
              }
            }
          }

          if (pathsToDelete.isNotEmpty) {
            dev.log("SyncService: Removing paths from storage: $pathsToDelete");
            try {
              await imageRepo.deleteFiles(
                bucket: BackendEndpoints.attachmentsBucket,
                filePaths: pathsToDelete,
              );
              dev.log("SyncService: Storage removal complete");
            } catch (e, stackTrace) {
              dev.log(
                "SyncService: Warning - Storage removal error: $e",
                stackTrace: stackTrace,
              );
            }
          }

          if (attachmentsChanged) {
            final updatedAttachments = List<Attachment>.from(task.attachments)
              ..removeWhere(
                (att) =>
                    att.localFilePath == "a_file_removed" ||
                    (att.localFilePath == null && att.fileUrl == null),
              );

            task.attachments = updatedAttachments;

            await isarService.saveTask(task, userId);
          }
        }

        try {
          await supabase.rpc(
            'sync_task_with_categories',
            params: {
              'p_task_json': task.toJson(),
              'p_category_ids': validCategoryIds,
            },
          );

          if (task.isDeleted) {
            tasksToHardDelete.add(task.isarId);
            dev.log("SyncService: Successfully deleted task: ${task.title}");
          } else {
            tasksToMarkSynced.add(task.isarId);
            dev.log("SyncService: Successfully upserted task: ${task.title}");
          }
        } catch (e) {
          dev.log("SyncService: Error syncing task ${task.title}: $e");
          final handled = await _checkAndHandleAuthEviction(e, userId);
          if (handled) return false;
          cleanSyncCompleted = false;
        }
      }

      if (tasksToHardDelete.isNotEmpty || categoriesToHardDelete.isNotEmpty) {
        await isarService.hardDeleteSyncedItems(
          taskIsarIds: tasksToHardDelete,
          categoryIsarIds: categoriesToHardDelete,
        );
      }

      if (tasksToMarkSynced.isNotEmpty || categoriesToMarkSynced.isNotEmpty) {
        await isarService.finalizeSync(
          taskIdsToMarkSynced: tasksToMarkSynced,
          taskIdsToDelete: [],
          categoryIdsToMarkSynced: categoriesToMarkSynced,
          categoryIdsToDelete: [],
        );
      }
    } catch (e) {
      dev.log("Sync Error: $e");
      final handled = await _checkAndHandleAuthEviction(e, userId);
      if (handled) return false;
      cleanSyncCompleted = false;
    }

    dev.log("SyncService: Completed performSync logic.");
    return cleanSyncCompleted;
  }

  static Future<bool> performImmediatePush() async {
    final supabase = getIt<SupabaseClient>();
    if (supabase.auth.currentUser?.isAnonymous ?? false) {
      dev.log(
        "SyncService: Immediate sync skipped because current user is a guest.",
      );
      return false;
    }

    final isOnline = getIt.isRegistered<SettingsCubit>()
        ? getIt<SettingsCubit>().state.isOnline
        : true;

    if (!isOnline) {
      dev.log("SyncService: Immediate sync aborted - No internet connection.");
      return false;
    }

    dev.log(
      "SyncService: Executing emergency push sync before state change...",
    );
    return await performSync();
  }

  static Future<bool?> pullRemoteDataIfLocalEmpty() async {
    final isarService = getIt<IsarService>();
    final supabase = getIt<SupabaseClient>();

    if (supabase.auth.currentUser?.isAnonymous ?? false) {
      dev.log(
        "SyncService: Pull completely aborted. Guest sessions do not populate.",
      );
      return null;
    }

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      dev.log("SyncService: Pull skipped - No authenticated user found.");
      return null;
    }

    final isOnline = getIt.isRegistered<SettingsCubit>()
        ? getIt<SettingsCubit>().state.isOnline
        : true;

    if (!isOnline) {
      dev.log("SyncService: Pull skipped - No internet connection.");
      return false;
    }

    try {
      final localTaskCount = await isarService.isar.taskModels
          .filter()
          .userIdEqualTo(userId)
          .count();

      final localCategoryCount = await isarService.isar.categoryModels
          .filter()
          .userIdEqualTo(userId)
          .and()
          .isPredefinedEqualTo(false)
          .count();

      if (localTaskCount > 0 || localCategoryCount > 0) {
        dev.log(
          "SyncService: Pull skipped - Local DB already contains user records.",
        );
        return null;
      }

      dev.log(
        "SyncService: Local database is empty. Starting remote data pull...",
      );

      final responses = await Future.wait([
        supabase.from('categories').select().eq('user_id', userId),
        supabase.from('tasks').select().eq('user_id', userId),
        supabase.from('task_categories').select('task_id, category_id'),
      ]);

      final remoteCategoriesRaw = responses[0] as List<dynamic>;
      final remoteTasksRaw = responses[1] as List<dynamic>;
      final remoteJunctionRaw = responses[2] as List<dynamic>;

      final Map<String, List<String>> taskCategoryMap = {};
      for (var row in remoteJunctionRaw) {
        final data = row as Map<String, dynamic>;
        final taskId = data['task_id'] as String;
        final categoryId = data['category_id'] as String;

        taskCategoryMap.putIfAbsent(taskId, () => []).add(categoryId);
      }

      final pulledCategories = remoteCategoriesRaw.map((json) {
        final cat = CategoryModel.fromJson(json as Map<String, dynamic>);
        return cat.copyWith(isSynced: true);
      }).toList();

      final pulledTasks = remoteTasksRaw.map((json) {
        final taskJson = json as Map<String, dynamic>;
        final taskId = taskJson['id'] as String;

        taskJson['category_ids'] = taskCategoryMap[taskId] ?? [];

        final task = TaskModel.fromJson(taskJson);
        return task.copyWith(isSynced: true);
      }).toList();

      if (pulledCategories.isNotEmpty || pulledTasks.isNotEmpty) {
        await isarService.savePulledData(
          tasks: pulledTasks,
          categories: pulledCategories,
        );
        dev.log(
          "SyncService: Successfully pulled ${pulledCategories.length} categories, ${pulledTasks.length} tasks, and reconstructed relationships.",
        );
      } else {
        dev.log("SyncService: No remote data found to pull down for user.");
      }
      return true;
    } catch (e) {
      dev.log("SyncService: Critical error during initial remote pull: $e");
      await _checkAndHandleAuthEviction(e, userId);
      return false;
    }
  }

  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }
}
