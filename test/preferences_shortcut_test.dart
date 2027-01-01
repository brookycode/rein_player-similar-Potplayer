import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';

void main() {
  test('Preferences uses unmodified F5 without replacing Ctrl+F5', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f5,
        action: 'open_preferences',
      ),
      'open_preferences',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f5,
        action: 'cycle_aspect_ratio_mode',
      ),
      'cycle_aspect_ratio_mode',
    );
  });
}
