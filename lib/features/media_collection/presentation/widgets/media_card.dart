import 'dart:io';

import 'package:flutter/material.dart' hide Feedback;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../services/storage/media_storage_service.dart';

/// Attachment card with thumbnail, type badge, file name and optional remove.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onRemove,
  });

  final MediaItem item;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isVideo = item.type == MediaType.video;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: AppMotion.medium,
      curve: Curves.easeOutBack,
      builder: (_, s, child) => Opacity(
        opacity: ((s - 0.92) / 0.08).clamp(0, 1),
        child: Transform.scale(scale: s, child: child),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MediaThumbnail(item: item),
                        if (isVideo)
                          const Center(
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Color(0x99000000),
                              child: Icon(Icons.play_arrow_rounded,
                                  color: Colors.white),
                            ),
                          ),
                        if (onRemove != null)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: _RoundIconButton(
                              icon: Icons.close_rounded,
                              tooltip: 'Remove ${item.name}',
                              onTap: onRemove!,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  '${isVideo ? 'Video' : 'Image'} · ${Formatters.fileSize(item.sizeBytes)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Image/video-aware thumbnail that degrades to a placeholder if the file is
/// missing or unreadable.
class MediaThumbnail extends StatelessWidget {
  const MediaThumbnail({super.key, required this.item});
  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    if (item.type == MediaType.video) {
      return const ColoredBox(
        color: AppColors.ink,
        child: Center(
            child: Icon(Icons.videocam_rounded,
                color: Colors.white54, size: 28)),
      );
    }
    return Image.file(
      File(item.path),
      fit: BoxFit.cover,
      cacheWidth: 400,
      errorBuilder: (_, _, _) => const MissingMediaPlaceholder(),
    );
  }
}

class MissingMediaPlaceholder extends StatelessWidget {
  const MissingMediaPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: Icon(Icons.broken_image_outlined,
            color: AppColors.inkTertiary, size: 28),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton(
      {required this.icon, required this.onTap, required this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
              color: Color(0xB3000000), shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );
  }
}
