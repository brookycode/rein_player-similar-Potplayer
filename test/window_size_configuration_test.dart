import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/player_frame/controller/window_size_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/models/window_size_configuration.dart';

void main() {
  group('WindowSizeConfiguration', () {
    test('defaults to the captured four desktop presets', () {
      expect(
        WindowSizeConfiguration.fromJson(null).desktopSizePercentages,
        [30, 45, 60, 75],
      );
    });

    test('round-trips settings and falls back for invalid percentage values',
        () {
      const configuration = WindowSizeConfiguration(
        desktopSizePercentages: [25, 40, 65, 90],
      );
      final settings = Settings()..windowSizeConfiguration = configuration;
      final restored = Settings.fromJson(settings.toJson());
      expect(restored.windowSizeConfiguration, configuration);

      final invalid = WindowSizeConfiguration.fromJson({
        'schemaVersion': WindowSizeConfiguration.schemaVersion,
        'desktopSizePercentages': [25, 40, 0, 90],
      });
      expect(invalid, WindowSizeConfiguration.defaultValue);
    });
  });

  group('window size calculations', () {
    test('constrains dimensions to the current work area', () {
      expect(
        constrainWindowSize(
          requested: const Size(2000, 1600),
          available: const Size(1920, 1080),
          minimum: const Size(420, 350),
        ),
        const Size(1350, 1080),
      );
    });

    test('fits a video ratio while accounting for non-video controls', () {
      expect(
        windowHeightForVideoAspectRatio(
          videoAspectRatio: 16 / 9,
          windowWidth: 1920,
          nonVideoHeight: 150,
        ),
        1230,
      );
    });

    test('rejects invalid requested sizes and ratios', () {
      expect(
        () => constrainWindowSize(
          requested: const Size(double.nan, 600),
          available: const Size(1920, 1080),
          minimum: const Size(420, 350),
        ),
        throwsArgumentError,
      );
      expect(
        () => windowHeightForVideoAspectRatio(
          videoAspectRatio: 0,
          windowWidth: 800,
          nonVideoHeight: 100,
        ),
        throwsArgumentError,
      );
    });
  });
}
