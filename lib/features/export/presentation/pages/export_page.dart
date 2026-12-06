import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_badge.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/screen_shell.dart';
import '../../../../services/device/biometric_service.dart';
import '../../../../services/storage/export_storage_service.dart';
import '../../../authentication/domain/auth_repository.dart';
import '../../../feedback_history/domain/repositories/feedback_repository.dart';
import '../../data/csv_service.dart';
import '../bloc/export_bloc.dart';

class ExportPage extends StatelessWidget {
  const ExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ExportBloc(
        repository: getIt<FeedbackRepository>(),
        auth: getIt<AuthRepository>(),
        biometrics: getIt<BiometricService>(),
        csv: getIt<CsvService>(),
        storage: getIt<ExportStorageService>(),
      )..add(const ExportStarted()),
      child: const _ExportView(),
    );
  }
}

class _ExportView extends StatelessWidget {
  const _ExportView();

  static const _included = [
    ('Device owner', 'The signed-in account'),
    ('User details', 'Name, email and phone'),
    ('Bug / issue', 'Reference ID and summary'),
    ('User device', 'Model, OS and app version'),
    ('Description & media', 'Full text and attachment paths'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<ExportBloc, ExportState>(
      builder: (context, state) {
        final bloc = context.read<ExportBloc>();
        final label = switch (state.status) {
          ExportStatus.authenticating => "Verifying it's you…",
          ExportStatus.generating => 'Creating CSV…',
          _ => 'Export CSV',
        };
        return ScreenShell(
          appBar: AppBar(title: const Text('Export')),
          bottom: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                label: label,
                icon: Icons.fingerprint_rounded,
                isLoading: state.busy,
                onPressed: state.count == 0
                    ? null
                    : () => bloc.add(const ExportRequested()),
              ),
              if (state.status == ExportStatus.success) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Share file',
                  icon: Icons.ios_share_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => bloc.add(const ExportShareRequested()),
                ),
              ],
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideIn(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL RECORDS', style: theme.textTheme.labelSmall),
                      const SizedBox(height: AppSpacing.sm),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: state.count.toDouble()),
                        duration: AppMotion.slow,
                        curve: AppMotion.curve,
                        builder: (_, v, _) => Text('${v.round()}',
                            style: theme.textTheme.displaySmall),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("What's included", style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    for (final c in _included)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(Icons.check_rounded,
                                  size: 16, color: AppColors.accent),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(TextSpan(children: [
                                TextSpan(
                                    text: c.$1,
                                    style: theme.textTheme.titleSmall),
                                TextSpan(
                                    text: '  ${c.$2}',
                                    style: theme.textTheme.bodyMedium),
                              ])),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const AppIconBadge(
                            icon: Icons.lock_outline_rounded,
                            size: 32,
                            dark: false),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Fingerprint, face or device PIN is required before exporting.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: AppMotion.medium,
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: switch (state.status) {
                  ExportStatus.success => Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: InlineBanner(
                        kind: BannerKind.success,
                        message:
                            'Exported ${state.count} record${state.count == 1 ? '' : 's'} to ${state.location}.',
                      ),
                    ),
                  ExportStatus.failure => Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: InlineBanner(
                        kind: BannerKind.error,
                        message: state.message ?? 'Export failed.',
                      ),
                    ),
                  _ => const SizedBox(width: double.infinity),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
