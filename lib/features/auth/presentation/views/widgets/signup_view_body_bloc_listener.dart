import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';
import 'package:tasky/features/auth/presentation/views/verify_otp_view.dart';
import 'package:tasky/features/auth/presentation/views/widgets/signup_view_body.dart';

class SignupViewBodyBlocListener extends StatelessWidget {
  const SignupViewBodyBlocListener({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listener: (context, state) {
        if (state is AuthFormLoading) {
          EasyLoading.show();
        } else {
          EasyLoading.dismiss();

          if (state is AuthNeedsVerification) {
            bool isAlreadyOnOtpView = false;
            Navigator.popUntil(context, (route) {
              if (route.settings.name == VerifyOtpView.routeName) {
                isAlreadyOnOtpView = true;
              }
              return true;
            });
            if (!isAlreadyOnOtpView) {
              Navigator.pushNamed(
                context,
                VerifyOtpView.routeName,
                arguments: VerifyOtpArgs(email: state.email, type: state.type),
              );
              buildSnackbar(
                context,
                tr(
                  'messages.verification_code_sent',
                  namedArgs: {'email': state.email},
                ),
              );
            }
          } else if (state is AuthFormSuccess) {
            buildSnackbar(context, tr('messages.account_created_successfully'));
          } else if (state is AuthFormError) {
            buildSnackbar(context, state.message, isError: true);
          }
        }
      },
      child: const SignUpViewBody(),
    );
  }
}
