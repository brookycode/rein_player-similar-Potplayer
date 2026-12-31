import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/helpers/linux_power_source_reader.dart';
import 'package:rein_player/features/settings/helpers/misc_preset_metadata_loader.dart';
import 'package:rein_player/features/settings/models/misc_preset.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  group('MiscPresetRule', () {
    test('matches case-insensitive file names and inclusive metadata ranges',
        () {
      final rule = MiscPresetRule.fromJson({
        'fileNameContains': 'concert',
        'albumNameContains': 'live set',
        'videoFourCc': 'avc1',
        'powerSource': 'ac',
        'minDurationSeconds': 60,
        'maxDurationSeconds': 120,
        'minWidth': 1920,
        'maxWidth': 3840,
        'minHeight': 1080,
        'maxHeight': 2160,
        'minFramesPerSecond': 23.976,
        'maxFramesPerSecond': 60,
        'minAspectRatio': 1.7,
        'maxAspectRatio': 1.8,
      });

      expect(
        rule.matches(
          const MediaPresetMetadata(
            fileName: 'Live Concert.mkv',
            albumName: 'Summer Live Set',
            videoFourCc: 'AVC1',
            onAcPower: true,
            durationSeconds: 60,
            width: 1920,
            height: 1080,
            framesPerSecond: 60,
          ),
        ),
        isTrue,
      );
      expect(
        rule.matches(
          const MediaPresetMetadata(
            fileName: 'concert.mkv',
            albumName: 'summer live set',
            videoFourCc: 'avc1',
            onAcPower: false,
            durationSeconds: 59,
            width: 1920,
            height: 1080,
            framesPerSecond: 30,
          ),
        ),
        isFalse,
      );
    });

    test('requires a condition and rejects invalid ranges and values', () {
      expect(
          const MiscPresetRule().matches(
            const MediaPresetMetadata(fileName: 'video.mkv'),
          ),
          isFalse);
      expect(
        () => MiscPresetRule.fromJson({
          'minWidth': 1920,
          'maxWidth': 1280,
        }),
        throwsFormatException,
      );
      expect(
        () => MiscPresetRule.fromJson({'minHeight': 1.5}),
        throwsFormatException,
      );
    });

    test('identifies metadata and power-source requirements', () {
      final fileNameRule =
          MiscPresetRule.fromJson({'fileNameContains': 'sample'});
      final videoRule = MiscPresetRule.fromJson({'minWidth': 1280});
      final albumRule =
          MiscPresetRule.fromJson({'albumNameContains': 'soundtrack'});
      final powerRule = MiscPresetRule.fromJson({'powerSource': 'battery'});

      expect(fileNameRule.requiresVideoMetadata, isFalse);
      expect(videoRule.requiresVideoMetadata, isTrue);
      expect(albumRule.requiresVideoMetadata, isTrue);
      expect(powerRule.requiresPowerSource, isTrue);
    });
  });

  test('preset snapshots exclude local paths and keep them on overlay', () {
    final localSettings = Settings(
      subtitleSearchPaths: const ['/home/user/subtitles'],
      mpvAudioOutputDevice: 'local-device',
    );
    final presetSettings = capturePresetSettings(
      Settings(
        subtitleSearchPaths: const ['/preset/subtitles'],
        mpvAudioOutputDevice: 'preset-device',
      ),
    );

    expect(
      presetSettings.containsKey(RpKeysConstants.subtitleSearchPathsKey),
      isFalse,
    );
    expect(
      presetSettings.containsKey(RpKeysConstants.mpvAudioOutputDeviceKey),
      isFalse,
    );

    final merged = Settings.fromJson(
      localSettings.toJson()..addAll(presetSettings),
    );
    expect(merged.subtitleSearchPaths, ['/home/user/subtitles']);
    expect(merged.mpvAudioOutputDevice, 'local-device');
  });

  test('ffprobe output reads video metadata and falls back to nominal FPS', () {
    final metadata = MiscPresetMetadataLoader.parseOutput(
      '''
      {
        "format": {
          "duration": "90.5",
          "tags": {"ALBUM": "Soundtrack Format"}
        },
        "streams": [{
          "codec_type": "audio",
          "tags": {"ALBUM": "Soundtrack"}
        }, {
          "codec_type": "video",
          "width": 1920,
          "height": 1080,
          "avg_frame_rate": "0/0",
          "r_frame_rate": "30000/1001",
          "codec_tag_string": "avc1"
        }]
      }
      ''',
      fileName: 'sample.mkv',
    );

    expect(metadata.fileName, 'sample.mkv');
    expect(metadata.albumName, 'Soundtrack Format');
    expect(metadata.videoFourCc, 'avc1');
    expect(metadata.durationSeconds, 90.5);
    expect(metadata.width, 1920);
    expect(metadata.height, 1080);
    expect(metadata.aspectRatio, closeTo(16 / 9, 0.0001));
    expect(metadata.framesPerSecond, closeTo(29.97, 0.01));
  });

  test('preset transfer round-trips validated settings and rule fields', () {
    final preset = MiscPreset(
      id: 'existing-id',
      name: 'Portable profile',
      settings: capturePresetSettings(
        Settings(subtitleSearchPaths: const ['/ignored/local/path']),
      ),
      autoRule: const MiscPresetRule(
        albumNameContains: 'soundtrack',
        videoFourCc: 'avc1',
        powerSource: PresetPowerSource.battery,
      ),
    );
    final encoded = MiscPresetTransfer.encode(preset);
    final currentSettings = Settings(
      subtitleSearchPaths: const ['/keep/local/path'],
      mpvAudioOutputDevice: 'local-output',
    );
    final imported = MiscPresetTransfer.decode(
      encoded,
      id: 'new-id',
      currentSettings: currentSettings,
    );
    final merged = Settings.fromJson(
      currentSettings.toJson()..addAll(imported.settings),
    );

    expect(imported.id, 'new-id');
    expect(imported.name, preset.name);
    expect(imported.settings, preset.settings);
    expect(imported.autoRule?.albumNameContains, 'soundtrack');
    expect(imported.autoRule?.videoFourCc, 'avc1');
    expect(imported.autoRule?.powerSource, PresetPowerSource.battery);
    expect(merged.subtitleSearchPaths, ['/keep/local/path']);
    expect(merged.mpvAudioOutputDevice, 'local-output');
    expect(
      () => MiscPresetTransfer.decode(
        '{"format":"unsupported","schemaVersion":1,"preset":{}}',
        id: 'new-id',
        currentSettings: Settings(),
      ),
      throwsFormatException,
    );
    expect(
      () => MiscPresetTransfer.decode(
        'x' * (MiscPresetTransfer.maxFileBytes + 1),
        id: 'new-id',
        currentSettings: currentSettings,
      ),
      throwsFormatException,
    );
  });

  test('Linux power-source reader distinguishes AC, battery, and unavailable',
      () async {
    final root = await Directory.systemTemp.createTemp('rp-power-source-');
    try {
      final ac = Directory('${root.path}/AC');
      final battery = Directory('${root.path}/BAT0');
      await ac.create();
      await battery.create();
      await File('${ac.path}/type').writeAsString('Mains');
      await File('${ac.path}/online').writeAsString('1');
      await File('${battery.path}/type').writeAsString('Battery');
      expect(
        await LinuxPowerSourceReader(
          powerSupplyDirectory: root.path,
        ).readOnAcPower(),
        isTrue,
      );

      await File('${ac.path}/online').writeAsString('0');
      expect(
        await LinuxPowerSourceReader(
          powerSupplyDirectory: root.path,
        ).readOnAcPower(),
        isFalse,
      );

      await ac.delete(recursive: true);
      await battery.delete(recursive: true);
      expect(
        await LinuxPowerSourceReader(
          powerSupplyDirectory: root.path,
        ).readOnAcPower(),
        isNull,
      );
    } finally {
      await root.delete(recursive: true);
    }
  });
}
