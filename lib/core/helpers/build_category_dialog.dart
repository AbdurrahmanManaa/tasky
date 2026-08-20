import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/category_cubit/category_cubit.dart';

Future<CategoryModel?> buildCategoryDialog({
  required BuildContext context,
  required List<CategoryModel> allCategories,
  CategoryModel? existingCategory,
}) async {
  final formKey = GlobalKey<FormState>();
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
  final nameController = TextEditingController(
    text: existingCategory?.name ?? '',
  );
  Color color = existingCategory?.color ?? const Color(0xFF6750A4);

  return showDialog<CategoryModel>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: context.color.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: HeaderTitle(
          title: existingCategory == null
              ? 'categories.new_category'.tr()
              : 'categories.edit_category'.tr(),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            autovalidateMode: autovalidateMode,
            child: Column(
              children: [
                CustomTextFormField(
                  controller: nameController,
                  isDialogField: true,
                  hintText: 'categories.category_name_hint'.tr(),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'validation.category_name_required'.tr();
                    }
                    if (allCategories.any(
                      (c) =>
                          c.isarId != existingCategory?.isarId &&
                          c.name.toLowerCase() == value.trim().toLowerCase(),
                    )) {
                      return 'categories.already_exists_error'.tr(
                        namedArgs: {'name': value.trim()},
                      );
                    }
                    return null;
                  },
                  maxLength: 12,
                  onSaved: (value) => nameController.text = value?.trim() ?? '',
                ),
                const SizedBox(height: 16),
                SlidePicker(
                  pickerColor: color,
                  onColorChanged: (value) => color = value,
                  enableAlpha: false,
                  labelTypes: const [],
                ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              foregroundColor: context.color.textPrimary,
            ),
            child: Text(
              'general.cancel'.tr(),
              style: TextStyle(color: context.color.textPrimary),
            ),
          ),
          TextButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) {
                autovalidateMode = AutovalidateMode.always;
                return;
              }
              formKey.currentState!.save();
              FocusScope.of(context).unfocus();

              if (existingCategory == null && allCategories.length >= 20) {
                if (context.mounted) {
                  Navigator.pop(context);
                  buildSnackbar(
                    context,
                    'messages.category_max_reached'.tr(),
                    isError: true,
                  );
                }
                return;
              }

              final categoryToSave = existingCategory ?? CategoryModel();

              categoryToSave.name = nameController.text.trim();
              categoryToSave.colorValue = color.toARGB32();

              await context.read<CategoryCubit>().saveCategory(categoryToSave);

              if (!context.mounted) return;
              buildSnackbar(
                context,
                existingCategory == null
                    ? 'messages.category_added_success'.tr()
                    : 'messages.category_updated_success'.tr(),
              );

              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: context.color.textPrimary,
            ),
            child: Text(
              existingCategory == null
                  ? 'general.add'.tr()
                  : 'general.save'.tr(),
            ),
          ),
        ],
      );
    },
  );
}
