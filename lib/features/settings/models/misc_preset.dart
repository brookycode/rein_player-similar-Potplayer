import 'dart:convert';

import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

enum PresetPowerSource { ac, battery }

class MiscPreset {
  const MiscPreset({
    required this.id,
    required this.name,
    required this.settings,
    this.autoRule,
  });

  static const int maxNameLength = 64;

  final String id;
  final String name;
  final Map<String, dynamic> settings;
  final MiscPresetRule? autoRule;

  MiscPreset copyWith({
    String? name,
    Map<String, dynamic>? settings,
    MiscPresetRule? autoRule,
    bool clearAutoRule = false,
  }) {
    return MiscPreset(
      id: id,
      name: name ?? this.name,
      settings: settings ?? this.settings,
      autoRule: clearAutoRule ? null : autoRule ?? this.autoRule,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'settings': settings,
        'autoRule': autoRule?.toJson(),
      };

  static MiscPreset fromJson(
    Object? value, {
    required Settings currentSettings,
  }) {
    if (value is! Map) {
      throw const FormatException('Preset entry must be an object.');
    }
    final id = value['id'];
    final name = value['name'];
    final rawSettings = value['settings'];
    if (id is! String || id.isEmpty || id.length > 100) {
      throw const FormatException('Preset ID is invalid.');
    }
    if (name is! String ||
        name.trim().isEmpty ||
        name.trim().length > maxNameLength ||
        name.contains(RegExp(r'[\r\n]'))) {
      throw const FormatException('Preset name is invalid.');
    }
    if (rawSettings is! Map) {
      throw const FormatException('Preset settings must be an object.');
    }
    final settings = <String, dynamic>{
      for (final entry in rawSettings.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
    final mergedSettings = currentSettings.toJson()..addAll(settings);
    final validatedSettings = Settings.fromJson(mergedSettings);
    final rawRule = value['autoRule'];

    return MiscPreset(
      id: id,
      name: name.trim(),
      settings: capturePresetSettings(validatedSettings),
      autoRule: rawRule == null ? null : MiscPresetRule.fromJson(rawRule),
    );
  }
}

class MiscPresetTransfer {
  const MiscPresetTransfer._();

  static const format = 'rein_player.misc_preset';
  static const schemaVersion = 1;
  static const maxFileBytes = 1024 * 1024;

  static String encode(MiscPreset preset) {
    final contents = const JsonEncoder.withIndent('  ').convert({
      'format': format,
      'schemaVersion': schemaVersion,
      'preset': {
        'name': preset.name,
        'settings': preset.settings,
        'autoRule': preset.autoRule?.toJson(),
      },
    });
    if (utf8.encode(contents).length > maxFileBytes) {
      throw const FormatException('Preset export exceeds the 1 MiB limit.');
    }
    return contents;
  }

  static MiscPreset decode(
    String contents, {
    required String id,
    required Settings currentSettings,
  }) {
    if (utf8.encode(contents).length > maxFileBytes) {
      throw const FormatException('Preset import exceeds the 1 MiB limit.');
    }
    final decoded = jsonDecode(contents);
    if (decoded is! Map ||
        decoded['format'] != format ||
        decoded['schemaVersion'] != schemaVersion) {
      throw const FormatException('Preset file has an unsupported format.');
    }
    final rawPreset = decoded['preset'];
    if (rawPreset is! Map) {
      throw const FormatException('Preset file does not contain a preset.');
    }
    final presetData = <String, dynamic>{
      for (final entry in rawPreset.entries)
        if (entry.key is String) entry.key as String: entry.value,
      'id': id,
    };
    return MiscPreset.fromJson(
      presetData,
      currentSettings: currentSettings,
    );
  }
}

class MiscPresetRule {
  const MiscPresetRule({
    this.fileNameContains = '',
    this.albumNameContains = '',
    this.videoFourCc = '',
    this.powerSource,
    this.minDurationSeconds,
    this.maxDurationSeconds,
    this.minWidth,
    this.maxWidth,
    this.minHeight,
    this.maxHeight,
    this.minFramesPerSecond,
    this.maxFramesPerSecond,
    this.minAspectRatio,
    this.maxAspectRatio,
  });

  final String fileNameContains;
  final String albumNameContains;
  final String videoFourCc;
  final PresetPowerSource? powerSource;
  final double? minDurationSeconds;
  final double? maxDurationSeconds;
  final int? minWidth;
  final int? maxWidth;
  final int? minHeight;
  final int? maxHeight;
  final double? minFramesPerSecond;
  final double? maxFramesPerSecond;
  final double? minAspectRatio;
  final double? maxAspectRatio;

  bool get hasConditions =>
      fileNameContains.trim().isNotEmpty ||
      albumNameContains.trim().isNotEmpty ||
      videoFourCc.trim().isNotEmpty ||
      powerSource != null ||
      minDurationSeconds != null ||
      maxDurationSeconds != null ||
      minWidth != null ||
      maxWidth != null ||
      minHeight != null ||
      maxHeight != null ||
      minFramesPerSecond != null ||
      maxFramesPerSecond != null ||
      minAspectRatio != null ||
      maxAspectRatio != null;

  bool get requiresVideoMetadata =>
      albumNameContains.trim().isNotEmpty ||
      videoFourCc.trim().isNotEmpty ||
      minDurationSeconds != null ||
      maxDurationSeconds != null ||
      minWidth != null ||
      maxWidth != null ||
      minHeight != null ||
      maxHeight != null ||
      minFramesPerSecond != null ||
      maxFramesPerSecond != null ||
      minAspectRatio != null ||
      maxAspectRatio != null;

  bool get requiresPowerSource => powerSource != null;

  bool matches(MediaPresetMetadata metadata) {
    if (!hasConditions) return false;
    if (fileNameContains.trim().isNotEmpty &&
        !metadata.fileName
            .toLowerCase()
            .contains(fileNameContains.trim().toLowerCase())) {
      return false;
    }
    if (albumNameContains.trim().isNotEmpty &&
        !(metadata.albumName ?? '')
            .toLowerCase()
            .contains(albumNameContains.trim().toLowerCase())) {
      return false;
    }
    if (videoFourCc.trim().isNotEmpty &&
        (metadata.videoFourCc ?? '').toLowerCase() !=
            videoFourCc.trim().toLowerCase()) {
      return false;
    }
    if (powerSource != null &&
        metadata.onAcPower != (powerSource == PresetPowerSource.ac)) {
      return false;
    }
    return _matchesRange(
          metadata.durationSeconds,
          minDurationSeconds,
          maxDurationSeconds,
        ) &&
        _matchesIntegerRange(metadata.width, minWidth, maxWidth) &&
        _matchesIntegerRange(metadata.height, minHeight, maxHeight) &&
        _matchesRange(
          metadata.framesPerSecond,
          minFramesPerSecond,
          maxFramesPerSecond,
        ) &&
        _matchesRange(
          metadata.aspectRatio,
          minAspectRatio,
          maxAspectRatio,
        );
  }

  Map<String, dynamic> toJson() => {
        'fileNameContains': fileNameContains,
        'albumNameContains': albumNameContains,
        'videoFourCc': videoFourCc,
        'powerSource': powerSource?.name,
        'minDurationSeconds': minDurationSeconds,
        'maxDurationSeconds': maxDurationSeconds,
        'minWidth': minWidth,
        'maxWidth': maxWidth,
        'minHeight': minHeight,
        'maxHeight': maxHeight,
        'minFramesPerSecond': minFramesPerSecond,
        'maxFramesPerSecond': maxFramesPerSecond,
        'minAspectRatio': minAspectRatio,
        'maxAspectRatio': maxAspectRatio,
      };

  static MiscPresetRule fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Automatic rule must be an object.');
    }
    final fileNameContains = value['fileNameContains'] ?? '';
    if (fileNameContains is! String || fileNameContains.length > 256) {
      throw const FormatException(
          'Automatic rule file-name condition is invalid.');
    }
    final albumNameContains = value['albumNameContains'] ?? '';
    if (albumNameContains is! String || albumNameContains.length > 256) {
      throw const FormatException(
        'Automatic rule album-name condition is invalid.',
      );
    }
    final videoFourCc = value['videoFourCc'] ?? '';
    if (videoFourCc is! String ||
        videoFourCc.length > 16 ||
        videoFourCc.contains(RegExp(r'[\r\n]'))) {
      throw const FormatException('Automatic rule video FourCC is invalid.');
    }
    final rawPowerSource = value['powerSource'];
    final PresetPowerSource? powerSource = switch (rawPowerSource) {
      null => null,
      'ac' => PresetPowerSource.ac,
      'battery' => PresetPowerSource.battery,
      _ => throw const FormatException(
          'Automatic rule power source is invalid.',
        ),
    };
    final rule = MiscPresetRule(
      fileNameContains: fileNameContains,
      albumNameContains: albumNameContains,
      videoFourCc: videoFourCc.trim(),
      powerSource: powerSource,
      minDurationSeconds: _optionalDouble(
        value['minDurationSeconds'],
        min: 0,
        max: 604800,
      ),
      maxDurationSeconds: _optionalDouble(
        value['maxDurationSeconds'],
        min: 0,
        max: 604800,
      ),
      minWidth: _optionalInteger(value['minWidth'], min: 1, max: 32768),
      maxWidth: _optionalInteger(value['maxWidth'], min: 1, max: 32768),
      minHeight: _optionalInteger(value['minHeight'], min: 1, max: 32768),
      maxHeight: _optionalInteger(value['maxHeight'], min: 1, max: 32768),
      minFramesPerSecond: _optionalDouble(
        value['minFramesPerSecond'],
        min: 0.01,
        max: 480,
      ),
      maxFramesPerSecond: _optionalDouble(
        value['maxFramesPerSecond'],
        min: 0.01,
        max: 480,
      ),
      minAspectRatio: _optionalDouble(
        value['minAspectRatio'],
        min: 0.01,
        max: 100,
      ),
      maxAspectRatio: _optionalDouble(
        value['maxAspectRatio'],
        min: 0.01,
        max: 100,
      ),
    );
    _validateRange(rule.minDurationSeconds, rule.maxDurationSeconds);
    _validateRange(rule.minWidth, rule.maxWidth);
    _validateRange(rule.minHeight, rule.maxHeight);
    _validateRange(rule.minFramesPerSecond, rule.maxFramesPerSecond);
    _validateRange(rule.minAspectRatio, rule.maxAspectRatio);
    return rule;
  }
}

class MediaPresetMetadata {
  const MediaPresetMetadata({
    required this.fileName,
    this.albumName,
    this.videoFourCc,
    this.onAcPower,
    this.durationSeconds,
    this.width,
    this.height,
    this.framesPerSecond,
  });

