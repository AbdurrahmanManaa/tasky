import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/widgets/categories_wrap.dart';
import 'package:tasky/core/widgets/header_title.dart';

class CategoriesSection extends StatelessWidget {
  final Set<int> selectedCategoryIds;
  final bool isReadOnly;
  final ValueChanged<Set<int>> onChanged;

  const CategoriesSection({
    super.key,
    required this.selectedCategoryIds,
    required this.isReadOnly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeaderTitle(title: 'categories.title'.tr()),
        const SizedBox(height: 8),
        CategoriesWrap(
          selectedCategoryIsarIds: selectedCategoryIds,
          isReadOnly: isReadOnly,
          onChanged: onChanged,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
