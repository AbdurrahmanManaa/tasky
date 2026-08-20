import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/presentation/views/widgets/change_password_view_body.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_state.dart';

class ChangePasswordViewBodyBlocListener extends StatelessWidget {
  const ChangePasswordViewBodyBlocListener({
    super.key,
    required this.isFromSettings,
  });

  final bool isFromSettings;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthFormState>(
      listener: (context, state) async {
        if (state is AuthFormLoading) {
          EasyLoading.show();
        } else {
          EasyLoading.dismiss();

          if (state is AuthFormSuccess) {
            if (isFromSettings) {
              Navigator.pop(context);
              buildSnackbar(context, 'messages.password_updated_success'.tr());
            } else {
              await context.read<SessionCubit>().signOut();

              if (context.mounted) {
                buildSnackbar(context, 'messages.password_updated_signin'.tr());
              }
            }
          } else if (state is AuthFormError) {
            buildSnackbar(context, state.message, isError: true);
          }
        }
      },
      child: ChangePasswordViewBody(isFromSettings: isFromSettings),
    );
  }
}
