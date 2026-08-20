import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/helpers/build_app_bar.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/settings/presentation/view_model/profile_cubit/profile_cubit.dart';
import 'package:tasky/core/presentation/views/widgets/user_details_view_body_bloc_listener.dart';

class UserDetailsView extends StatelessWidget {
  const UserDetailsView({super.key});

  static const String routeName = '/userDetails';

  Future<void> _handleBackNavigation(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();

    if (cubit.isFormModified) {
      final shouldPop = await buildConfirmationDialog(
        context: context,
        title: 'confirmDialog.discard_changes_title'.tr(),
        content: 'confirmDialog.discard_changes_confirm'.tr(),
        cancelText: 'general.keep_editing'.tr(),
        confirmText: 'general.discard'.tr(),
      );

      if (shouldPop == true && context.mounted) {
        cubit.updateModificationStatus(false);
        Navigator.pop(context);
      }
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (context) => getIt<ProfileCubit>(),
      child: Builder(
        builder: (newContext) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (didPop) return;
              await _handleBackNavigation(newContext);
            },
            child: Scaffold(
              appBar: buildAppBar(
                newContext,
                title: 'profile.user_details'.tr(),
                isLeadingVisible: true,
                centerTitle: false,
                leading: IconButton(
                  onPressed: () => _handleBackNavigation(newContext),
                  icon: Icon(
                    Icons.arrow_back_outlined,
                    color: newContext.color.iconPrimary,
                  ),
                ),
              ),
              body: const SafeArea(child: UserDetailsViewBodyBlocListener()),
            ),
          );
        },
      ),
    );
  }
}
