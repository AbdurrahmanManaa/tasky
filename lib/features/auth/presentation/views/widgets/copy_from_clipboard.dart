import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tasky/core/utils/app_colors.dart';

class CopyFromClipboard extends StatelessWidget {
  final String? detectedOtpCode;
  final VoidCallback onPaste;

  const CopyFromClipboard({
    super.key,
    required this.detectedOtpCode,
    required this.onPaste,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: detectedOtpCode != null
          ? OutlinedButton.icon(
              onPressed: onPaste,
              icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
              label: Text(
                '${'auth.paste_code'.tr()}: $detectedOtpCode',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.color.primary,
                side: BorderSide(color: context.color.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
