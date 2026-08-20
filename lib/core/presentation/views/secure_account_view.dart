import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/presentation/views/widgets/secure_account_view_body_bloc_listener.dart';

class SecureAccountView extends StatelessWidget {
  const SecureAccountView({super.key});

  static const String routeName = '/secureAccount';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(
        context,
        isLeadingVisible: true,
        centerTitle: false,
        title: 'auth.secure_account_title'.tr(),
      ),
      body: const SafeArea(child: SecureAccountViewBodyBlocListener()),
    );
  }
}
