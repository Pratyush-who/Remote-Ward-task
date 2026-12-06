import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// Segmented progress indicator for the feedback submission journey.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current});

  /// Zero-based index of the current step.
  final int current;

  static const labels = ['Details', 'Issue', 'Media'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: 'Step ${current + 1} of ${labels.length}: ${labels[current]}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: i <= current ? 1 : 0),
                    duration: AppMotion.slow,
                    curve: AppMotion.curve,
                    builder: (_, v, __) => Container(
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: Color.lerp(
                            AppColors.border, AppColors.accent, v),
                      ),
                    ),
                  ),
                ),
                if (i < labels.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'STEP ${current + 1} OF ${labels.length}  ·  ${labels[current].toUpperCase()}',
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
