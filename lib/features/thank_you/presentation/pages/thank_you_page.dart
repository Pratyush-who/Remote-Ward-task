import 'dart:math' as math;

import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/screen_shell.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';

class ThankYouPage extends StatelessWidget {
  const ThankYouPage({super.key, required this.feedbackId});
  final String feedbackId;

  void _another(BuildContext context) {
    // Only the in-memory draft is reset; Hive data is never touched here.
    getIt<FeedbackFlowCubit>().reset();
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _another(context);
      },
      child: ScreenShell(
        padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: 'Submit another feedback',
              icon: Icons.add_rounded,
              onPressed: () => _another(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'View history',
              variant: AppButtonVariant.ghost,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.history),
            ),
          ],
        ),
        child: Column(
          children: [
            const _SuccessMark(),
            const SizedBox(height: AppSpacing.xl),
            FadeSlideIn(
              delay: const Duration(milliseconds: 500),
              child: Column(
                children: [
                  Text('Thank you!', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Your feedback has been saved securely on this device.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            FadeSlideIn(
              delay: const Duration(milliseconds: 650),
              child: _ReferenceCard(id: feedbackId),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('REFERENCE ID', style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  id,
                  style: theme.textTheme.titleSmall?.copyWith(
                      fontFamily: 'monospace', color: AppColors.ink),
                ),
              ),
              IconButton(
                tooltip: 'Copy ID',
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: id));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                        content: Text('Copied ${Formatters.shortId(id)}…')));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Circle that draws itself, followed by a check mark stroke.
class _SuccessMark extends StatefulWidget {
  const _SuccessMark();

  @override
  State<_SuccessMark> createState() => _SuccessMarkState();
}

class _SuccessMarkState extends State<_SuccessMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Success',
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => SizedBox(
          width: 96,
          height: 96,
          child: CustomPaint(painter: _CheckPainter(_c.value)),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 3;
    final fill = Curves.easeOut.transform((t * 1.4).clamp(0, 1));
    canvas.drawCircle(
        c, r, Paint()..color = AppColors.successSoft.withValues(alpha: fill));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.success;
    final sweep = Curves.easeOutCubic.transform((t / 0.6).clamp(0, 1));
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2,
        2 * math.pi * sweep, false, ring);

    final tick = Curves.easeOut.transform(((t - 0.5) / 0.5).clamp(0, 1));
    if (tick > 0) {
      final p1 = Offset(size.width * 0.30, size.height * 0.52);
      final p2 = Offset(size.width * 0.44, size.height * 0.66);
      final p3 = Offset(size.width * 0.70, size.height * 0.38);
      final path = Path()..moveTo(p1.dx, p1.dy);
      final l1 = (p2 - p1).distance, l2 = (p3 - p2).distance;
      final len = (l1 + l2) * tick;
      if (len <= l1) {
        final f = len / l1;
        path.lineTo(p1.dx + (p2.dx - p1.dx) * f, p1.dy + (p2.dy - p1.dy) * f);
      } else {
        final f = (len - l1) / l2;
        path
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p2.dx + (p3.dx - p2.dx) * f, p2.dy + (p3.dy - p2.dy) * f);
      }
      canvas.drawPath(path, ring..strokeWidth = 4);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}
