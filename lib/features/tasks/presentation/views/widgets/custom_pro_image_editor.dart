import 'dart:io';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomProImageEditor extends StatefulWidget {
  final File inputFile;
  final Function(Uint8List bytes) onSave;

  const CustomProImageEditor({
    super.key,
    required this.inputFile,
    required this.onSave,
  });

  @override
  State<CustomProImageEditor> createState() => _CustomProImageEditorState();
}

class _CustomProImageEditorState extends State<CustomProImageEditor> {
  final GlobalKey<ProImageEditorState> _editorKey =
      GlobalKey<ProImageEditorState>();
  bool _hasChanges = false;

  void _markChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  Future<void> _handleBackPress(ProImageEditorState? editor) async {
    final bool canUndo = editor?.canUndo ?? false;
    final bool isEdited = _hasChanges || canUndo;

    if (!isEdited) {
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

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackPress(_editorKey.currentState);
      },
      child: ProImageEditor.file(
        widget.inputFile,
        key: _editorKey,
        callbacks: ProImageEditorCallbacks(
          onImageEditingComplete: (bytes) => widget.onSave(bytes),
          paintEditorCallbacks: PaintEditorCallbacks(
            onDrawingDone: () => _markChanged(),
          ),
          cropRotateEditorCallbacks: CropRotateEditorCallbacks(
            onRotateEnd: (_) => _markChanged(),
            onTransformUpdateEnd: (_) => _markChanged(),
          ),
          filterEditorCallbacks: FilterEditorCallbacks(
            onFilterChanged: (_) => _markChanged(),
          ),
          tuneEditorCallbacks: TuneEditorCallbacks(
            onTuneChanged: (_) => _markChanged(),
          ),
          textEditorCallbacks: TextEditorCallbacks(
            onEditingComplete: () => _markChanged(),
          ),
        ),
        configs: ProImageEditorConfigs(
          mainEditor: MainEditorConfigs(
            widgets: MainEditorWidgets(
              appBar: (editor, rebuildStream) {
                return ReactiveAppbar(
                  stream: rebuildStream,
                  builder: (context) {
                    final bool canSave =
                        _hasChanges ||
                        (editor.canUndo && editor.stateHistory.length > 1);

                    return AppBar(
                      backgroundColor: Colors.black,
                      leading: IconButton(
                        icon: Icon(Icons.arrow_back, color: colors.iconPrimary),
                        onPressed: () => _handleBackPress(editor),
                      ),
                      actions: [
                        IconButton(
                          icon: Icon(
                            Icons.save,
                            color: canSave ? colors.primary : null,
                          ),
                          onPressed: canSave
                              ? () => editor.doneEditing()
                              : null,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
