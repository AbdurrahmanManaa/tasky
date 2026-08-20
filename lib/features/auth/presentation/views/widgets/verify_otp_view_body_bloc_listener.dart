import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';
import 'package:tasky/features/auth/presentation/views/widgets/verify_otp_view_body.dart';

class VerifyOtpViewBodyBlocListener extends StatelessWidget {
  const VerifyOtpViewBodyBlocListener({super.key, required this.args});
  final VerifyOtpArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listener: (context, state) {
        if (state is AuthFormLoading) {
          EasyLoading.show();
        } else {
          EasyLoading.dismiss();

          if (state is AuthFormError) {
            buildSnackbar(context, state.message, isError: true);
          } else if (state is AuthNeedsVerification) {
            buildSnackbar(
              context,
              tr('messages.new_code_sent', namedArgs: {'email': state.email}),
            );
          }
        }
      },
      child: VerifyOtpViewBody(args: args),
    );
  }
}
