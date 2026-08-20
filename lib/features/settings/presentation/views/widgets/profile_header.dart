import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/features/settings/presentation/views/widgets/guest_profile_card.dart';
import 'package:tasky/features/settings/presentation/views/widgets/user_profile_card.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionCubit, SessionState>(
      builder: (context, state) {
        if (state is SessionAuthenticated) {
          if (state.isGuest) {
            return GuestProfileCard(createdAt: state.user.createdAt);
          }

          return UserProfileCard(user: state.user);
        }
        return const SizedBox.shrink();
      },
    );
  }
}
