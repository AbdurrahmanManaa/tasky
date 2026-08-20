import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/helpers/build_modal_bottom_sheet.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/category_cubit/category_cubit.dart';
import 'package:tasky/core/helpers/build_category_dialog.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';

class CategoriesWrap extends StatelessWidget {
  final Set<int> selectedCategoryIsarIds;
  final ValueChanged<Set<int>> onChanged;
  final bool allowMultipleSelection;
  final bool isReadOnly;
  final bool showAddButton;

  const CategoriesWrap({
    super.key,
    required this.selectedCategoryIsarIds,
    required this.onChanged,
    this.allowMultipleSelection = false,
    this.isReadOnly = false,
    this.showAddButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      buildWhen: (previous, current) => current is CategorySuccess,
      builder: (context, state) {
        var allCategories = state is CategorySuccess
            ? state.categories
            : <CategoryModel>[];

        if (isReadOnly) {
          allCategories = allCategories
              .where(
                (category) => selectedCategoryIsarIds.contains(category.isarId),
              )
              .toList();
        }

        final bool canAddMore = allCategories.length < 20;

        return Wrap(
          spacing: 6,
          children: [
            ...allCategories.map((category) {
              final isSelected = selectedCategoryIsarIds.contains(
                category.isarId,
              );

              final String categoryDisplayName = category.isPredefined
                  ? 'categories.${category.name.toLowerCase()}'.tr()
                  : category.name;

              return InkWell(
                onLongPress: (!isReadOnly && !category.isPredefined)
                    ? () {
                        buildModalBottomSheet(
                          context: context,
                          builder: (sheetContext) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    onTap: () {
                                      Navigator.pop(sheetContext);
                                      buildCategoryDialog(
                                        context: context,
                                        allCategories: allCategories,
                                        existingCategory: category,
                                      );
                                    },
                                    leading: Icon(
                                      Icons.edit_outlined,
                                      color: context.color.iconPrimary,
                                    ),
                                    title: Text('general.edit'.tr()),
                                  ),
                                  ListTile(
                                    onTap: () async {
                                      Navigator.pop(sheetContext);
                                      var result = await buildConfirmationDialog(
                                        context: context,
                                        title:
                                            'confirmDialog.delete_category_title'
                                                .tr(),
                                        content:
                                            'confirmDialog.delete_category_confirm'
                                                .tr(),
                                        cancelText: 'general.cancel'.tr(),
                                        confirmText: 'general.delete'.tr(),
                                      );
                                      if (result == true && context.mounted) {
                                        await context
                                            .read<CategoryCubit>()
                                            .deleteCategory(category.isarId);
                                        if (context.mounted) {
                                          buildSnackbar(
                                            context,
                                            'messages.category_deleted'.tr(),
                                          );
                                        }
                                      }
                                    },
                                    leading: Icon(
                                      Icons.delete_outlined,
                                      color: context.color.iconPrimary,
                                    ),
                                    title: Text('general.delete'.tr()),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }
                    : null,
                child: FilterChip(
                  showCheckmark: false,
                  label: Text(
                    categoryDisplayName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: context.color.textPrimary,
                    ),
                  ),
                  selectedColor: category.color,
                  backgroundColor: category.color.withValues(alpha: 0.5),
                  side: (isSelected && !isReadOnly)
                      ? BorderSide(color: context.color.textPrimary, width: 1.5)
                      : BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (isReadOnly) return;

                    final updated = Set<int>.from(selectedCategoryIsarIds);
                    if (selected) {
                      if (!allowMultipleSelection && updated.length >= 2) {
                        buildSnackbar(
                          context,
                          'messages.category_limit_error'.tr(
                            namedArgs: {'count': '2'},
                          ),
                          isError: true,
                        );
                        return;
                      }
                      updated.add(category.isarId);
                    } else {
                      updated.remove(category.isarId);
                    }
                    onChanged(updated);
                  },
                ),
              );
            }),
            if (showAddButton && !isReadOnly && canAddMore)
              ActionChip(
                label: Icon(
                  Icons.add,
                  size: 16,
                  color: context.color.iconPrimary,
                ),
                backgroundColor: context.color.surface,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onPressed: () {
                  buildCategoryDialog(
                    context: context,
                    allCategories: allCategories,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
