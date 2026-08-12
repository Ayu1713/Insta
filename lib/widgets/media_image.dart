import 'dart:io';

import 'package:flutter/material.dart';

import '../data/models/insight_data.dart';

class MediaImage extends StatelessWidget {
  const MediaImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
  });

  final String path;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;

  bool get _isAsset => path.startsWith('asset:');

  String get _resolved => _isAsset ? path.substring(6) : path;

  @override
  Widget build(BuildContext context) {
    if (_isAsset) {
      return Image.asset(
        _resolved,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    }
    final file = File(_resolved);
    if (!file.existsSync()) return _fallback();
    return Image.file(
      file,
      fit: fit,
      alignment: alignment,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }

  Widget _fallback() => Container(
        width: width,
        height: height,
        color: Colors.grey.shade800,
        alignment: Alignment.center,
        child: const Icon(Icons.image, color: Colors.white54),
      );
}

ImageProvider mediaImageProvider(String path) {
  if (path.startsWith('asset:')) {
    return AssetImage(path.substring(6));
  }
  return FileImage(File(path));
}

Widget profileAvatar(InsightData data, {double size = 36}) {
  return CircleAvatar(
    radius: size / 2,
    backgroundImage: mediaImageProvider(data.profileImagePath),
    backgroundColor: Colors.grey.shade700,
  );
}
