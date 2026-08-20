import 'package:flutter/material.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';

class RequireOnlineGuard extends StatelessWidget {
  final bool isOnline;
  final String offlineErrorMessage;
  final Widget child;
  final Function(BuildContext context, String message)? onOfflineTap;
  final BorderRadius? borderRadius;

  const RequireOnlineGuard({
    super.key,
    required this.isOnline,
    required this.offlineErrorMessage,
    required this.child,
    this.onOfflineTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: borderRadius,
      onTap: isOnline
          ? null
          : () {
              if (onOfflineTap != null) {
                onOfflineTap!(context, offlineErrorMessage);
              } else {
                buildSnackbar(context, offlineErrorMessage, isError: true);
              }
            },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isOnline ? 1.0 : 0.5,
        child: IgnorePointer(ignoring: !isOnline, child: child),
      ),
    );
  }
}
