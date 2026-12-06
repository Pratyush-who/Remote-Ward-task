import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../services/storage/media_storage_service.dart';
import '../../../media_collection/presentation/pages/media_preview_page.dart';
import '../../../media_collection/presentation/widgets/media_card.dart';
import '../../domain/entities/feedback.dart';

class FeedbackDetailPage extends StatefulWidget {
  const FeedbackDetailPage({super.key, required this.feedback});
  final Feedback feedback;

  @override
  State<FeedbackDetailPage> createState() => _FeedbackDetailPageState();
}

class _FeedbackDetailPageState extends State<FeedbackDetailPage> {
  late final Future<List<MapEntry<String, MediaItem?>>> _media = _resolve();

  Future<List<MapEntry<String, MediaItem?>>> _resolve() async {
    final svc = getIt<MediaStorageService>();
    return [
      for (final path in widget.feedback.mediaPaths)
        MapEntry(path, await svc.describe(path)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.feedback;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                FadeSlideIn(
                  child: _Section(
                    label: 'REFERENCE',
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableText(f.id,
                              style: theme.textTheme.titleSmall?.copyWith(
                                  fontFamily: 'monospace',
                                  color: AppColors.ink)),
                        ),
                        IconButton(
                          tooltip: 'Copy ID',
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () =>
                              Clipboard.setData(ClipboardData(text: f.id)),
                        ),
                      ],
                    ),
                  ),
                ),
                _Section(
                  label: 'SUBMITTED',
                  child: Text(Formatters.dateTime(f.createdAt),
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: AppColors.ink)),
                ),
                _Section(
                  label: 'USER',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.userDetails.name,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(f.userDetails.email, style: theme.textTheme.bodyMedium),
                      Text(f.userDetails.phone, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                _Section(
                  label: 'ISSUE',
                  child: SelectableText(f.bugDescription,
                      style: theme.textTheme.bodyLarge
                          ?.copyWith(color: AppColors.ink)),
                ),
                _Section(
                  label: 'DEVICE',
                  child: Text(f.deviceInformation,
                      style: theme.textTheme.bodyMedium),
                ),
                _Section(
                  label: 'ATTACHMENTS (${f.mediaPaths.length})',
                  child: f.mediaPaths.isEmpty
                      ? Text('No media attached.',
                          style: theme.textTheme.bodyMedium)
                      : FutureBuilder(
                          future: _media,
                          builder: (context, snap) {
                            if (!snap.hasData) {
                              return const Padding(
                                padding: EdgeInsets.all(8),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              );
                            }
                            return LayoutBuilder(builder: (context, c) {
                              final w = (c.maxWidth - 12) / 2;
                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  for (final e in snap.data!)
                                    SizedBox(
                                      width: w,
                                      child: e.value == null
                                          ? const _MissingCard()
                                          : MediaCard(
                                              item: e.value!,
                                              onTap: () => Navigator.of(context)
                                                  .push(MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    MediaPreviewPage(
                                                        item: e.value!),
                                              )),
                                            ),
                                    ),
                                ],
                              );
                            });
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _MissingCard extends StatelessWidget {
  const _MissingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.broken_image_outlined,
              color: AppColors.inkTertiary, size: 32),
          const SizedBox(height: 8),
          Text('File unavailable',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
