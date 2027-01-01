import 'dart:convert';
import 'dart:io';

import 'package:rein_player/features/playback/controller/keyframe_index.dart';

class LinuxMediaInfoSnapshot {
  const LinuxMediaInfoSnapshot({
    this.formatName,
    this.formatLongName,
    this.duration,
    this.bitRate,
    this.streamCount,
    this.streams = const [],
  });

  final String? formatName;
  final String? formatLongName;
  final Duration? duration;
  final int? bitRate;
  final int? streamCount;
  final List<LinuxMediaStreamInfo> streams;

  String formatDuration() {
    final duration = this.duration;
    if (duration == null) return 'Unavailable';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return hours > 0
        ? '$hours:${minutes.toString().padLeft(2, '0')}:'
            '${seconds.toString().padLeft(2, '0')}'
        : '${minutes.toString().padLeft(2, '0')}:'
            '${seconds.toString().padLeft(2, '0')}';
  }

  static LinuxMediaInfoSnapshot parseJson(String output) {
    final decoded = jsonDecode(output);
    if (decoded is! Map) {
      throw const FormatException('ffprobe returned invalid media metadata.');
    }
    final format = decoded['format'] is Map
        ? Map<Object?, Object?>.from(decoded['format'] as Map)
        : const <Object?, Object?>{};
    final rawStreams =
        decoded['streams'] is List ? decoded['streams'] as List : const [];
    final streams = <LinuxMediaStreamInfo>[];
    for (final raw in rawStreams) {
      if (raw is Map) streams.add(LinuxMediaStreamInfo.fromJson(raw));
    }
    final durationSeconds = _parseDouble(format['duration']);
    final bitRate = _parseInt(format['bit_rate']);
    final streamCount = _parseInt(format['nb_streams']) ?? streams.length;
    return LinuxMediaInfoSnapshot(
      formatName: _parseString(format['format_name']),
      formatLongName: _parseString(format['format_long_name']),
      duration: durationSeconds == null
          ? null
          : Duration(microseconds: (durationSeconds * 1000000).round()),
      bitRate: bitRate,
      streamCount: streamCount,
      streams: streams,
    );
  }
}

class LinuxMediaStreamInfo {
  const LinuxMediaStreamInfo({
    required this.index,
    required this.type,
    this.codecName,
    this.profile,
    this.width,
    this.height,
    this.sampleRate,
    this.channels,
    this.channelLayout,
    this.bitRate,
    this.language,
    this.title,
  });

  final int index;
  final String type;
  final String? codecName;
  final String? profile;
  final int? width;
  final int? height;
  final int? sampleRate;
  final int? channels;
  final String? channelLayout;
  final int? bitRate;
  final String? language;
  final String? title;

  factory LinuxMediaStreamInfo.fromJson(Map raw) {
    final tags = raw['tags'] is Map
        ? Map<Object?, Object?>.from(raw['tags'] as Map)
        : const <Object?, Object?>{};
    return LinuxMediaStreamInfo(
      index: _parseInt(raw['index']) ?? 0,
      type: _parseString(raw['codec_type']) ?? 'unknown',
      codecName: _parseString(raw['codec_name']),
      profile: _parseString(raw['profile']),
      width: _parseInt(raw['width']),
      height: _parseInt(raw['height']),
      sampleRate: _parseInt(raw['sample_rate']),
      channels: _parseInt(raw['channels']),
      channelLayout: _parseString(raw['channel_layout']),
      bitRate: _parseInt(raw['bit_rate']),
      language: _parseString(tags['language']),
      title: _parseString(tags['title']),
    );
  }
}

class LinuxHostInfoSnapshot {
  const LinuxHostInfoSnapshot({
    required this.processorCount,
    required this.totalMemoryBytes,
  });

  final int processorCount;
  final int? totalMemoryBytes;
}

class LinuxSystemInfo {
  const LinuxSystemInfo();

  static const _timeout = Duration(seconds: 12);
  static const _maxOutputCharacters = 65536;

  Future<LinuxMediaInfoSnapshot> probeMedia(String location) async {
    final filePath = localMediaPath(location);
    if (filePath == null) {
      throw const FormatException(
          'Media metadata is available only for local files.');
    }
    if (!await File(filePath).exists()) {
      throw FileSystemException(
          'The local media file does not exist.', filePath);
    }
    final arguments = [
      '-v',
      'error',
      '-show_entries',
      'format=format_name,format_long_name,duration,bit_rate,nb_streams:',
      'stream=index,codec_type,codec_name,profile,width,height,sample_rate,'
          'channels,channel_layout,bit_rate:',
      'stream_tags=language,title',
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
    return LinuxMediaInfoSnapshot.parseJson(output);
  }

  Future<LinuxHostInfoSnapshot> hostInfo() async {
    var processorCount = Platform.numberOfProcessors;
    int? totalMemoryBytes;
    if (Platform.isLinux) {
      try {
        final cpuInfo = await File('/proc/cpuinfo').readAsString();
        final processorLines = cpuInfo
            .split(RegExp(r'\r?\n'))
            .where((line) => line.startsWith('processor'))
            .length;
        if (processorLines > 0) processorCount = processorLines;
      } on FileSystemException {
        // Keep Platform.numberOfProcessors as the portable fallback.
      }
      try {
        final memoryInfo = await File('/proc/meminfo').readAsString();
        final match = RegExp(r'^MemTotal:\s+([0-9]+)\s+kB', multiLine: true)
            .firstMatch(memoryInfo);
        if (match != null) {
          final kib = int.tryParse(match.group(1)!);
          if (kib != null) totalMemoryBytes = kib * 1024;
        }
      } on FileSystemException {
        // Memory remains unavailable if /proc/meminfo is restricted.
      }
    }
    return LinuxHostInfoSnapshot(
      processorCount: processorCount,
      totalMemoryBytes: totalMemoryBytes,
    );
  }
}

String? _parseString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _parseInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('$value');
}

double? _parseDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value');
}
