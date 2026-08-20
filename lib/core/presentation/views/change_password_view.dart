import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/presentation/views/widgets/change_password_view_body_bloc_listener.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  static const String routeName = '/changePassword';

  @override
  Widget build(BuildContext context) {
    final isFromSettings = ModalRoute.of(context)!.settings.arguments as bool;

    return Scaffold(
      appBar: buildAppBar(
        context,
        isLeadingVisible: true,
        title: 'auth.change_password'.tr(),
      ),
      body: SafeArea(
        child: ChangePasswordViewBodyBlocListener(
          isFromSettings: isFromSettings,
        ),
      ),
    );
  }
}
