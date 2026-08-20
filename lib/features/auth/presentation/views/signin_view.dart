import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/widgets/root_will_pop_scope.dart';
import 'package:tasky/features/auth/presentation/views/widgets/signin_view_body_bloc_listener.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key});

  static const String routeName = '/signin';

  @override
  Widget build(BuildContext context) {
    return RootWillPopScope(
      child: Scaffold(
        appBar: buildAppBar(context, title: 'auth.sign_in'.tr()),
        body: const SafeArea(child: SigninViewBodyBlocListener()),
      ),
    );
  }
}
