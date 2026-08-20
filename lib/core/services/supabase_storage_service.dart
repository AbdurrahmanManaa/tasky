import 'dart:developer';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/errors/exceptions.dart';

class SupabaseStorageService {
  final SupabaseClient supabase;
  SupabaseStorageService(this.supabase);

  Future<String> uploadFile({
    required File file,
    required String bucket,
    required String filePath,
    bool upsert = false,
  }) async {
    try {
      await supabase.storage
          .from(bucket)
          .upload(
            filePath,
            file,
            fileOptions: FileOptions(cacheControl: '0', upsert: upsert),
          );

      final publicUrl = supabase.storage.from(bucket).getPublicUrl(filePath);

      return '$publicUrl?t=${DateTime.now().toUtc().millisecondsSinceEpoch}';
    } on StorageException catch (e) {
      log(
        'Storage Exception in SupabaseStorageService.uploadFile: ${e.toString()}',
      );
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseStorageService.uploadFile: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }

  Future<void> deleteFile({
    required String bucket,
    required String filePath,
  }) async {
    return deleteFiles(bucket: bucket, filePaths: [filePath]);
  }

  Future<void> deleteFiles({
    required String bucket,
    required List<String> filePaths,
  }) async {
    if (filePaths.isEmpty) return;

    try {
      await supabase.storage.from(bucket).remove(filePaths);
    } on StorageException catch (e) {
      log(
        'Storage Exception in SupabaseStorageService.deleteFiles: ${e.toString()}',
      );
      throw CustomException(e.message);
    } catch (e) {
      log('Exception in SupabaseStorageService.deleteFiles: $e');
      throw CustomException('An unexpected error occurred.');
    }
  }
}
