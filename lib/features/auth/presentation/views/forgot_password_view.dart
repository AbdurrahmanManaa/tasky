import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/features/auth/presentation/views/widgets/forgot_password_view_body_bloc_listener.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  static const String routeName = '/forgotPassword';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(
        context,
        isLeadingVisible: true,
        title: 'auth.forgot_password_title'.tr(),
      ),
      body: const SafeArea(child: ForgotPasswordViewBodyBlocListener()),
    );
  }
}
