import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

AppBar buildAppBar(
  BuildContext context, {
  String? title,
  bool centerTitle = true,
  Widget? leading,
  List<Widget>? actions,
  bool isLeadingVisible = false,
}) {
  return AppBar(
    backgroundColor: Colors.transparent,
    centerTitle: centerTitle,
    actions: actions,
    leading:
        leading ??
        Visibility(
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          visible: isLeadingVisible,
          child: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: Icon(
              Icons.arrow_back_outlined,
              color: context.color.iconPrimary,
            ),
          ),
        ),
    title: Text(
      title ?? '',
      style: TextStyle(
        color: context.color.textPrimary,
        fontWeight: FontWeight.bold,
        fontSize: 24,
      ),
    ),
  );
}
