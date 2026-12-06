import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

enum BannerKind { error, success, info }

/// Compact status message used for form-level errors and success notes.
class InlineBanner extends StatelessWidget {
  const InlineBanner({super.key, required this.message, required this.kind});

  final String message;
  final BannerKind kind;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (kind) {
      BannerKind.error => (
          AppColors.errorSoft,
          AppColors.error,
          Icons.error_outline_rounded
        ),
      BannerKind.success => (
          AppColors.successSoft,
          AppColors.success,
          Icons.check_circle_outline_rounded
        ),
      BannerKind.info => (
          AppColors.accentSoft,
          AppColors.accent,
          Icons.info_outline_rounded
        ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: fg, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
