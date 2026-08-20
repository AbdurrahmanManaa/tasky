import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';
import 'package:tasky/core/helpers/attachment_handler.dart';
import 'package:tasky/core/helpers/get_mime_from_extension.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/audio_player_card.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/custom_pro_image_editor.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/pdf_viewer_with_annotations.dart';

class AttachmentViewer {
  static const allowedExtensions = AttachmentHandler.allowedExtensions;

  static const _imageExtensions = AttachmentHandler.imageExtensions;
  static const _audioExtensions = AttachmentHandler.audioExtensions;

  static Future<String?> _resolvePath(Attachment attachment) async {
    final localPath = attachment.localFilePath;

    if (localPath != null &&
        localPath.isNotEmpty &&
        localPath != "a_file_removed") {
      final directFile = File(localPath);
      if (await directFile.exists()) {
        return localPath;
      }

      final fileName = p.basename(localPath);
      final appDir = await getApplicationDocumentsDirectory();
      final resolvedPath = p.join(appDir.path, fileName);
      if (await File(resolvedPath).exists()) {
        return resolvedPath;
      }
    }

    if (attachment.fileUrl != null && attachment.fileUrl!.isNotEmpty) {
      return attachment.fileUrl;
    }

    return null;
  }

  static Future<void> openAttachment(
    BuildContext context,
    Attachment attachment, {
    bool isEditable = false,
    Future<void> Function(File editedFile)? onEdited,
  }) async {
    final String? resolvedPath = await _resolvePath(attachment);

    if (!context.mounted) return;

    if (resolvedPath == null || resolvedPath.isEmpty) {
      debugPrint("No valid local or remote source found for attachment.");
      return;
    }

    final String fileExtension = _extractExtension(
      resolvedPath,
      attachment.mimeType,
    );

    if (!allowedExtensions.contains(fileExtension)) {
      debugPrint("Unsupported file extension: $fileExtension");
      return;
    }

    if (_imageExtensions.contains(fileExtension)) {
      await _openImageWithPhotoView(
        context: context,
        path: resolvedPath,
        isEditable: isEditable,
        onEdited: onEdited,
      );
    } else if (_audioExtensions.contains(fileExtension) ||
        (attachment.mimeType?.startsWith('audio/') ?? false)) {
      await _openAudioPlayer(
        context: context,
        path: resolvedPath,
        title: attachment.name ?? 'Audio Note',
      );
    } else if (fileExtension == 'pdf') {
      await _openPdfViewer(
        context,
        resolvedPath,
        attachment.name ?? 'Document',
        isEditable: isEditable,
        onEdited: onEdited,
      );
    } else {
      await _openOfficeDocument(resolvedPath, mimeType: attachment.mimeType);
    }
  }

  static String _extractExtension(String path, String? mimeType) {
    if (mimeType != null && mimeType.contains('/')) {
      final subtype = mimeType.split('/').last.toLowerCase();

      if (subtype.contains('wordprocessingml') || subtype == 'msword') {
        return 'docx';
      }
      if (subtype.contains('spreadsheetml') || subtype == 'ms-excel') {
        return 'xlsx';
      }
      if (subtype.contains('presentationml') || subtype == 'ms-powerpoint') {
        return 'pptx';
      }
      if (subtype == 'plain') return 'txt';
      if (subtype == 'csv') return 'csv';
      if (subtype == 'pdf') return 'pdf';

      if (subtype == 'mpeg') return 'mp3';
      if (subtype == 'x-wav' || subtype == 'wav') return 'wav';
      if (subtype == 'aac') return 'aac';
      if (subtype == 'opus') return 'opus';
      if (subtype == 'flac') return 'flac';
      if (subtype == 'amr') return 'amr';
      if (subtype == 'midi' || subtype == 'mid') return 'mid';

      if (subtype == 'jpeg') return 'jpg';
      if (subtype == 'png') return 'png';
      if (subtype == 'webp') return 'webp';
      if (subtype == 'gif') return 'gif';
      if (subtype == 'bmp') return 'bmp';
      if (subtype.contains('svg')) return 'svg';

      if (_imageExtensions.contains(subtype)) return subtype;
      if (_audioExtensions.contains(subtype)) return subtype;
    }

    final cleanPath = path.split('?').first.split('#').first;
    final lastSegment = cleanPath.split('/').last;

    if (lastSegment.contains('.')) {
      final ext = lastSegment.split('.').last.toLowerCase();
      if (ext.isNotEmpty) return ext;
    }

    return 'jpg';
  }

