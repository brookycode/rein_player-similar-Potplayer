import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/features/settings/models/settings.dart';

void main() {
  group('FrameSizeConfiguration', () {
    test('round trips transforms, margins, preferences, and custom presets',
        () {
      const configuration = FrameSizeConfiguration(
        transform: FrameSizeTransform(
          scaleX: 1.4,
          scaleY: 1.2,
          positionX: 0.15,
          positionY: -0.1,
        ),
        margins: FrameSizeMargins(top: 2, left: 3, right: 4, bottom: 5),
        marginsOnlyInFullscreen: true,
        rememberSizePosition: true,
        rememberMargins: true,
        customPresets: [
          FrameSizePreset(
            id: 'preset-1',
            name: 'Cinema',
            transform: FrameSizeTransform(
              scaleX: 1.4,
              scaleY: 1,
              positionX: 0.1,
              positionY: 0,
            ),
          ),
        ],
      );

      final restored = FrameSizeConfiguration.fromJson(configuration.toJson());

      expect(restored.transform, configuration.transform);
      expect(restored.margins, configuration.margins);
      expect(restored.marginsOnlyInFullscreen, isTrue);
      expect(restored.rememberSizePosition, isTrue);
      expect(restored.rememberMargins, isTrue);
      expect(restored.customPresets, hasLength(1));
      expect(restored.customPresets.single.name, 'Cinema');
      expect(
        restored.customPresets.single.transform.scaleX,
        configuration.customPresets.single.transform.scaleX,
      );
    });

    test('is included in application settings serialization', () {
      const configuration = FrameSizeConfiguration(
        transform: FrameSizeTransform(scaleX: 1.5, positionX: 0.1),
        margins: FrameSizeMargins(top: 2),
        rememberSizePosition: true,
        customPresets: [
          FrameSizePreset(
            id: 'cinema',
            name: 'Cinema',
            transform: FrameSizeTransform(scaleX: 1.5),
          ),
        ],
      );
      final settings = Settings()..frameSizeConfiguration = configuration;

      final restored = Settings.fromJson(settings.toJson());

      expect(
          restored.frameSizeConfiguration.transform, configuration.transform);
      expect(restored.frameSizeConfiguration.margins, configuration.margins);
      expect(restored.frameSizeConfiguration.rememberSizePosition, isTrue);
      expect(
        restored.frameSizeConfiguration.customPresets.single.name,
        'Cinema',
      );
    });

    test('falls back to neutral values for unsupported saved geometry', () {
      final restored = FrameSizeConfiguration.fromJson({
        'schemaVersion': FrameSizeConfiguration.schemaVersion,
        'transform': {
          'scaleX': 8,
          'scaleY': 1,
          'positionX': 0,
          'positionY': 0,
        },
        'margins': {'top': 0, 'left': 40, 'right': 0, 'bottom': 0},
        'rememberSizePosition': true,
        'customPresets': [
          {
            'id': 'invalid',
            'name': 'Out of range',
            'transform': {
              'scaleX': 8,
              'scaleY': 1,
              'positionX': 0,
              'positionY': 0,
            },
          },
        ],
      });

      expect(restored.transform, FrameSizeTransform.defaultValue);
      expect(restored.margins, FrameSizeMargins.defaultValue);
      expect(restored.customPresets, isEmpty);
      expect(restored.rememberSizePosition, isTrue);
    });

    test('keeps only unique valid custom presets and rejects reserved IDs', () {
      final restored = FrameSizeConfiguration.fromJson({
        'schemaVersion': FrameSizeConfiguration.schemaVersion,
        'customPresets': [
          {
            'id': 'one',
            'name': 'Cinema',
            'transform': FrameSizeTransform.defaultValue.toJson(),
          },
          {
            'id': 'two',
            'name': 'cinema',
            'transform': FrameSizeTransform.defaultValue.toJson(),
          },
          {
            'id': 'builtin:zoom-1',
            'name': 'Reserved',
            'transform': FrameSizeTransform.defaultValue.toJson(),
          },
        ],
      });

      expect(restored.customPresets, hasLength(1));
      expect(restored.customPresets.single.id, 'one');
    });
  });
}
