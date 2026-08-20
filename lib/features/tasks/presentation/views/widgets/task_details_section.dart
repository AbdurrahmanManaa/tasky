import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/header_title.dart';

class TaskDetailsSection extends StatelessWidget {
  final bool isReadOnly;
  final bool isDescriptionEmpty;
  final bool isEditing;
  final TextEditingController titleController;
  final TextEditingController descriptionController;

  const TaskDetailsSection({
    super.key,
    required this.isReadOnly,
    required this.isDescriptionEmpty,
    required this.isEditing,
    required this.titleController,
    required this.descriptionController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeaderTitle(title: 'fields.title'.tr()),
        const SizedBox(height: 8),
        AbsorbPointer(
          absorbing: isReadOnly,
          child: CustomTextFormField(
            hintText: 'fields.task_title'.tr(),
            readOnly: isReadOnly,
            autofocus: isEditing ? false : true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'validation.task_name_required'.tr();
              }
              return null;
            },
            controller: titleController,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 16),
        if (!isReadOnly || !isDescriptionEmpty) ...[
          HeaderTitle(title: 'fields.description'.tr()),
          const SizedBox(height: 8),
          AbsorbPointer(
            absorbing: isReadOnly,
            child: CustomTextFormField(
              hintText: 'fields.task_description_optional'.tr(),
              readOnly: isReadOnly,
              controller: descriptionController,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              maxLines: 5,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
