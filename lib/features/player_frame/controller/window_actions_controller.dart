import 'dart:async';
import 'dart:io';

import 'package:bitsdojo_window/bitsdojo_window.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/device/rp_device_utils.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:window_manager/window_manager.dart';

enum FullscreenPresentation { windowed, keepAspectRatio, stretch }

FullscreenPresentation nextFullscreenPresentation(
  FullscreenPresentation current,
  FullscreenPresentation requested,
) {
  if (requested == FullscreenPresentation.windowed) {
    return FullscreenPresentation.windowed;
  }
  return current == requested ? FullscreenPresentation.windowed : requested;
}

bool shouldStayOnTop({
  required bool manuallyPinned,
  required bool fullscreen,
  required StayOnTopMode mode,
  required bool hasMedia,
  required bool isPlaying,
}) {
  if (manuallyPinned || fullscreen) return true;
  return switch (mode) {
    StayOnTopMode.never => false,
    StayOnTopMode.whenMediaOpen => hasMedia,
    StayOnTopMode.always => true,
    StayOnTopMode.whilePlaying => isPlaying,
  };
}

class WindowActionsController extends GetxController {
  static WindowActionsController get to => Get.find();

  final Rx<bool> isPinned = false.obs;
  final Rx<bool> isFullScreenMode = false.obs;
  final Rx<bool> isFullscreenStretch = false.obs;
  StayOnTopMode _stayOnTopMode = StayOnTopMode.never;
  bool _hasMediaOpen = false;
  bool _isMediaPlaying = false;

  bool isMaximize = false;

  @override
  void onInit() {
    super.onInit();
    if (Platform.isLinux) {
      _stayOnTopMode = SettingsController.to.settings.stayOnTopMode;
    }
  }

  @override
  void onReady() {
    super.onReady();
    if (Platform.isLinux && _stayOnTopMode != StayOnTopMode.never) {
      unawaited(_syncAlwaysOnTop());
    }
  }

  FullscreenPresentation get fullscreenPresentation {
    if (!isFullScreenMode.value) return FullscreenPresentation.windowed;
    return isFullscreenStretch.value
        ? FullscreenPresentation.stretch
        : FullscreenPresentation.keepAspectRatio;
  }

  Future<void> togglePin() async {
    isPinned.value = !isPinned.value;
    await _syncAlwaysOnTop();
  }

  Future<void> setStayOnTopMode(StayOnTopMode mode) async {
    if (!Platform.isLinux) return;
    await SettingsController.to.updateStayOnTopMode(mode);
    _stayOnTopMode = mode;
    await _syncAlwaysOnTop();
  }

  void updatePlaybackState({
    required bool hasMedia,
    required bool isPlaying,
  }) {
    _hasMediaOpen = hasMedia;
    _isMediaPlaying = isPlaying;
    if (Platform.isLinux && _stayOnTopMode != StayOnTopMode.never) {
      unawaited(_syncAlwaysOnTop());
    }
  }

  Future<void> _syncAlwaysOnTop() async {
    await windowManager.setAlwaysOnTop(
      shouldStayOnTop(
        manuallyPinned: isPinned.value,
        fullscreen: isFullScreenMode.value,
        mode: Platform.isLinux ? _stayOnTopMode : StayOnTopMode.never,
        hasMedia: _hasMediaOpen,
        isPlaying: _isMediaPlaying,
      ),
    );
  }

  void minimizeWindow() {
    windowManager.minimize();
  }

  void maximizeWindow() {
    windowManager.maximize();
  }

  void maximizeOrRestoreWindow() {
    isMaximize = !isMaximize;
    appWindow.maximizeOrRestore();
  }

  Future<void> toggleFullScreenWindow() async {
    if (isFullScreenMode.value) {
      await exitFullscreen();
      return;
    }
    isFullscreenStretch.value = false;
    await _enterFullscreen();
  }

  Future<void> toggleFullscreenKeepAspectRatio() =>
      _toggleFullscreenPresentation(FullscreenPresentation.keepAspectRatio);

  Future<void> toggleFullscreenStretch() async {
    if (Get.isRegistered<NativePlaybackBackendController>() &&
        NativePlaybackBackendController.to.externalVideoSinkActive.value) {
      RpSnackbar.error(
        message: LocaleKeys.fullscreenStretchUnavailableWithExternalSink.tr,
      );
      return;
    }
    await _toggleFullscreenPresentation(FullscreenPresentation.stretch);
  }

  Future<void> _toggleFullscreenPresentation(
    FullscreenPresentation requested,
  ) async {
    final next = nextFullscreenPresentation(fullscreenPresentation, requested);
    if (next == FullscreenPresentation.windowed) {
      await exitFullscreen();
      return;
    }
    isFullscreenStretch.value = next == FullscreenPresentation.stretch;
    if (!isFullScreenMode.value) await _enterFullscreen();
  }

  Future<void> _enterFullscreen() async {
    isFullScreenMode.value = true;
    isPinned.value = true;

    if (RpDeviceUtils.isMacOS()) {
      await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    }

    await windowManager.setFullScreen(true);
    await _syncAlwaysOnTop();
  }

  Future<void> exitFullscreen() async {
    isFullscreenStretch.value = false;
    if (isFullScreenMode.value) {
      isFullScreenMode.value = false;

      if (RpDeviceUtils.isMacOS()) {
        await windowManager.setTitleBarStyle(TitleBarStyle.normal);
      }

      await windowManager.setFullScreen(false);
      // Reset always on top to match pinned state
      await _syncAlwaysOnTop();
    }
  }

  void closeWindow() async {
    await VolumeController.to.dumpVolumeToStorage();
    windowManager.close();
  }

  void toggleWindowSize() async {
    if (isFullScreenMode.value) {
      exitFullscreen();
    } else {
      appWindow.maximizeOrRestore();
    }
  }
}
