import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/screen_shell.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../../services/device/device_info_service.dart';
import '../../../../services/storage/media_storage_service.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';
import '../../../feedback_history/domain/repositories/feedback_repository.dart';
import '../bloc/media_collection_bloc.dart';
import '../widgets/media_card.dart';
import 'media_preview_page.dart';

class MediaCollectionPage extends StatelessWidget {
  const MediaCollectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MediaCollectionBloc(
        flow: getIt<FeedbackFlowCubit>(),
        media: getIt<MediaStorageService>(),
        repository: getIt<FeedbackRepository>(),
        deviceInfo: getIt<DeviceInfoService>(),
      )..add(const MediaRestored()),
      child: const _MediaCollectionView(),
    );
  }
}

class _MediaCollectionView extends StatelessWidget {
  const _MediaCollectionView();

  void _preview(BuildContext context, MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MediaPreviewPage(item: item)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<MediaCollectionBloc, MediaCollectionState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == MediaStatus.success) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.thankYou,
            (r) => r.isFirst,
            arguments: state.submittedId,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<MediaCollectionBloc>();
        final submitting = state.status == MediaStatus.submitting;
        final picking = state.status == MediaStatus.picking;
        return ScreenShell(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: state.busy ? null : () => Navigator.of(context).maybePop(),
            ),
          ),
          bottom: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Back',
                  variant: AppButtonVariant.secondary,
                  onPressed:
                      state.busy ? null : () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: AppButton(
                  label:
                      state.items.isEmpty ? 'Submit without media' : 'Submit',
                  icon: Icons.send_rounded,
                  isLoading: submitting,
                  onPressed: picking ? null : () => bloc.add(const MediaSubmitted()),
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FadeSlideIn(child: StepProgress(current: 2)),
              const SizedBox(height: AppSpacing.xl),
              FadeSlideIn(
                delay: const Duration(milliseconds: 70),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Add screenshots or video',
                        style: theme.textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Optional, but a picture is worth a thousand words.',
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnimatedSize(
                duration: AppMotion.medium,
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: state.error == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        child: GestureDetector(
                          onTap: () => bloc.add(const MediaErrorDismissed()),
                          child: InlineBanner(
                              message: state.error!, kind: BannerKind.error),
                        ),
                      ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: _UploadZone(
                  compact: state.items.isNotEmpty,
                  loading: picking,
                  onImages: submitting
                      ? null
                      : () => bloc.add(const MediaImagesRequested()),
                  onVideo: submitting
                      ? null
                      : () => bloc.add(const MediaVideoRequested()),
                ),
              ),
              AnimatedSize(
                duration: AppMotion.medium,
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: state.items.isEmpty
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${state.items.length} ATTACHMENT${state.items.length == 1 ? '' : 'S'}',
                                style: theme.textTheme.labelSmall),
                            const SizedBox(height: AppSpacing.md),
                            LayoutBuilder(builder: (context, c) {
                              const gap = 12.0;
                              final w = (c.maxWidth - gap) / 2;
                              return Wrap(
                                spacing: gap,
                                runSpacing: gap,
                                children: [
                                  for (final item in state.items)
                                    SizedBox(
                                      key: ValueKey(item.path),
                                      width: w,
                                      child: MediaCard(
                                        item: item,
                                        onTap: () => _preview(context, item),
                                        onRemove: submitting
                                            ? null
                                            : () => bloc
                                                .add(MediaRemoved(item.path)),
                                      ),
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UploadZone extends StatelessWidget {
  const _UploadZone({
    required this.compact,
    required this.loading,
    required this.onImages,
    required this.onVideo,
  });

  final bool compact;
  final bool loading;
  final VoidCallback? onImages;
  final VoidCallback? onVideo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          if (!compact) ...[
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                  color: AppColors.accentSoft, shape: BoxShape.circle),
              child: loading
                  ? const Padding(
                      padding: EdgeInsets.all(15),
                      child: CircularProgressIndicator(strokeWidth: 2.2))
                  : const Icon(Icons.cloud_upload_outlined,
                      color: AppColors.accent),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('No attachments yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Add images or a video from your gallery.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
          ],
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Add images',
                  icon: Icons.image_outlined,
                  variant: AppButtonVariant.secondary,
                  isLoading: compact && loading,
                  onPressed: loading ? null : onImages,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Add video',
                  icon: Icons.videocam_outlined,
                  variant: AppButtonVariant.secondary,
                  onPressed: loading ? null : onVideo,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
