import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/custom_password_field.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/views/forgot_password_view.dart';
import 'package:tasky/features/auth/presentation/views/widgets/dont_have_an_account.dart';

class SignInViewBody extends StatefulWidget {
  const SignInViewBody({super.key});

  @override
  State<SignInViewBody> createState() => _SignInViewBodyState();
}

class _SignInViewBodyState extends State<SignInViewBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  late String _email, _password;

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
              const SizedBox(height: 24),
              CustomTextFormField(
                prefixIcon: const Icon(Icons.email),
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
              const SizedBox(height: 16),
              InkWell(
                splashFactory: NoSplash.splashFactory,
                overlayColor: WidgetStateProperty.all(Colors.transparent),
                onTap: () {
                  Navigator.pushNamed(context, ForgotPasswordView.routeName);
                },
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'auth.forgot_password_question'.tr(),
                    style: TextStyle(
                      color: context.color.textAction,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                title: 'auth.sign_in'.tr(),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    FocusScope.of(context).unfocus();
                    await context.read<AuthCubit>().signIn(
                      email: _email.trim(),
                      password: _password.trim(),
                    );
                  } else {
                    setState(() {
                      _autovalidateMode = AutovalidateMode.always;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  FocusScope.of(context).unfocus();
                  await context.read<AuthCubit>().signInAnonymously();
                },
                child: Text(
                  'auth.continue_as_guest'.tr(),
                  style: TextStyle(
                    color: context.color.textAction,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const DontHaveAnAccount(),
            ],
          ),
        ),
      ),
    );
  }
}
