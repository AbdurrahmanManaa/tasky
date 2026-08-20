import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/presentation/views/widgets/change_email_view_body.dart';
import 'package:tasky/core/data/models/verify_otp_args.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';
import 'package:tasky/features/auth/presentation/views/verify_otp_view.dart';

class ChangeEmailViewBodyBlocListener extends StatelessWidget {
  const ChangeEmailViewBodyBlocListener({
    super.key,
    required this.currentEmail,
  });
  final String currentEmail;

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
                'messages.email_change_code_sent'.tr(
                  namedArgs: {'email': state.email},
                ),
              );
            }
          } else if (state is AuthFormSuccess) {
            buildSnackbar(context, tr('messages.email_changed_success'));
            final navigator = Navigator.of(context);

            if (navigator.canPop()) {
              navigator.pop();
              if (navigator.canPop()) {
                navigator.pop();
              }
            }
          } else if (state is AuthFormError) {
            buildSnackbar(context, state.message, isError: true);
          }
        }
      },
      child: ChangeEmailViewBody(currentEmail: currentEmail),
    );
  }
}
