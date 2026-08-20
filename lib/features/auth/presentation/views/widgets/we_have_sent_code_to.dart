import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class WeHaveSentCodeTo extends StatelessWidget {
  const WeHaveSentCodeTo({super.key, required this.email});
  final String email;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.start,
      text: TextSpan(
        style: TextStyle(
          color: context.color.textHint,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        children: [
          TextSpan(text: 'auth.otp_sent_message'.tr()),
          TextSpan(
            text: email,
            style: TextStyle(
              color: context.color.textAction,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: 'auth.otp_enter_below'.tr()),
        ],
      ),
    );
  }
}
