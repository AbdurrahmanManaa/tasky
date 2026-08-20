import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/views/widgets/verify_otp_view_body_bloc_listener.dart';

class VerifyOtpView extends StatelessWidget {
  const VerifyOtpView({super.key});

  static const String routeName = '/verifyOtp';

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as VerifyOtpArgs;

    return Scaffold(
      appBar: buildAppBar(
        context,
        isLeadingVisible: true,
        title: 'auth.verify_otp'.tr(),
      ),
      body: SafeArea(child: VerifyOtpViewBodyBlocListener(args: args)),
    );
  }
}
