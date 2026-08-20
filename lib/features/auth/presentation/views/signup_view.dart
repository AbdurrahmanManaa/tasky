import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/widgets/root_will_pop_scope.dart';
import 'package:tasky/features/auth/presentation/views/widgets/signup_view_body_bloc_listener.dart';

class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  static const String routeName = '/signup';

  @override
  Widget build(BuildContext context) {
    return RootWillPopScope(
      child: Scaffold(
        appBar: buildAppBar(context, title: 'auth.sign_up'.tr()),
        body: const SafeArea(child: SignupViewBodyBlocListener()),
      ),
    );
  }
}
