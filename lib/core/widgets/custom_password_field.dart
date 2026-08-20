import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';

class CustomPasswordField extends StatefulWidget {
  const CustomPasswordField({
    super.key,
    this.onSaved,
    this.textInputAction,
    this.hintText,
    this.controller,
    this.validator,
    this.autofocus = false,
  });

  final Function(String?)? onSaved;
  final TextInputAction? textInputAction;
  final String? hintText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool autofocus;

  @override
  State<CustomPasswordField> createState() => _CustomPasswordFieldState();
}

class _CustomPasswordFieldState extends State<CustomPasswordField> {
  bool _obsecureText = true;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: widget.controller,
      obsecureText: _obsecureText,
      onSaved: widget.onSaved,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      validator:
          widget.validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'validation.password_required'.tr();
            }
            if (value.length < 8) {
              return 'validation.min_characters'.tr();
            }
            if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(value)) {
              return 'validation.password_complexity'.tr();
            }
            return null;
          },
      hintText: widget.hintText ?? 'fields.password'.tr(),
      keyboardType: TextInputType.visiblePassword,
      prefixIcon: Icon(Icons.lock, color: context.color.iconSecondary),
      suffixIcon: InkWell(
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        onTap: () {
          setState(() {
            _obsecureText = !_obsecureText;
          });
        },
        child: Icon(
          _obsecureText ? Icons.remove_red_eye : Icons.visibility_off,
          color: context.color.iconSecondary,
        ),
      ),
    );
  }
}
