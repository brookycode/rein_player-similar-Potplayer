import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/subtitle_settings.dart';

void main() {
  test('legacy settings keep the existing subtitle style defaults', () {
    final settings = SubtitleSettings.fromJson(const {});
    final style = settings.toTextStyle();

    expect(settings.fontSize, 20.0);
    expect(settings.isBold, isFalse);
    expect(settings.isItalic, isFalse);
    expect(settings.isUnderlined, isFalse);
    expect(settings.isStrikethrough, isFalse);
    expect(settings.letterSpacing, 0.0);
    expect(style.fontWeight, FontWeight.normal);
    expect(style.fontStyle, FontStyle.normal);
    expect(style.decoration, TextDecoration.none);
    expect(style.letterSpacing, 0.0);
  });

  test(
    'new font styles persist and are reflected in the rendered text style',
    () {
      final settings = SubtitleSettings(
        isBold: true,
        isItalic: true,
        isUnderlined: true,
        isStrikethrough: true,
        letterSpacing: 2.5,
      );
      final restored = SubtitleSettings.fromJson(settings.toJson());
      final style = restored.toTextStyle();

      expect(restored.isBold, isTrue);
      expect(restored.isItalic, isTrue);
      expect(restored.isUnderlined, isTrue);
      expect(restored.isStrikethrough, isTrue);
      expect(restored.letterSpacing, 2.5);
      expect(style.fontWeight, FontWeight.bold);
      expect(style.fontStyle, FontStyle.italic);
      expect(
        style.decoration,
        TextDecoration.combine([
          TextDecoration.underline,
          TextDecoration.lineThrough,
        ]),
      );
      expect(style.letterSpacing, 2.5);
    },
  );

  test('saved letter spacing is clamped to supported slider bounds', () {
    final tooWide = SubtitleSettings.fromJson({'subtitleLetterSpacing': 20});
    final tooNarrow = SubtitleSettings.fromJson({'subtitleLetterSpacing': -10});

    expect(tooWide.letterSpacing, 8.0);
    expect(tooNarrow.letterSpacing, -2.0);
  });
}
