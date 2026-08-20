import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/utils/app_colors.dart';

class PdfViewerWithAnnotations extends StatefulWidget {
  final String filePath;
  final String title;
  final bool isEditable;
  final Future<void> Function(File editedFile)? onEdited;

  const PdfViewerWithAnnotations({
    super.key,
    required this.filePath,
    required this.title,
    required this.isEditable,
    this.onEdited,
  });

  @override
  State<PdfViewerWithAnnotations> createState() =>
      _PdfViewerWithAnnotationsState();
}

class _PdfViewerWithAnnotationsState extends State<PdfViewerWithAnnotations> {
  late PdfViewerController _pdfViewerController;
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  bool _isSaving = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _pdfViewerController = PdfViewerController();
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<void> _handleBackPress() async {
    if (!_hasChanges) {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
      return;
    }

    final bool? shouldDiscard = await buildConfirmationDialog(
      context: context,
      title: 'confirmDialog.discard_changes_title'.tr(),
      content: 'confirmDialog.discard_changes_confirm'.tr(),
      cancelText: 'general.keep_editing'.tr(),
      confirmText: 'general.discard'.tr(),
      confirmColor: context.color.error,
    );

    if (shouldDiscard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _saveAnnotatedPdf() async {
    if (!_hasChanges || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final List<int> bytes = await _pdfViewerController.saveDocument();

      final tempDir = await getTemporaryDirectory();
      final editedPath = p.join(
        tempDir.path,
        'annotated_${DateTime.now().toUtc().millisecondsSinceEpoch}.pdf',
      );

      final editedFile = File(editedPath);
      await editedFile.writeAsBytes(bytes);

      if (mounted) {
        Navigator.of(context).pop();
      }

      await widget.onEdited?.call(editedFile);
    } catch (e) {
      debugPrint('Error saving annotated PDF: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final bool canSave = _hasChanges && !_isSaving;

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackPress();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
            onPressed: _handleBackPress,
          ),
          title: Text(
            widget.title,
            style: TextStyle(fontSize: 16, color: colors.textPrimary),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.save, color: canSave ? colors.primary : null),
              onPressed: canSave ? _saveAnnotatedPdf : null,
            ),
          ],
        ),
        body: SfPdfViewer.file(
          File(widget.filePath),
          key: _pdfViewerKey,
          controller: _pdfViewerController,
          enableTextSelection: true,
          onAnnotationAdded: (_) => _markChanged(),
          onAnnotationEdited: (_) => _markChanged(),
          onAnnotationRemoved: (_) => _markChanged(),
        ),
      ),
    );
  }
}
