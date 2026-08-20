import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/presentation/views/widgets/change_email_view_body_bloc_listener.dart';

class ChangeEmailView extends StatelessWidget {
  const ChangeEmailView({super.key});

  static const String routeName = '/changeEmail';

  @override
  Widget build(BuildContext context) {
    final currentEmail = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: buildAppBar(
        context,
        isLeadingVisible: true,
        title: 'auth.change_email'.tr(),
      ),
      body: SafeArea(
        child: ChangeEmailViewBodyBlocListener(currentEmail: currentEmail),
      ),
    );
  }
}
