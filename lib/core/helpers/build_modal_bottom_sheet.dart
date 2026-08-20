import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

void buildModalBottomSheet({
  required BuildContext context,
  required Widget Function(BuildContext) builder,
  bool isScrollControlled = false,
}) {
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: isScrollControlled,
    backgroundColor: context.color.surface,
    builder: builder,
  );
}
