import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon_badge.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../domain/entities/feedback.dart';
import '../../domain/repositories/feedback_repository.dart';
import '../bloc/history_bloc.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HistoryBloc(getIt<FeedbackRepository>())..add(const HistoryStarted()),
      child: Scaffold(
        appBar: AppBar(title: const Text('History')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: BlocBuilder<HistoryBloc, HistoryState>(
                builder: (context, state) {
                  switch (state.status) {
                    case HistoryStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case HistoryStatus.failure:
                      return _Message(
                        icon: Icons.error_outline_rounded,
                        title: 'Could not load history',
                        body: 'Something went wrong reading local data.',
                        action: AppButton(
                          label: 'Try again',
                          expand: false,
                          onPressed: () => context
                              .read<HistoryBloc>()
                              .add(const HistoryRefreshed()),
                        ),
                      );
                    case HistoryStatus.loaded:
                      if (state.items.isEmpty) {
                        return const _Message(
                          icon: Icons.inbox_outlined,
                          title: 'No feedback yet',
                          body:
                              'Submitted feedback will appear here, stored on this device.',
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        itemCount: state.items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, i) => FadeSlideIn(
                          key: ValueKey(state.items[i].id),
                          delay: Duration(milliseconds: 40 * (i > 8 ? 8 : i)),
                          child: _FeedbackCard(feedback: state.items[i]),
                        ),
                      );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.feedback});
  final Feedback feedback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final media = feedback.mediaPaths.length;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => Navigator.of(context)
            .pushNamed(AppRoutes.historyDetail, arguments: feedback),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('#${Formatters.shortId(feedback.id)}',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(fontFamily: 'monospace')),
                  ),
                  const Spacer(),
                  if (media > 0) ...[
                    const Icon(Icons.attach_file_rounded,
                        size: 14, color: AppColors.inkTertiary),
                    const SizedBox(width: 2),
                    Text('$media', style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(feedback.userDetails.name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(Formatters.truncate(feedback.bugDescription, 110),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Text(Formatters.dateTime(feedback.createdAt),
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(
      {required this.icon, required this.title, required this.body, this.action});
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconBadge(icon: icon, size: 56, dark: false),
              const SizedBox(height: AppSpacing.lg),
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(body,
                  textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
