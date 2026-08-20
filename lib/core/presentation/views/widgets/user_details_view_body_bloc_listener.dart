import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/features/settings/presentation/view_model/profile_cubit/profile_cubit.dart';
import 'package:tasky/core/presentation/views/widgets/user_details_view_body.dart';

class UserDetailsViewBodyBlocListener extends StatelessWidget {
  const UserDetailsViewBodyBlocListener({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated && !state.isAvatarOnly) {
          buildSnackbar(context, 'messages.profile_updated_success'.tr());
        } else if (state is ProfileError) {
          buildSnackbar(context, state.message, isError: true);
        }
      },
      child: const UserDetailsViewBody(),
    );
  }
}
