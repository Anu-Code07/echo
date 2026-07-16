import 'dart:io';

import 'package:flutter/material.dart';

/// Renders remote URLs or local file paths (for optimistic posts).
class EchoMediaImage extends StatelessWidget {
  const EchoMediaImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;

  bool get _isLocal {
    if (url.startsWith('file://')) return true;
    if (url.startsWith('http://') || url.startsWith('https://')) return false;
    return url.startsWith('/');
  }

  String get _path => url.startsWith('file://') ? Uri.parse(url).toFilePath() : url;

  @override
  Widget build(BuildContext context) {
    if (_isLocal) {
      final file = File(_path);
      if (!file.existsSync()) {
        return ColoredBox(color: Colors.black12, child: SizedBox(width: width, height: height));
      }
      return Image.file(file, fit: fit, width: width, height: height, gaplessPlayback: true);
    }

    return Image.network(
      url,
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => ColoredBox(color: Colors.black12, child: SizedBox(width: width, height: height)),
    );
  }
}
