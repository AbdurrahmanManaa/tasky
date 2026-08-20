import 'package:flutter/material.dart';
import 'package:tasky/core/presentation/views/user_details_view.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/user_avatar.dart';
import 'package:tasky/core/widgets/user_sync_indicator.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';

class UserProfileCard extends StatelessWidget {
  final UserModel user;

  const UserProfileCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isSynced = user.isSynced;
    final colors = context.color;

    return CustomContainer(
      onTap: () => Navigator.pushNamed(context, UserDetailsView.routeName),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  style: TextStyle(color: colors.textPrimary, fontSize: 24),
                ),
                const SizedBox(height: 4),
                if (user.email != null)
                  Text(
                    user.email!,
                    style: TextStyle(color: colors.textSecondary, fontSize: 14),
                  ),
              ],
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              UserAvatar(size: 70, user: user),
              Positioned(
                right: 0,
                bottom: 0,
                child: UserSyncIndicator(
                  isSynced: isSynced,
                  indicatorSize: 18,
                  forceDot: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
