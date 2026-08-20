import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_password_field.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';

class SecureAccountViewBody extends StatefulWidget {
  const SecureAccountViewBody({super.key});

  @override
  State<SecureAccountViewBody> createState() => _SecureAccountViewBodyState();
}

class _SecureAccountViewBodyState extends State<SecureAccountViewBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  late String _email, _password;
  bool _hasAttemptedVerification = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listenWhen: (previous, current) => current is AuthNeedsVerification,
      listener: (context, state) {
        setState(() {
          _hasAttemptedVerification = true;
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidateMode,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Text(
                  'auth.secure_account_instruction'.tr(),
                  style: TextStyle(
                    color: context.color.textHint,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  prefixIcon: const Icon(Icons.email),
                  autofocus: true,
                  onSaved: (value) {
                    _email = value!;
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'validation.email_required'.tr();
                    }
                    final v = value.trim();
                    if (!RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(v)) {
                      return 'validation.invalid_email'.tr();
                    }
                    return null;
                  },
                  hintText: 'fields.email'.tr(),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                CustomPasswordField(
                  onSaved: (value) {
                    _password = value!;
                  },
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  title: 'auth.secure_account'.tr(),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      FocusScope.of(context).unfocus();
                      await context.read<AuthCubit>().updateUser(
                        newEmail: _email,
                        newPassword: _hasAttemptedVerification
                            ? null
                            : _password,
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
      ),
    );
  }
}
