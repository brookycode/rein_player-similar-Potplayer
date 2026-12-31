import 'package:flutter_test/flutter_test.dart';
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

    test('only reads duration and video metadata when required', () {
      final fileNameRule =
          MiscPresetRule.fromJson({'fileNameContains': 'sample'});
      final videoRule = MiscPresetRule.fromJson({'minWidth': 1280});

      expect(fileNameRule.requiresVideoMetadata, isFalse);
      expect(videoRule.requiresVideoMetadata, isTrue);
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
        "format": {"duration": "90.5"},
        "streams": [{
          "width": 1920,
          "height": 1080,
          "avg_frame_rate": "0/0",
          "r_frame_rate": "30000/1001"
        }]
      }
      ''',
      fileName: 'sample.mkv',
    );

    expect(metadata.fileName, 'sample.mkv');
    expect(metadata.durationSeconds, 90.5);
    expect(metadata.width, 1920);
    expect(metadata.height, 1080);
    expect(metadata.aspectRatio, closeTo(16 / 9, 0.0001));
    expect(metadata.framesPerSecond, closeTo(29.97, 0.01));
  });
}
