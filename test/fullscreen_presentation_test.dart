import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/player_frame/controller/keyboard_shortcut_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

void main() {
  group('matchesFullscreenStretchShortcut', () {
    test('matches Ctrl+Enter outside text inputs', () {
      expect(
        matchesFullscreenStretchShortcut(
          pressedKey: LogicalKeyboardKey.enter,
          configuredKey: LogicalKeyboardKey.enter,
          controlPressed: true,
          altPressed: false,
          shiftPressed: false,
          textInputFocused: false,
        ),
        isTrue,
      );
    });

    test('does not consume unmodified Enter or text input', () {
      expect(
        matchesFullscreenStretchShortcut(
          pressedKey: LogicalKeyboardKey.enter,
          configuredKey: LogicalKeyboardKey.enter,
          controlPressed: false,
          altPressed: false,
          shiftPressed: false,
          textInputFocused: false,
        ),
        isFalse,
      );
      expect(
        matchesFullscreenStretchShortcut(
          pressedKey: LogicalKeyboardKey.enter,
          configuredKey: LogicalKeyboardKey.enter,
          controlPressed: true,
          altPressed: false,
          shiftPressed: false,
          textInputFocused: true,
        ),
        isFalse,
      );
    });
  });

  group('nextFullscreenPresentation', () {
    test('enters the requested presentation from windowed mode', () {
      expect(
        nextFullscreenPresentation(
          FullscreenPresentation.windowed,
          FullscreenPresentation.stretch,
        ),
        FullscreenPresentation.stretch,
      );
    });

    test('repeating the active presentation exits fullscreen', () {
      expect(
        nextFullscreenPresentation(
          FullscreenPresentation.stretch,
          FullscreenPresentation.stretch,
        ),
        FullscreenPresentation.windowed,
      );
    });

    test('switches directly between fullscreen presentations', () {
      expect(
        nextFullscreenPresentation(
          FullscreenPresentation.keepAspectRatio,
          FullscreenPresentation.stretch,
        ),
        FullscreenPresentation.stretch,
      );
    });
  });

  group('shouldStayOnTop', () {
    test('supports each automatic mode based on media state', () {
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: false,
          mode: StayOnTopMode.never,
          hasMedia: true,
          isPlaying: true,
        ),
        isFalse,
      );
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: false,
          mode: StayOnTopMode.whenMediaOpen,
          hasMedia: false,
          isPlaying: false,
        ),
        isFalse,
      );
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: false,
          mode: StayOnTopMode.whenMediaOpen,
          hasMedia: true,
          isPlaying: false,
        ),
        isTrue,
      );
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: false,
          mode: StayOnTopMode.always,
          hasMedia: false,
          isPlaying: false,
        ),
        isTrue,
      );
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: false,
          mode: StayOnTopMode.whilePlaying,
          hasMedia: true,
          isPlaying: false,
        ),
        isFalse,
      );
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: false,
          mode: StayOnTopMode.whilePlaying,
          hasMedia: true,
          isPlaying: true,
        ),
        isTrue,
      );
    });

    test('manual pin and fullscreen take precedence over Never', () {
      expect(
        shouldStayOnTop(
          manuallyPinned: true,
          fullscreen: false,
          mode: StayOnTopMode.never,
          hasMedia: false,
          isPlaying: false,
        ),
        isTrue,
      );
      expect(
        shouldStayOnTop(
          manuallyPinned: false,
          fullscreen: true,
          mode: StayOnTopMode.never,
          hasMedia: false,
          isPlaying: false,
        ),
        isTrue,
      );
    });
  });
}