  final String fileName;
  final String? albumName;
  final String? videoFourCc;
  final bool? onAcPower;
  final double? durationSeconds;
  final int? width;
  final int? height;
  final double? framesPerSecond;

  double? get aspectRatio {
    final videoWidth = width;
    final videoHeight = height;
    if (videoWidth == null || videoHeight == null || videoHeight == 0) {
      return null;
    }
    return videoWidth / videoHeight;
  }
}

Map<String, dynamic> capturePresetSettings(Settings settings) {
  final serialized = settings.toJson()
    ..removeWhere((key, _) => _presetExcludedSettingKeys.containsKey(key));
  return jsonDecode(jsonEncode(serialized)) as Map<String, dynamic>;
}

bool _matchesRange(num? value, num? minimum, num? maximum) {
  if (minimum == null && maximum == null) return true;
  if (value == null || !value.isFinite) return false;
  return (minimum == null || value >= minimum) &&
      (maximum == null || value <= maximum);
}

bool _matchesIntegerRange(int? value, int? minimum, int? maximum) =>
    _matchesRange(value, minimum, maximum);

double? _optionalDouble(
  Object? value, {
  required double min,
  required double max,
}) {
  if (value == null) return null;
  if (value is! num || !value.isFinite || value < min || value > max) {
    throw const FormatException('Automatic rule number is out of range.');
  }
  return value.toDouble();
}

int? _optionalInteger(
  Object? value, {
  required int min,
  required int max,
}) {
  if (value == null) return null;
  if (value is! num ||
      !value.isFinite ||
      value % 1 != 0 ||
      value < min ||
      value > max) {
    throw const FormatException('Automatic rule integer is out of range.');
  }
  return value.toInt();
}

void _validateRange(num? minimum, num? maximum) {
  if (minimum != null && maximum != null && minimum > maximum) {
    throw const FormatException('Automatic rule minimum exceeds maximum.');
  }
}

const _presetExcludedSettingKeys = <String, bool>{
  RpKeysConstants.subtitleSearchPathsKey: true,
  RpKeysConstants.playerIdleLogoPathKey: true,
  RpKeysConstants.playbackBackendKey: true,
  RpKeysConstants.mpvAudioOutputDeviceKey: true,
  RpKeysConstants.gstreamerAudioOutputDeviceKey: true,
  RpKeysConstants.vlcAudioOutputDeviceKey: true,
  RpKeysConstants.mpvHardwareDecodingEnabledKey: true,
  RpKeysConstants.gstreamerVideoSinkKey: true,
  RpKeysConstants.gstreamerVideoShaderKey: true,
  RpKeysConstants.gstreamerVideoShaderPathKey: true,
  RpKeysConstants.gstreamerVideoShaderStackPathsKey: true,
  RpKeysConstants.gstreamerVideoPostResizeShaderStackPathsKey: true,
  RpKeysConstants.mpvVapourSynthScriptPathKey: true,
  RpKeysConstants.mpvIccProfilePathKey: true,
  RpKeysConstants.captureArea1XKey: true,
  RpKeysConstants.captureArea1YKey: true,
  RpKeysConstants.captureArea1WidthKey: true,
  RpKeysConstants.captureArea1HeightKey: true,
  RpKeysConstants.captureArea2XKey: true,
  RpKeysConstants.captureArea2YKey: true,
  RpKeysConstants.captureArea2WidthKey: true,
  RpKeysConstants.captureArea2HeightKey: true,
  RpKeysConstants.captureOutputDirectoryKey: true,
  RpKeysConstants.urlHistoryKey: true,
  RpKeysConstants.lastOpenedLocalMediaPathKey: true,
  RpKeysConstants.navigatorHomeDirectoryKey: true,
};
