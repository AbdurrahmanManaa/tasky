import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class DidNotReceiveCode extends StatelessWidget {
  const DidNotReceiveCode({super.key, required this.timerText});

  final String timerText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'auth.didnt_receive_code'.tr(),
          style: TextStyle(color: context.color.textHint, fontSize: 14),
        ),
        Text(
          timerText,
          style: TextStyle(
            color: context.color.textAction,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
