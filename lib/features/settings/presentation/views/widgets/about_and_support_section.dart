import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/widgets/custom_container.dart';
import 'package:tasky/core/widgets/custom_settings_tile.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutAndSupportSection extends StatelessWidget {
  const AboutAndSupportSection({super.key});

  Future<void> _openSupportEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'abdalrahmanmanaa.ao@gmail.com',
      queryParameters: {'subject': 'Tasky App Feedback & Support'},
    );

    try {
      final success = await launchUrl(
        emailLaunchUri,
        mode: LaunchMode.externalApplication,
      );
      if (!success) {
        log("Could not launch email client app directly.");
      }
    } catch (e) {
      log("Error launching email client: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();
    final isGuest = sessionState.isGuest;

    return CustomContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeaderTitle(title: context.tr('settings.support.title')),
          if (!isGuest) ...[
            const SizedBox(height: 8),
            CustomSettingsTile(
              icon: Icons.help_outline,
              trailing: const Icon(Icons.launch_rounded),
              title: context.tr('settings.support.help_feedback'),
              onTap: () async {
                await _openSupportEmail();
              },
            ),
            const Divider(height: 16),
          ],
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              String versionString = context.tr('general.loading');

              if (snapshot.hasData) {
                final info = snapshot.data!;
                final versionPrefix = context.tr(
                  'settings.support.version_prefix',
                );

                versionString =
                    '$versionPrefix ${info.version}.${info.buildNumber}';
              }

              return CustomSettingsTile(
                icon: Icons.info_outline_rounded,
                title: context.tr('settings.support.app_version'),
                subtitle: versionString,
                showTrailing: false,
              );
            },
          ),
        ],
      ),
    );
  }
}
