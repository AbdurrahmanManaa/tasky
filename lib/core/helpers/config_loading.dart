import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tasky/core/utils/app_colors.dart';

void configLoading(BuildContext context) {
  final appColor = context.color;

  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.ring
    ..loadingStyle = EasyLoadingStyle.custom
    ..animationStyle = EasyLoadingAnimationStyle.scale
    ..indicatorSize = 40.0
    ..radius = 12.0
    ..backgroundColor = appColor.surface
    ..indicatorColor = appColor.primary
    ..textColor = appColor.textPrimary
    ..progressColor = appColor.primary
    ..maskType = EasyLoadingMaskType.black
    ..userInteractions = false
    ..dismissOnTap = false
    ..textPadding = const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0)
    ..textStyle = TextStyle(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      fontFamily: 'Poppins',
      color: appColor.textPrimary,
    );
}
