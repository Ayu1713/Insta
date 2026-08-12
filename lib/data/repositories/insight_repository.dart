import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants.dart';
import '../models/insight_data.dart';

class InsightRepository {
  Future<File> _dataFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, AppConstants.insightFileName));
  }

  Future<Directory> mediaDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final media = Directory(p.join(dir.path, 'media'));
    if (!await media.exists()) {
      await media.create(recursive: true);
    }
    return media;
  }

  Future<InsightData> load() async {
    try {
      final file = await _dataFile();
      if (await file.exists()) {
        final raw = await file.readAsString();
        final data =
            InsightData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        // Older installs may have empty videoPath — fall back to bundled sample
        if (data.videoPath.trim().isEmpty) {
          return data.copyWith(
            videoPath: 'asset:${AppConstants.defaultAssetVideo}',
          );
        }
        return data;
      }
    } catch (_) {
      // fall through to seed
    }
    return InsightData.seed();
  }

  Future<void> save(InsightData data) async {
    final file = await _dataFile();
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data.toJson()));
  }

  /// Copies a picked file into app documents and returns a non-asset path.
  Future<String> persistMedia(String sourcePath, String preferredName) async {
    final media = await mediaDir();
    final ext = p.extension(sourcePath);
    final dest = File(p.join(media.path, '$preferredName$ext'));
    await File(sourcePath).copy(dest.path);
    return dest.path;
  }

  Future<void> resetToSeed() async {
    await save(InsightData.seed());
  }
}