  static Future<void> _openAudioPlayer({
    required BuildContext context,
    required String path,
    required String title,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Material(
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: context.color.iconPrimary),
                      onPressed: () => Navigator.of(bottomSheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AudioPlayerCard(filePath: path, fileName: title),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> _openImageWithPhotoView({
    required BuildContext context,
    required String path,
    bool isEditable = false,
    Future<void> Function(File editedFile)? onEdited,
  }) async {
    final bool isRemote =
        path.startsWith('http://') || path.startsWith('https://');

    final ImageProvider imageProvider = isRemote
        ? CachedNetworkImageProvider(path)
        : FileImage(File(path)) as ImageProvider;

    await showDialog(
      context: context,
      useSafeArea: false,
      builder: (dialogContext) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              PhotoView(
                imageProvider: imageProvider,
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2.5,
                heroAttributes: PhotoViewHeroAttributes(tag: path),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 4.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.close,
                            color: context.color.iconPrimary,
                            size: 28,
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                        if (isEditable && onEdited != null)
                          TextButton.icon(
                            icon: Icon(
                              Icons.edit_outlined,
                              color: context.color.iconPrimary,
                              size: 20,
                            ),
                            label: Text(
                              'general.edit'.tr(),
                              style: TextStyle(
                                color: context.color.textPrimary,
                                fontSize: 16,
                              ),
                            ),
                            onPressed: () async {
                              File? localFileToEdit;

                              if (isRemote) {
                                try {
                                  final res = await http.get(Uri.parse(path));
                                  if (res.statusCode == 200) {
                                    final tempDir =
                                        await getTemporaryDirectory();
                                    final file = File(
                                      p.join(
                                        tempDir.path,
                                        'temp_avatar_${DateTime.now().toUtc().millisecondsSinceEpoch}.jpg',
                                      ),
                                    );
                                    await file.writeAsBytes(res.bodyBytes);
                                    localFileToEdit = file;
                                  }
                                } catch (e) {
                                  debugPrint(
                                    "Error downloading image for editor: $e",
                                  );
                                }
                              } else {
                                localFileToEdit = File(path);
                              }

                              if (localFileToEdit == null ||
                                  !localFileToEdit.existsSync()) {
                                return;
                              }

                              if (!dialogContext.mounted) return;

                              final editedFile = await openProImageEditor(
                                dialogContext,
                                localFileToEdit,
                              );

                              if (editedFile != null) {
                                if (dialogContext.mounted) {
                                  Navigator.of(dialogContext).pop();
                                }
                                await onEdited(editedFile);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<File?> openProImageEditor(
    BuildContext context,
    File inputFile,
  ) async {
    File? resultFile;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (editorContext) => CustomProImageEditor(
          inputFile: inputFile,
          onSave: (bytes) async {
            final tempDir = await getTemporaryDirectory();
            final editedPath = p.join(
              tempDir.path,
              'edited_${DateTime.now().toUtc().millisecondsSinceEpoch}.jpg',
            );
            resultFile = await File(editedPath).writeAsBytes(bytes);
            if (editorContext.mounted) {
              Navigator.of(editorContext).pop();
            }
          },
        ),
      ),
    );

    return resultFile;
  }

  static Future<void> _openPdfViewer(
    BuildContext context,
    String path,
    String title, {
    bool isEditable = false,
    Future<void> Function(File editedFile)? onEdited,
  }) async {
    String localPath = path;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      try {
        final response = await http.get(Uri.parse(path));
        if (response.statusCode == 200) {
          final tempDir = await getTemporaryDirectory();
          final file = File(
            p.join(
              tempDir.path,
              'temp_${DateTime.now().toUtc().millisecondsSinceEpoch}.pdf',
            ),
          );
          await file.writeAsBytes(response.bodyBytes);
          localPath = file.path;
        }
      } catch (e) {
        debugPrint("Error downloading PDF: $e");
        return;
      }
    }

    if (!context.mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (viewerContext) => PdfViewerWithAnnotations(
          filePath: localPath,
          title: title,
          isEditable: isEditable,
          onEdited: onEdited,
        ),
      ),
    );
  }

  static Future<void> _openOfficeDocument(
    String path, {
    String? mimeType,
  }) async {
    String localFilePath = path;

    if (path.startsWith('http://') || path.startsWith('https://')) {
      try {
        final response = await http.get(Uri.parse(path));
        if (response.statusCode == 200) {
          final tempDir = await getTemporaryDirectory();

          final cleanPath = path.split('?').first.split('#').first;
          String ext = _extractExtension(cleanPath, mimeType);
          if (ext.isNotEmpty && !ext.startsWith('.')) {
            ext = '.$ext';
          }

          final fileName =
              'doc_${DateTime.now().toUtc().millisecondsSinceEpoch}$ext';
          final file = File(p.join(tempDir.path, fileName));
          await file.writeAsBytes(response.bodyBytes);
          localFilePath = file.path;
        } else {
          debugPrint(
            "Failed to download remote document: ${response.statusCode}",
          );
          return;
        }
      } catch (e) {
        debugPrint("Error downloading remote document: $e");
        return;
      }
    }

    final String ext = _extractExtension(localFilePath, mimeType);
    String? resolvedMime = mimeType ?? getMimeFromExtension(ext);

    if (ext == 'txt' || resolvedMime == 'text/plain') {
      resolvedMime = null;
    }

    final result = await OpenFilex.open(localFilePath, type: resolvedMime);

    if (result.type != ResultType.done) {
      debugPrint("Error opening file with OpenFilex: ${result.message}");
    }
  }
}
