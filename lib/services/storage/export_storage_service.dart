import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExportSaveResult {
  const ExportSaveResult({required this.displayLocation, required this.filePath});

  /// Human-readable place, e.g. "Downloads/FeedbackHub".
  final String displayLocation;

  /// A real file path usable for sharing.
  final String filePath;
}

class ExportStorageException implements Exception {
  ExportStorageException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Writes the CSV to the public Downloads folder (MediaStore / scoped storage
/// on Android) and optionally shares it.
class ExportStorageService {
  static const _folder = 'FeedbackHub';

  Future<ExportSaveResult> saveCsv(String fileName, String content) async {
    try {
      // Always write a temp copy first: needed for sharing and as MediaStore input.
      final tmpDir = await getTemporaryDirectory();
      final tmp = File(p.join(tmpDir.path, fileName));
      await tmp.writeAsString(content, flush: true);

      if (!kIsWeb && Platform.isAndroid) {
        await MediaStore.ensureInitialized();
        MediaStore.appFolder = _folder;
        final saved = await MediaStore().saveFile(
          tempFilePath: tmp.path,
          dirType: DirType.download,
          dirName: DirName.download,
        );
        if (saved == null) {
          throw ExportStorageException('Android refused to save the file.');
        }
        return ExportSaveResult(
          displayLocation: 'Downloads/$_folder',
          filePath: tmp.path,
        );
      }

      final downloads =
          await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(downloads.path, _folder));
      await dir.create(recursive: true);
      final out = await File(p.join(dir.path, fileName))
          .writeAsString(content, flush: true);
      return ExportSaveResult(displayLocation: dir.path, filePath: out.path);
    } on ExportStorageException {
      rethrow;
    } on FileSystemException catch (e) {
      throw ExportStorageException(
          'Could not write the file (${e.osError?.message ?? e.message}).');
    } catch (_) {
      throw ExportStorageException('Could not save the CSV file.');
    }
  }

  Future<void> share(String filePath) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, mimeType: 'text/csv')],
        subject: 'FeedbackHub export',
      ),
    );
  }
}
