import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';

class RootWillPopScope extends StatelessWidget {
  final Widget child;

  const RootWillPopScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final confirmed = await buildConfirmationDialog(
          context: context,
          title: "confirmDialog.exit_app_title".tr(),
          content: "confirmDialog.exit_app_confirm".tr(),
          cancelText: "general.cancel".tr(),
          confirmText: "general.exit".tr(),
        );

        if (confirmed == true && context.mounted) {
          await SystemNavigator.pop();
        }
      },
      child: child,
    );
  }
}
