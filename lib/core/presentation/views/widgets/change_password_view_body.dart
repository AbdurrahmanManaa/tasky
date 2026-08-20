import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_password_field.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';

class ChangePasswordViewBody extends StatefulWidget {
  const ChangePasswordViewBody({super.key, this.isFromSettings = false});
  final bool isFromSettings;

  @override
  State<ChangePasswordViewBody> createState() => _ChangePasswordViewBodyState();
}

class _ChangePasswordViewBodyState extends State<ChangePasswordViewBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;
  String? currentPassword;

  @override
  void initState() {
    super.initState();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidateMode,
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                'auth.change_password_instruction'.tr(),
                style: TextStyle(
                  color: context.color.textHint,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
              if (widget.isFromSettings) ...[
                CustomPasswordField(
                  hintText: 'fields.current_password'.tr(),
                  autofocus: true,
                  onSaved: (value) => currentPassword = value,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
              ],
              CustomPasswordField(
                hintText: 'fields.new_password'.tr(),
                controller: _newPasswordController,
                textInputAction: widget.isFromSettings
                    ? TextInputAction.done
                    : TextInputAction.next,
              ),
              if (!widget.isFromSettings) ...[
                const SizedBox(height: 16),
                CustomPasswordField(
                  controller: _confirmPasswordController,
                  hintText: 'fields.confirm_new_password'.tr(),
                  validator: (value) {
                    if (value != _newPasswordController.text) {
                      return 'validation.passwords_do_not_match'.tr();
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 24),
              CustomButton(
                title: 'auth.change_password'.tr(),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    FocusScope.of(context).unfocus();
                    await context.read<AuthCubit>().updateUser(
                      newPassword: _newPasswordController.text.trim(),
                    );
                  } else {
                    setState(() {
                      _autovalidateMode = AutovalidateMode.always;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
