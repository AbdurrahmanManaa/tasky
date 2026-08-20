import 'package:flutter/material.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/features/settings/presentation/views/widgets/about_and_support_section.dart';
import 'package:tasky/features/settings/presentation/views/widgets/custom_settings_view_app_bar.dart';
import 'package:tasky/features/settings/presentation/views/widgets/data_management_section.dart';
import 'package:tasky/features/settings/presentation/views/widgets/preferences_section.dart';
import 'package:tasky/features/settings/presentation/views/widgets/privacy_and_security_section.dart';
import 'package:tasky/features/settings/presentation/views/widgets/profile_header.dart';

class SettingsViewBody extends StatelessWidget {
  const SettingsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: kHorizontalPadding),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            CustomSettingsViewAppBar(),
            SizedBox(height: 16),
            ProfileHeader(),
            SizedBox(height: 16),
            PreferencesSection(),
            SizedBox(height: 16),
            PrivacyAndSecuritySection(),
            SizedBox(height: 16),
            DataManagementSection(),
            SizedBox(height: 16),
            AboutAndSupportSection(),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
