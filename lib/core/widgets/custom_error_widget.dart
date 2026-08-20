import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: TextStyle(color: context.color.textPrimary, fontSize: 16),
      ),
    );
  }
}
