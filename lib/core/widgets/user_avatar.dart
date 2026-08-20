import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:tasky/core/utils/app_assets.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.size,
    required this.user,
    this.children = const [],
  });

  final double size;
  final UserModel user;
  final List<Widget> children;

  ImageProvider _getImageProvider() {
    final path = user.localImagePath;
    final url = user.photoUrl;

    if (path == "p_image_removed") {
      return const AssetImage(AppAssets.imagesDefaultAvatarPhoto);
    }

    if (path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    if (url != null && url.isNotEmpty) {
      return CachedNetworkImageProvider(url);
    }

    return const AssetImage(AppAssets.imagesDefaultAvatarPhoto);
  }

  @override
  Widget build(BuildContext context) {
    final provider = _getImageProvider();
    final colors = context.color;
    final isPlatformDark = Theme.of(context).brightness == Brightness.dark;

    return AdvancedAvatar(
      size: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surface,
        image: DecorationImage(image: provider, fit: BoxFit.cover),
        border: isPlatformDark
            ? null
            : Border.all(color: colors.border, width: 1),
      ),
      key: ValueKey('${user.id}_${user.localImagePath}_${user.photoUrl}'),
      child: const SizedBox.shrink(),
      children: children,
    );
  }
}
