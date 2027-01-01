import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/controller/linux_update_check_service.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  group('Linux Preferences settings', () {
    test('new desktop preferences default conservatively', () {
      final settings = Settings.fromJson({});

      expect(settings.appThemePreference, AppThemePreference.dark);
      expect(settings.checkUpdatesAtStartup, isTrue);
      expect(settings.trayIconEnabled, isFalse);
      expect(settings.systemMediaControlsEnabled, isFalse);
      expect(settings.globalMediaShortcutsEnabled, isFalse);
      expect(settings.restoreLastWindowState, isFalse);
      expect(settings.playLastLocalMediaAtStartup, isFalse);
      expect(settings.preventScreenSaverDuringPlayback, isFalse);
      expect(settings.pauseOnWindowMinimize, isFalse);
      expect(settings.pauseOnWindowFocusLost, isFalse);
      expect(settings.touchGesturesEnabled, isFalse);
      expect(settings.mouseWheelAction, MouseWheelAction.volume);
    });

    test('new desktop preferences survive serialization', () {
      final settings = Settings(
        appThemePreference: AppThemePreference.system,
        trayIconEnabled: true,
        systemMediaControlsEnabled: true,
        globalMediaShortcutsEnabled: true,
        restoreLastWindowState: true,
        lastWindowWidth: 1280,
        lastWindowHeight: 720,
        lastWindowMaximized: true,
        playLastLocalMediaAtStartup: true,
        lastOpenedLocalMediaPath: '/home/user/video.mkv',
        preventScreenSaverDuringPlayback: true,
        pauseOnWindowMinimize: true,
        pauseOnWindowFocusLost: true,
        touchGesturesEnabled: true,
        touchGesturesOnlyDuringPlayback: false,
        mouseClickAction: MouseClickAction.playPause,
        mouseWheelAction: MouseWheelAction.seek,
      );

      final restored = Settings.fromJson(settings.toJson());

      expect(restored.appThemePreference, AppThemePreference.system);
      expect(restored.trayIconEnabled, isTrue);
      expect(restored.systemMediaControlsEnabled, isTrue);
      expect(restored.globalMediaShortcutsEnabled, isTrue);
      expect(restored.restoreLastWindowState, isTrue);
      expect(restored.lastWindowWidth, 1280);
      expect(restored.lastWindowHeight, 720);
      expect(restored.lastWindowMaximized, isTrue);
      expect(restored.playLastLocalMediaAtStartup, isTrue);
      expect(restored.lastOpenedLocalMediaPath, '/home/user/video.mkv');
      expect(restored.preventScreenSaverDuringPlayback, isTrue);
      expect(restored.pauseOnWindowMinimize, isTrue);
      expect(restored.pauseOnWindowFocusLost, isTrue);
      expect(restored.touchGesturesEnabled, isTrue);
      expect(restored.touchGesturesOnlyDuringPlayback, isFalse);
      expect(restored.mouseClickAction, MouseClickAction.playPause);
      expect(restored.mouseWheelAction, MouseWheelAction.seek);
    });

    test('invalid saved enum values use safe defaults', () {
      final settings = Settings.fromJson({
        RpKeysConstants.appThemePreferenceKey: 'unsupported',
        RpKeysConstants.mouseClickActionKey: 'unsupported',
        RpKeysConstants.mouseWheelActionKey: 'unsupported',
      });

      expect(settings.appThemePreference, AppThemePreference.dark);
      expect(settings.mouseClickAction, MouseClickAction.switchToPlayer);
      expect(settings.mouseWheelAction, MouseWheelAction.volume);
    });
  });

  group('Linux update version comparison', () {
    test('compares release and prerelease versions', () {
      expect(
        LinuxUpdateCheckService.isVersionNewer('v1.2.0', '1.1.99'),
        isTrue,
      );
      expect(
        LinuxUpdateCheckService.isVersionNewer('1.2.0', '1.2.0-rc.2'),
        isTrue,
      );
      expect(
        LinuxUpdateCheckService.isVersionNewer('1.2.0-rc.2', '1.2.0-rc.10'),
        isFalse,
      );
      expect(
        LinuxUpdateCheckService.isVersionNewer('1.2.0+build.2', '1.2.0'),
        isFalse,
      );
      expect(
        LinuxUpdateCheckService.isVersionNewer('1.2.0', '1.2.0'),
        isFalse,
      );
    });

    test('rejects invalid version values explicitly', () {
      expect(
        () => LinuxUpdateCheckService.isVersionNewer('latest', '1.0.0'),
        throwsFormatException,
      );
    });
  });
}
