import 'dart:async';
import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class LinuxTrayController extends GetxController {
  static LinuxTrayController get to => Get.find();

  TrayIcon? _trayIcon;
  Menu? _menu;
  Image? _trayImage;
  final List<MenuItem> _menuItems = [];

  @override
  void onReady() {
    super.onReady();
    if (Platform.isLinux && SettingsController.to.settings.trayIconEnabled) {
      unawaited(_enableWithLog());
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('The system tray is available on Linux only.');
    }
    if (!enabled) {
      await windowManager.setPreventClose(false);
      _destroyTray();
      return;
    }
    if (_trayIcon != null) return;
    if (!await _hasCompatibleTrayHost()) {
      throw UnsupportedError(
        'No StatusNotifier tray host is available in this desktop session.',
      );
    }

    final trayIcon = TrayIcon.create();
    if (trayIcon == null) {
      throw StateError('The desktop could not create a system tray icon.');
    }
    final menu = Menu.create();
    final trayImage = ImageAsset.fromAsset('assets/icons/potplayer-icon.png');
    if (menu == null || trayImage == null) {
      trayIcon.dispose();
      menu?.dispose();
      trayImage?.dispose();
      throw StateError(
          'The tray menu or application icon could not be loaded.');
    }

    try {
      trayIcon.icon = trayImage;
      trayIcon.setTooltip('Rein Player');
      _addMenuItem(menu, LocaleKeys.preferencesOpen.tr, _showWindow);
      menu.addSeparator();
      _addMenuItem(
        menu,
        LocaleKeys.kbdPlayPause.tr,
        () => _controlPlayback('play_pause'),
      );
      _addMenuItem(
        menu,
        LocaleKeys.kbdNextTrack.tr,
        () => _controlPlayback('next_track'),
      );
      _addMenuItem(
        menu,
        LocaleKeys.kbdPreviousTrack.tr,
        () => _controlPlayback('previous_track'),
      );
      menu.addSeparator();
      _addMenuItem(menu, LocaleKeys.preferencesTrayQuit.tr, _quit);
      trayIcon.setContextMenu(menu);
      trayIcon.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
      if (!trayIcon.setVisible(true)) {
        throw StateError('The desktop rejected the system tray icon.');
      }
      await windowManager.setPreventClose(true);
      _trayIcon = trayIcon;
      _menu = menu;
      _trayImage = trayImage;
    } on Object {
      trayIcon.setVisible(false);
      trayIcon.setContextMenu(null);
      trayIcon.dispose();
      menu.dispose();
      trayImage.dispose();
      _disposeMenuItems();
      await windowManager.setPreventClose(false);
      rethrow;
    }
  }

  void _addMenuItem(Menu menu, String label, Future<void> Function() action) {
    final item = MenuItem.createWithLabelAndType(
      label,
      MenuItemType.normal,
    );
    if (item == null) {
      throw StateError('The desktop could not create a tray menu item.');
    }
    item.addListener((event) {
      if (event is MenuItemClickedEvent) unawaited(_runAction(action));
    });
    _menuItems.add(item);
    menu.addItem(item);
  }

  Future<void> _showWindow() async {
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _controlPlayback(String action) async {
    final video = VideoAndControlController.to;
    if (video.currentVideo.value == null) return;
    switch (action) {
      case 'play_pause':
        final shouldPlay = !video.isVideoPlaying.value;
        if (SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.mpv) {
          if (shouldPlay) {
            await video.videoPlayerController.player.play();
          } else {
            await video.videoPlayerController.player.pause();
          }
        } else if (shouldPlay) {
          await NativePlaybackBackendController.to.play();
        } else {
          await NativePlaybackBackendController.to.pause();
        }
      case 'next_track':
        ControlsController.to.goNextItemInPlaylist();
      case 'previous_track':
        ControlsController.to.goPreviousItemInPlaylist();
    }
  }

  Future<void> _quit() async {
    await windowManager.setPreventClose(false);
    await setEnabled(false);
    await windowManager.close();
  }

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
    } on Exception catch (error) {
      DeveloperLogController.to.log('System tray action failed: $error');
    }
  }

  Future<void> _enableWithLog() async {
    try {
      await setEnabled(true);
    } on Exception catch (error) {
      DeveloperLogController.to.log('Could not enable the system tray: $error');
      await SettingsController.to.updateWindowPlaybackPreferences(
        trayIconEnabled: false,
      );
      RpSnackbar.error(
        message: LocaleKeys.preferencesTrayFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<bool> _hasCompatibleTrayHost() async {
    final client = DBusClient.session();
    try {
      for (final service in const [
        'org.kde.StatusNotifierWatcher',
        'org.freedesktop.StatusNotifierWatcher',
      ]) {
        final result = await client.callMethod(
          destination: 'org.freedesktop.DBus',
          path: DBusObjectPath('/org/freedesktop/DBus'),
          interface: 'org.freedesktop.DBus',
          name: 'NameHasOwner',
          values: [DBusString(service)],
        );
        if (result.returnValues.single.asBoolean()) return true;
      }
      return false;
    } finally {
      await client.close();
    }
  }

  void _destroyTray() {
    _trayIcon
      ?..setVisible(false)
      ..setContextMenu(null)
      ..dispose();
    _menu?.dispose();
    _trayImage?.dispose();
    _trayIcon = null;
    _menu = null;
    _trayImage = null;
    _disposeMenuItems();
  }

  void _disposeMenuItems() {
    for (final item in _menuItems) {
      item.dispose();
    }
    _menuItems.clear();
  }

  @override
  void onClose() {
    unawaited(_disableWithLog());
    super.onClose();
  }

  Future<void> _disableWithLog() async {
    try {
      await windowManager.setPreventClose(false);
      _destroyTray();
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not clean up the system tray: $error',
      );
    }
  }
}
