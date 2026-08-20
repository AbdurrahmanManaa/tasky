import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomPinTextField extends StatelessWidget {
  const CustomPinTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.onCompleted,
    this.length = 6,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final void Function(String)? onCompleted;
  final int length;

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: TextStyle(
        fontSize: 22,
        color: context.color.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        color: context.color.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.transparent),
      ),
    );

    return Pinput(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      length: length,
      keyboardType: TextInputType.number,
      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
      onCompleted: onCompleted,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!.copyWith(
          border: Border.all(color: context.color.primary, width: 1.5),
        ),
      ),
      submittedPinTheme: defaultPinTheme.copyWith(
        textStyle: defaultPinTheme.textStyle?.copyWith(
          color: context.color.primary,
        ),
      ),
      errorPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!.copyWith(
          border: Border.all(color: context.color.error),
        ),
      ),
    );
  }
}
