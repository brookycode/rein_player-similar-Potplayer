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
      '-show_entries',
      'format=duration:format_tags=album:'
          'stream=codec_type,width,height,avg_frame_rate,r_frame_rate,codec_tag_string:'
          'stream_tags=album',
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
    final streamMaps = streams.whereType<Map>().toList();
    Map? videoStream;
    for (final stream in streamMaps) {
      if (stream['codec_type'] == 'video') {
        videoStream = stream;
        break;
      }
    }
    videoStream ??= streamMaps.cast<Map?>().firstWhere(
          (stream) => stream?['width'] != null || stream?['height'] != null,
          orElse: () => null,
        );
    final albumName = _readTag(format['tags'], 'album') ??
        _firstStreamTag(streamMaps, 'album');
    final rawFourCc = videoStream?['codec_tag_string'];
    final videoFourCc =
        rawFourCc is String && rawFourCc.trim().isNotEmpty ? rawFourCc : null;
    final width = _positiveInteger(videoStream?['width']);
    final height = _positiveInteger(videoStream?['height']);
    final fps = _parseFrameRate(videoStream?['avg_frame_rate']) ??
        _parseFrameRate(videoStream?['r_frame_rate']);

    return MediaPresetMetadata(
      fileName: fileName,
      albumName: albumName,
      videoFourCc: videoFourCc,
      durationSeconds: _positiveDouble(format['duration']),
      width: width,
      height: height,
      framesPerSecond: fps,
    );
  }
}

String? _firstStreamTag(List<Map> streams, String name) {
  for (final stream in streams) {
    final value = _readTag(stream['tags'], name);
    if (value != null) return value;
  }
  return null;
}

String? _readTag(Object? tags, String name) {
  if (tags is! Map) return null;
  for (final entry in tags.entries) {
    if (entry.key is String &&
        (entry.key as String).toLowerCase() == name.toLowerCase() &&
        entry.value is String &&
        (entry.value as String).trim().isNotEmpty) {
      return (entry.value as String).trim();
    }
  }
  return null;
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
