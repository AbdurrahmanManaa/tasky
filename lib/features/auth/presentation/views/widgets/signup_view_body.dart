import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/custom_password_field.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/views/widgets/already_have_an_account.dart';

class SignUpViewBody extends StatefulWidget {
  const SignUpViewBody({super.key});

  @override
  State<SignUpViewBody> createState() => _SignUpViewBodyState();
}

class _SignUpViewBodyState extends State<SignUpViewBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  late String _name, _email, _password, _motivationQuote;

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
                prefixIcon: const Icon(Icons.person),
                onSaved: (value) {
                  _name = value!;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'validation.name_required'.tr();
                  }
                  final v = value.trim();
                  if (v.length < 2 || v.length > 50) {
                    return 'validation.name_length'.tr();
                  }
                  if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v)) {
                    return 'validation.letters_only'.tr();
                  }
                  return null;
                },
                hintText: 'fields.name'.tr(),
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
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
              CustomTextFormField(
                prefixIcon: const Icon(Icons.format_quote),
                onSaved: (value) {
                  _motivationQuote = value!;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }
                  if (value.trim().length > 120) {
                    return 'validation.max_characters'.tr();
                  }
                  return null;
                },
                hintText: 'fields.motivation_quote_optional'.tr(),
                keyboardType: TextInputType.text,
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
                title: 'auth.sign_up'.tr(),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    FocusScope.of(context).unfocus();
                    await context.read<AuthCubit>().signUp(
                      name: _name.trim(),
                      email: _email.trim(),
                      password: _password.trim(),
                      motivationQuote: _motivationQuote.trim(),
                    );
                  } else {
                    setState(() {
                      _autovalidateMode = AutovalidateMode.always;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              const AlreadyHaveAnAccount(),
            ],
          ),
        ),
      ),
    );
  }
}
