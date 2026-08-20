import 'dart:developer';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:tasky/core/helpers/get_mime_from_extension.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:uuid/uuid.dart';

class AttachmentHandler {
  final ImagePicker _picker = ImagePicker();

  static const int globalMaxSizeBytes = 50 * 1024 * 1024;
  static const int maxAvatarSizeBytes = 10 * 1024 * 1024;
  static const int maxImageSizeBytes = 20 * 1024 * 1024;
  static const int maxAudioSizeBytes = 25 * 1024 * 1024;
  static const int maxDocSizeBytes = 50 * 1024 * 1024;

  static const List<String> audioExtensions = [
    'mp3',
    'wav',
    'aac',
    'opus',
    'flac',
    'mid',
    'midi',
    'amr',
  ];

  static const List<String> imageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
    'svg',
  ];

  static const List<String> documentExtensions = [
    'pdf',
    'txt',
    'csv',
    'docx',
    'doc',
    'xlsx',
    'xls',
    'pptx',
    'ppt',
  ];

  static const List<String> allowedExtensions = [
    ...imageExtensions,
    ...documentExtensions,
    ...audioExtensions,
  ];

  static int getMaxSizeBytesForExtension(String ext) {
    final cleanExt = ext.toLowerCase().replaceAll('.', '');
    if (imageExtensions.contains(cleanExt)) return maxImageSizeBytes;
    if (audioExtensions.contains(cleanExt)) return maxAudioSizeBytes;
    if (documentExtensions.contains(cleanExt)) return maxDocSizeBytes;
    return globalMaxSizeBytes;
  }

  Future<String?> pickAndProcessAvatar(
    String userId,
    ImageSource source,
    String? oldPath,
  ) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 100,
      );

      if (pickedFile == null) return null;

      final rawSizeBytes = await File(pickedFile.path).length();
      if (rawSizeBytes > maxAvatarSizeBytes) {
        log(
          "Avatar image exceeds limit (${maxAvatarSizeBytes ~/ (1024 * 1024)} MB).",
        );
        await deleteLocalFile(pickedFile.path);
        return null;
      }

      final dir = await getApplicationDocumentsDirectory();
      final String targetPath = p.join(
        dir.path,
        "profile_${userId}_${DateTime.now().toUtc().millisecondsSinceEpoch}.jpg",
      );

      final compressedPath = await _compressUserAvatar(
        pickedFile.path,
        targetPath,
      );

      if (compressedPath != null) {
        if (oldPath != null) {
          await deleteLocalFile(oldPath);
        }

        await deleteLocalFile(pickedFile.path);

        return compressedPath;
      }
    } catch (e) {
      log("Error processing avatar: $e");
    }
    return null;
  }

  Future<void> pickAndProcessTaskAttachments({
    bool compressImages = true,
    required Function(Attachment attachment) onFileProcessed,
    Function(String fileName, int maxMB)? onFileSkipped,
  }) async {
    try {
      final List<PlatformFile> selectedFiles = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (selectedFiles.isEmpty) return;

      await Future.wait(
        selectedFiles.map((platformFile) async {
          final filePath = platformFile.path;
          if (filePath == null) return;

          final pickedFile = File(filePath);
          final extension = p
              .extension(filePath)
              .toLowerCase()
              .replaceAll('.', '');

          final rawSizeBytes = await pickedFile.length();

          final allowedLimitBytes = getMaxSizeBytesForExtension(extension);

          if (rawSizeBytes > allowedLimitBytes) {
            final maxMB = (allowedLimitBytes / (1024 * 1024)).floor();
            log(
              "Skipped ${platformFile.name}: Exceeds type limit ($maxMB MB).",
            );
            onFileSkipped?.call(platformFile.name, maxMB == 0 ? 1 : maxMB);
            return;
          }

          final isImage = imageExtensions.contains(extension);
          final isAudio = audioExtensions.contains(extension);

          final String finalPath;

          if (isImage) {
            finalPath = compressImages
                ? await _compressTaskImage(pickedFile.path)
                : await _saveFileToAppDir(pickedFile, prefix: "img");
          } else if (isAudio) {
            finalPath = await _saveFileToAppDir(pickedFile, prefix: "audio");
          } else {
            finalPath = await _saveFileToAppDir(pickedFile, prefix: "doc");
          }

          final finalFile = File(finalPath);
          final finalSize = isImage ? await finalFile.length() : rawSizeBytes;

          final attachment = Attachment(
            id: const Uuid().v4(),
            name: p.basename(finalPath),
            mimeType:
                lookupMimeType(finalPath) ??
                (isImage ? 'image/jpeg' : getMimeFromExtension(extension)),
            sizeInBytes: finalSize,
            localFilePath: finalPath,
            uploadedAt: DateTime.now().toUtc(),
          );

          deleteLocalFile(pickedFile.path).ignore();

          onFileProcessed(attachment);
        }),
      );
    } catch (e) {
      log("Error processing task attachments: $e");
    }
  }

  Future<Attachment?> processRecordedAudio(String recordResult) async {
    try {
      final sourceFile = File(recordResult);
      if (!await sourceFile.exists()) return null;

      final rawSizeBytes = await sourceFile.length();

      if (rawSizeBytes > maxAudioSizeBytes) {
        log(
          "Recorded audio exceeds max audio size (${maxAudioSizeBytes ~/ (1024 * 1024)} MB).",
        );
        return null;
      }

      final savedPath = await _saveFileToAppDir(sourceFile, prefix: "audio");
      final ext = p.extension(savedPath).replaceAll('.', '').toLowerCase();

      return Attachment(
        id: const Uuid().v4(),
        name: p.basename(savedPath),
        mimeType: getMimeFromExtension(ext.isEmpty ? 'wav' : ext),
        sizeInBytes: rawSizeBytes,
        localFilePath: savedPath,
        uploadedAt: DateTime.now().toUtc(),
      );
    } catch (e) {
      log("Error processing recorded audio: $e");
      return null;
    }
  }

  Future<String?> _compressUserAvatar(
    String sourcePath,
    String targetPath,
  ) async {
    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      sourcePath,
      targetPath,
      quality: 70,
      minWidth: 512,
      minHeight: 512,
      format: CompressFormat.jpeg,
    );
    return compressedFile?.path;
  }

  Future<String> _compressTaskImage(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final targetPath = p.join(
      dir.path,
      "att_${DateTime.now().toUtc().millisecondsSinceEpoch}.jpg",
    );

    final compressedFile = await FlutterImageCompress.compressAndGetFile(
      sourcePath,
      targetPath,
      quality: 75,
      minWidth: 1920,
      minHeight: 1080,
      format: CompressFormat.jpeg,
    );

    return compressedFile?.path ?? sourcePath;
  }

  Future<String> _saveFileToAppDir(File file, {required String prefix}) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = p.basename(file.path);
    final targetPath = p.join(
      dir.path,
      "${prefix}_${DateTime.now().toUtc().millisecondsSinceEpoch}_$fileName",
    );
    final savedFile = await file.copy(targetPath);
    return savedFile.path;
  }

  Future<void> deleteLocalFile(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      log("Error deleting local file $filePath: $e");
    }
  }
}
