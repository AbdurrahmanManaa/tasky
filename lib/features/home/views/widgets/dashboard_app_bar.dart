import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/widgets/user_avatar.dart';
import 'package:tasky/core/widgets/user_sync_indicator.dart';
import 'package:tasky/core/widgets/theme_mode_toggle.dart';
import 'package:tasky/core/presentation/views/secure_account_view.dart';
import 'package:tasky/core/presentation/views/user_details_view.dart';

class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    String getGreeting() {
      final hour = DateTime.now().toUtc().hour;

      if (hour < 12) return 'greetings.morning'.tr();
      if (hour < 17) return 'greetings.afternoon'.tr();
      if (hour < 21) return 'greetings.evening'.tr();
      return 'greetings.night'.tr();
    }

    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is SessionAuthenticated) {
          final user = state.user;
          final isGuest = state.isGuest;
          final isSynced = user.isSynced;

          return Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    if (isGuest) {
                      Navigator.pushNamed(context, SecureAccountView.routeName);
                    } else {
                      Navigator.pushNamed(context, UserDetailsView.routeName);
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 4,
                    ),
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            UserAvatar(size: 50, user: user),
                            if (isGuest)
                              Positioned(
                                right: -1,
                                top: -1,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF9F0A),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: context.color.surface,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      '!',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (!isGuest)
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: UserSyncIndicator(
                                  isSynced: isSynced,
                                  indicatorSize: 14,
                                  positionOffset: -1,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${getGreeting()}, ${user.name}',
                                style: TextStyle(
                                  color: context.color.textPrimary,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (user.motivationQuote != null &&
                                  user.motivationQuote!.isNotEmpty)
                                Text(
                                  user.motivationQuote!,
                                  style: TextStyle(
                                    color: context.color.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const ThemeModeToggle(),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
