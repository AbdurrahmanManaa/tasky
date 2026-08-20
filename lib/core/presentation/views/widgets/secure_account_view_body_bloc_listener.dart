import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';
import 'package:tasky/features/auth/presentation/views/verify_otp_view.dart';
import 'package:tasky/core/presentation/views/widgets/secure_account_view_body.dart';

class SecureAccountViewBodyBlocListener extends StatelessWidget {
  const SecureAccountViewBodyBlocListener({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listener: (context, state) {
        if (state is AuthFormLoading) {
          EasyLoading.show();
        } else {
          EasyLoading.dismiss();

          if (state is AuthNeedsVerification &&
              state.type == OtpType.emailChange) {
            if (ModalRoute.of(context)?.isCurrent ?? false) {
              Navigator.pushNamed(
                context,
                VerifyOtpView.routeName,
                arguments: VerifyOtpArgs(
                  email: state.email,
                  type: OtpType.emailChange,
                ),
              );
              buildSnackbar(
                context,
                tr(
                  'messages.email_change_code_sent',
                  namedArgs: {'email': state.email},
                ),
              );
            }
          } else if (state is AuthFormSuccess) {
            buildSnackbar(context, tr('messages.account_secured_success'));
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (state is AuthFormError) {
            buildSnackbar(context, state.message, isError: true);
          }
        }
      },
      child: const SecureAccountViewBody(),
    );
  }
}
