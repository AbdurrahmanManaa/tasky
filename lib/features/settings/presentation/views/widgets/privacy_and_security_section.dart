import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/presentation/views/change_password_view.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/custom_settings_tile.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/core/widgets/require_online_guard.dart';

class PrivacyAndSecuritySection extends StatelessWidget {
  const PrivacyAndSecuritySection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final state = context.watch<SettingsCubit>().state;
    final isOnline = state.isOnline;

    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();
    final isGuest = sessionState.isGuest;

    return CustomContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderTitle(title: 'settings.privacy_and_security.title'.tr()),
          CustomSettingsTile(
            icon: Icons.visibility_off_outlined,
            title: 'settings.privacy_and_security.hide_content'.tr(),
            subtitle: 'settings.privacy_and_security.hide_content_subtitle'
                .tr(),
            trailing: Switch.adaptive(
              value: state.hideContent,
              activeTrackColor: context.color.activeTrack,
              inactiveTrackColor: context.color.inactiveTrack,
              thumbColor: WidgetStateProperty.resolveWith(
                (states) => context.color.textPrimary,
              ),
              onChanged: (val) => cubit.toggleHideContent(val),
            ),
          ),
          if (!isGuest) ...[
            const Divider(height: 16),
            RequireOnlineGuard(
              isOnline: isOnline,
              offlineErrorMessage: 'offline_errors.change_password'.tr(),
              child: CustomSettingsTile(
                icon: Icons.lock_outlined,
                title: 'auth.change_password'.tr(),
                subtitle:
                    'settings.privacy_and_security.change_password_subtitle'
                        .tr(),
                textColor: context.color.error,
                iconColor: context.color.error,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    ChangePasswordView.routeName,
                    arguments: true,
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
