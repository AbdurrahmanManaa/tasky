import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class HeaderTitle extends StatelessWidget {
  final String title;

  const HeaderTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: context.color.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}
