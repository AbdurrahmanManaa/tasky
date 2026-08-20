import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/presentation/views/secure_account_view.dart';
import 'package:tasky/core/utils/app_colors.dart';

class GuestProfileCard extends StatelessWidget {
  final DateTime createdAt;

  const GuestProfileCard({super.key, required this.createdAt});

  @override
  Widget build(BuildContext context) {
    final expirationDate = createdAt.add(const Duration(days: 30));
    final remainingDays = expirationDate
        .difference(DateTime.now().toUtc())
        .inDays;
    final daysLeft = remainingDays > 0 ? remainingDays : 0;
    final isCritical = daysLeft <= 7;
    final colors = context.color;

    return Card(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isCritical ? colors.error : colors.primary,
          width: isCritical ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCritical ? Icons.warning_amber_rounded : Icons.info_outline,
                  color: isCritical ? colors.error : Colors.orangeAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  'settings.preferences.guest_banner_title'.tr(),
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'settings.preferences.guest_banner_desc'.tr(
                namedArgs: {'days': '$daysLeft'},
              ),
              style: TextStyle(color: colors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCritical ? colors.error : colors.primary,
                  foregroundColor: isCritical
                      ? Colors.white
                      : colors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Navigator.pushNamed(context, SecureAccountView.routeName);
                },
                child: Text(
                  'settings.preferences.guest_banner_btn'.tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
