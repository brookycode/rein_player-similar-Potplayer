import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/features/settings/models/settings.dart';

void main() {
  group('AspectRatioConfiguration', () {
    test('preserves defaults and round-trips the custom ratio', () {
      expect(
        AspectRatioConfiguration.fromJson(null).mode,
        AspectRatioMode.keepAspectRatio,
      );
      expect(
        AspectRatioConfiguration.fromJson(null).aspectRatioOverride,
        AspectRatioOverride.original,
      );

      const configuration = AspectRatioConfiguration(
        mode: AspectRatioMode.stretchKeepingAspectRatio,
        aspectRatioOverride: AspectRatioOverride.custom,
        customWidth: 21,
        customHeight: 9,
      );
      final restored =
          AspectRatioConfiguration.fromJson(configuration.toJson());

      expect(restored.mode, AspectRatioMode.stretchKeepingAspectRatio);
      expect(restored.aspectRatioOverride, AspectRatioOverride.custom);
      expect(restored.customWidth, 21);
      expect(restored.customHeight, 9);
      expect(restored.aspectRatio(displayAspectRatio: 16 / 9), 21 / 9);
    });

    test('uses requested display/source ratio and fixed override ratios', () {
      expect(
        const AspectRatioConfiguration(
          aspectRatioOverride: AspectRatioOverride.display,
        ).aspectRatio(displayAspectRatio: 16 / 10),
        16 / 10,
      );
      expect(
        const AspectRatioConfiguration(
          aspectRatioOverride: AspectRatioOverride.original,
        ).aspectRatio(displayAspectRatio: 16 / 10),
        isNull,
      );
      expect(
        const AspectRatioConfiguration(
          aspectRatioOverride: AspectRatioOverride.ratio16x9,
        ).aspectRatio(displayAspectRatio: 4 / 3),
        16 / 9,
      );
    });

    test('maps presentation modes to fit semantics and output scale', () {
      expect(
        AspectRatioMode.keepAspectRatio.outputScale,
        1,
      );
      expect(
        AspectRatioMode.stretchKeepingAspectRatio.fillsOutputPreservingAspect,
        isTrue,
      );
      expect(AspectRatioMode.stretch.stretchesToOutput, isTrue);
      expect(AspectRatioMode.halfOutputSize.outputScale, 0.5);
      expect(AspectRatioMode.outputSize.outputScale, 1);
      expect(AspectRatioMode.oneAndHalfOutputSize.outputScale, 1.5);
      expect(AspectRatioMode.doubleOutputSize.outputScale, 2);
    });

    test('fullscreen presentation takes precedence over aspect-ratio mode', () {
      const configuration = AspectRatioConfiguration(
        mode: AspectRatioMode.stretchKeepingAspectRatio,
      );
      expect(
        configuration.effectiveMode(
          fullscreenKeepAspectRatio: true,
          fullscreenStretch: false,
        ),
        AspectRatioMode.keepAspectRatio,
      );
      expect(
        configuration.effectiveMode(
          fullscreenKeepAspectRatio: true,
          fullscreenStretch: true,
        ),
        AspectRatioMode.stretch,
      );
      expect(
        configuration.effectiveMode(
          fullscreenKeepAspectRatio: false,
          fullscreenStretch: false,
        ),
        AspectRatioMode.stretchKeepingAspectRatio,
      );
    });

    test('invalid modes and custom ratio dimensions fall back safely', () {
      final restored = AspectRatioConfiguration.fromJson({
        'schemaVersion': AspectRatioConfiguration.schemaVersion,
        'mode': 'unknown',
        'override': 'unknown',
        'customWidth': 0,
        'customHeight': 10001,
      });

      expect(restored, AspectRatioConfiguration.defaultValue);
    });

    test('is persisted as part of application settings', () {
      const configuration = AspectRatioConfiguration(
        mode: AspectRatioMode.stretch,
        aspectRatioOverride: AspectRatioOverride.ratio16x10,
      );
      final settings = Settings()..aspectRatioConfiguration = configuration;

      final restored = Settings.fromJson(settings.toJson());

      expect(restored.aspectRatioConfiguration.mode, AspectRatioMode.stretch);
      expect(
        restored.aspectRatioConfiguration.aspectRatioOverride,
        AspectRatioOverride.ratio16x10,
      );
    });
  });
}
