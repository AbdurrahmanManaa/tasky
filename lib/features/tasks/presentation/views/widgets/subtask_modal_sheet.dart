import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/helpers/build_modal_bottom_sheet.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/header_title.dart';

class SubtaskModalSheet extends StatelessWidget {
  final String? initialTitle;
  final ValueChanged<String> onSaved;

  const SubtaskModalSheet({
    super.key,
    this.initialTitle,
    required this.onSaved,
  });

  static void show(
    BuildContext context, {
    String? initialTitle,
    required ValueChanged<String> onSaved,
  }) {
    buildModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) =>
          SubtaskModalSheet(initialTitle: initialTitle, onSaved: onSaved),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
    String subtaskTitle = initialTitle ?? '';
    final isEditing = initialTitle != null;

    return StatefulBuilder(
      builder: (modalContext, setModalState) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              left: kHorizontalPadding,
              right: kHorizontalPadding,
              top: kHorizontalPadding,
              bottom: MediaQuery.of(modalContext).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                autovalidateMode: autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(modalContext),
                          icon: Icon(
                            Icons.close_outlined,
                            color: modalContext.color.iconPrimary,
                          ),
                        ),
                        HeaderTitle(
                          title: isEditing
                              ? 'subtasks.edit_subtask'.tr()
                              : 'subtasks.create_new_subtask'.tr(),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextFormField(
                      initialValue: subtaskTitle,
                      hintText: 'fields.subtask_title'.tr(),
                      isDialogField: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'validation.subtask_name_required'.tr();
                        }
                        if (value.trim().length > 100) {
                          return 'validation.subtask_too_long'.tr();
                        }
                        return null;
                      },
                      onSaved: (value) {
                        subtaskTitle = value!;
                      },
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      title: isEditing
                          ? 'general.save'.tr()
                          : 'subtasks.add_subtask'.tr(),
                      onPressed: () async {
                        if (formKey.currentState!.validate()) {
                          formKey.currentState!.save();
                          FocusScope.of(modalContext).unfocus();

                          onSaved(subtaskTitle.trim());
                          Navigator.pop(modalContext);
                        } else {
                          setModalState(() {
                            autovalidateMode = AutovalidateMode.always;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
