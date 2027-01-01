import 'dart:io';

import 'package:flutter/services.dart';

enum FileType { any, image, video, audio, media, custom }

class PlatformFile {
  const PlatformFile({
    required this.name,
    required this.path,
  });

  final String name;
  final String? path;
}

class FilePicker {
  static const MethodChannel _channel =
      MethodChannel('rein_player/native_playback');

  static Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool allowMultiple = false,
  }) async {
    final result = await _channel.invokeMethod<List<Object?>>(
      'pickFiles',
      {
        'dialogTitle': dialogTitle,
        'initialDirectory': initialDirectory,
        'type': type.name,
        'allowedExtensions': allowedExtensions,
        'allowMultiple': allowMultiple,
      },
    );
    return (result ?? const [])
        .whereType<String>()
        .map((path) => PlatformFile(
              name: path.split(Platform.pathSeparator).last,
              path: path,
            ))
        .toList();
  }

  static Future<String?> getDirectoryPath({
    String? dialogTitle,
    String? initialDirectory,
  }) async {
    return _channel.invokeMethod<String>(
      'pickDirectory',
      {
        'dialogTitle': dialogTitle,
        'initialDirectory': initialDirectory,
      },
    );
  }

  static Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
  }) async {
    final path = await _channel.invokeMethod<String>(
      'saveFile',
      {
        'dialogTitle': dialogTitle,
        'initialDirectory': initialDirectory,
        'fileName': fileName,
        'allowedExtensions': allowedExtensions,
      },
    );
    if (path == null) return null;
    final uri = Uri.file(path);
    await File(path).writeAsBytes(bytes, flush: true);
    return uri;
  }
}
