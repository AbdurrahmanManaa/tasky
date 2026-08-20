import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CustomSliverAppBar extends StatelessWidget {
  const CustomSliverAppBar({
    super.key,
    required this.child,
    this.pinned = true,
  });

  final Widget child;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: pinned,
      automaticallyImplyLeading: false,
      backgroundColor: context.color.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: kToolbarHeight,
      titleSpacing: 0,
      title: child,
    );
  }
}
