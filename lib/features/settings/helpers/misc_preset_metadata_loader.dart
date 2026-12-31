import 'dart:convert';
import 'dart:io';

import 'package:rein_player/features/playback/controller/keyframe_index.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/settings/models/misc_preset.dart';

class MiscPresetMetadataLoader {
  const MiscPresetMetadataLoader();

  static const _timeout = Duration(seconds: 12);
  static const _maxOutputCharacters = 65536;

  Future<MediaPresetMetadata> load(VideoOrAudioItem media) async {
    final fileName = media.name;
    final filePath = localMediaPath(media.location);
    if (filePath == null) {
      return MediaPresetMetadata(fileName: fileName);
    }

    final arguments = [
      '-v',
      'error',
      '-select_streams',
      'v:0',
      '-show_entries',
      'format=duration:stream=width,height,avg_frame_rate,r_frame_rate',
      '-of',
      'json',
      filePath,
    ];
    final result = await Process.run(
      'ffprobe',
      arguments,
      runInShell: false,
    ).timeout(_timeout);
    if (result.exitCode != 0) {
      throw ProcessException(
        'ffprobe',
        arguments,
        result.stderr.toString().trim(),
        result.exitCode,
      );
    }
    final output = result.stdout.toString();
    if (output.length > _maxOutputCharacters) {
      throw const FormatException('ffprobe metadata output exceeded 64 KiB.');
    }
    return parseOutput(output, fileName: fileName);
  }

  static MediaPresetMetadata parseOutput(
    String output, {
    required String fileName,
  }) {
    final decoded = jsonDecode(output);
    if (decoded is! Map) {
      throw const FormatException('ffprobe returned invalid media metadata.');
    }

    final rawFormat = decoded['format'];
    final rawStreams = decoded['streams'];
    final format = rawFormat is Map ? rawFormat : const <Object?, Object?>{};
    final streams = rawStreams is List ? rawStreams : const <Object?>[];
    Map? videoStream;
    for (final stream in streams) {
      if (stream is Map) {
        videoStream = stream;
        break;
      }
    }
    final width = _positiveInteger(videoStream?['width']);
    final height = _positiveInteger(videoStream?['height']);
    final fps = _parseFrameRate(videoStream?['avg_frame_rate']) ??
        _parseFrameRate(videoStream?['r_frame_rate']);

    return MediaPresetMetadata(
      fileName: fileName,
      durationSeconds: _positiveDouble(format['duration']),
      width: width,
      height: height,
      framesPerSecond: fps,
    );
  }
}

int? _positiveInteger(Object? value) {
  if (value is! num || !value.isFinite || value % 1 != 0 || value <= 0) {
    return null;
  }
  return value.toInt();
}

double? _positiveDouble(Object? value) {
  final number = value is num ? value.toDouble() : double.tryParse('$value');
  if (number == null || !number.isFinite || number <= 0) return null;
  return number;
}

double? _parseFrameRate(Object? value) {
  if (value is! String) return null;
  final parts = value.split('/');
  if (parts.length == 2) {
    final numerator = double.tryParse(parts[0]);
    final denominator = double.tryParse(parts[1]);
    if (numerator == null ||
        denominator == null ||
        !numerator.isFinite ||
        !denominator.isFinite ||
        numerator <= 0 ||
        denominator <= 0) {
      return null;
    }
    return numerator / denominator;
  }
  final rate = double.tryParse(value);
  return rate != null && rate.isFinite && rate > 0 ? rate : null;
}
