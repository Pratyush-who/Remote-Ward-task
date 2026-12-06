import 'dart:io';

import 'package:flutter/material.dart' hide Feedback;
import 'package:video_player/video_player.dart';

import '../../../../services/storage/media_storage_service.dart';
import '../widgets/media_card.dart';

/// Full-screen preview for an image (pinch to zoom) or a video.
class MediaPreviewPage extends StatelessWidget {
  const MediaPreviewPage({super.key, required this.item});
  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(item.name,
            style: const TextStyle(color: Colors.white, fontSize: 15)),
      ),
      body: SafeArea(
        child: item.type == MediaType.image
            ? InteractiveViewer(
                maxScale: 5,
                child: Center(
                  child: Image.file(
                    File(item.path),
                    errorBuilder: (_, _, _) => const _Unavailable(),
                  ),
                ),
              )
            : _VideoView(path: item.path),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();
  @override
  Widget build(BuildContext context) => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
              width: 120, height: 120, child: MissingMediaPlaceholder()),
          SizedBox(height: 12),
          Text('This file is no longer available',
              style: TextStyle(color: Colors.white70)),
        ],
      );
}

class _VideoView extends StatefulWidget {
  const _VideoView({required this.path});
  final String path;

  @override
  State<_VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<_VideoView> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      if (!File(widget.path).existsSync()) throw StateError('missing');
      final c = VideoPlayerController.file(File(widget.path));
      _controller = c;
      await c.initialize();
      c.setLooping(true);
      await c.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (_failed) return const Center(child: _Unavailable());
    if (c == null || !c.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white));
    }
    return Center(
      child: GestureDetector(
        onTap: () => setState(() => c.value.isPlaying ? c.pause() : c.play()),
        child: Stack(
          alignment: Alignment.center,
          children: [
            AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)),
            if (!c.value.isPlaying)
              const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0x99000000),
                child: Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 36),
              ),
          ],
        ),
      ),
    );
  }
}
