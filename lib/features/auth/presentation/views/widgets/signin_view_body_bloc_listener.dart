import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';
import 'package:tasky/features/auth/presentation/views/verify_otp_view.dart';
import 'package:tasky/features/auth/presentation/views/widgets/signin_view_body.dart';

class SigninViewBodyBlocListener extends StatelessWidget {
  const SigninViewBodyBlocListener({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listener: (context, state) {
        if (state is AuthFormLoading) {
          EasyLoading.show();
        } else {
          EasyLoading.dismiss();

          if (state is AuthNeedsVerification) {
            if (ModalRoute.of(context)?.isCurrent ?? false) {
              Navigator.pushNamed(
                context,
                VerifyOtpView.routeName,
                arguments: VerifyOtpArgs(email: state.email, type: state.type),
              );

              buildSnackbar(
                context,
                tr(
                  'messages.verify_account_first',
                  namedArgs: {'email': state.email},
                ),
                isError: true,
              );
            }
          } else if (state is AuthFormSuccess) {
            final sessionCubit = context.read<SessionCubit>();
            final user = sessionCubit.currentUser;
            final sessionState = sessionCubit.state;

            bool isGuest = false;
            if (sessionState is SessionAuthenticated) {
              isGuest = sessionState.isGuest;
            }

            final snackbarMessage = isGuest
                ? tr('messages.signed_in_anonymously')
                : tr(
                    'messages.welcome_back',
                    namedArgs: {'name': user?.name ?? ''},
                  );

            buildSnackbar(context, snackbarMessage);
          } else if (state is AuthFormError) {
            buildSnackbar(context, state.message, isError: true);
          }
        }
      },
      child: const SignInViewBody(),
    );
  }
}
