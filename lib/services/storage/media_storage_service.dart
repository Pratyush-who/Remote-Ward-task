import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

enum MediaType { image, video }

class MediaItem extends Equatable {
  const MediaItem({
    required this.path,
    required this.name,
    required this.type,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final MediaType type;
  final int sizeBytes;

  @override
  List<Object?> get props => [path, name, type, sizeBytes];
}

class MediaStorageException implements Exception {
  MediaStorageException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Picks media and copies it into the app's private media directory so it
/// survives cache clears and remains valid after restarts.
class MediaStorageService {
  MediaStorageService({ImagePicker? picker, Uuid? uuid})
      : _picker = picker ?? ImagePicker(),
        _uuid = uuid ?? const Uuid();

  final ImagePicker _picker;
  final Uuid _uuid;

  static const _videoExt = {'.mp4', '.mov', '.m4v', '.webm', '.3gp', '.mkv'};

  static MediaType typeOfPath(String path) =>
      _videoExt.contains(p.extension(path).toLowerCase())
          ? MediaType.video
          : MediaType.image;

  Future<Directory> _mediaDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'feedback_media'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<List<MediaItem>> pickImages() async {
    try {
      final files = await _picker.pickMultiImage();
      return [for (final f in files) await _store(f.path, MediaType.image)];
    } on PlatformException catch (e) {
      throw MediaStorageException(_describe(e));
    } on FileSystemException {
      throw MediaStorageException('Could not save the selected image.');
    }
  }

  Future<MediaItem?> pickVideo() async {
    try {
      final f = await _picker.pickVideo(source: ImageSource.gallery);
      if (f == null) return null;
      return await _store(f.path, MediaType.video);
    } on PlatformException catch (e) {
      throw MediaStorageException(_describe(e));
    } on FileSystemException {
      throw MediaStorageException('Could not save the selected video.');
    }
  }

  Future<MediaItem> _store(String sourcePath, MediaType type) async {
    final dir = await _mediaDir();
    final ext = p.extension(sourcePath);
    final original = p.basename(sourcePath);
    final dest = p.join(dir.path, '${_uuid.v4()}$ext');
    final copied = await File(sourcePath).copy(dest);
    return MediaItem(
      path: copied.path,
      name: original,
      type: type,
      sizeBytes: await copied.length(),
    );
  }

  /// Rebuilds a [MediaItem] for a path already inside app storage.
  Future<MediaItem?> describe(String path) async {
    final f = File(path);
    if (!await f.exists()) return null;
    return MediaItem(
      path: path,
      name: p.basename(path),
      type: typeOfPath(path),
      sizeBytes: await f.length(),
    );
  }

  Future<void> delete(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  String _describe(PlatformException e) {
    final code = e.code.toLowerCase();
    if (code.contains('denied') || code.contains('permission')) {
      return 'Permission denied. Allow photo access in system settings.';
    }
    return 'Could not open the media picker. Please try again.';
  }
}
