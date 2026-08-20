import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    this.hintText,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.onSaved,
    this.validator,
    this.controller,
    this.obsecureText = false,
    this.isDialogField = false,
    this.isSearchField = false,
    this.initialValue,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.focusNode,
    this.inputFormatters,
    this.autofocus = false,
  });
  final String? Function(String?)? validator;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Function(String?)? onSaved;
  final TextEditingController? controller;
  final bool obsecureText;
  final bool isDialogField;
  final bool isSearchField;
  final String? initialValue;
  final bool readOnly;
  final void Function()? onTap;
  final void Function(String)? onChanged;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final defaultBorderColor = isDarkMode ? Colors.transparent : colors.border;

    return TextFormField(
      controller: controller,
      onTap: onTap,
      autofocus: autofocus,
      onChanged: onChanged,
      focusNode: focusNode,
      initialValue: initialValue,
      readOnly: readOnly,
      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
      onSaved: onSaved,
      obscureText: obsecureText,
      validator: validator,
      style: TextStyle(color: colors.textPrimary),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      maxLength: maxLength,
      cursorColor: colors.primary,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        counterText: '',
        prefixIcon: prefixIcon,
        prefixIconColor: colors.iconSecondary,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: colors.surface,
        hintText: hintText,
        hintStyle: TextStyle(
          color: colors.textHint,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.all(16),
        border: buildBorder(
          color: isDialogField ? colors.border : defaultBorderColor,
        ),
        enabledBorder: buildBorder(
          color: isDialogField ? colors.border : defaultBorderColor,
        ),
        focusedBorder: buildBorder(
          color: readOnly ? Colors.transparent : colors.primary,
        ),
        errorBorder: buildBorder(color: colors.error),
        disabledBorder: buildBorder(color: colors.borderDisabled),
      ),
    );
  }

  OutlineInputBorder buildBorder({Color? color}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(isSearchField ? 30 : 16),
      borderSide: BorderSide(width: 1, color: color ?? Colors.transparent),
    );
  }
}
