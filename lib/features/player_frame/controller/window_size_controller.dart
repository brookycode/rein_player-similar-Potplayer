import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/window_size_configuration.dart';
import 'package:rein_player/utils/constants/rp_sizes.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:window_manager/window_manager.dart';

enum WindowPlacement {
  center,
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
}

class WindowSizeController extends GetxController {
  static WindowSizeController get to => Get.find();

  static const minCustomDimension = 420;
  static const maxCustomDimension = 8192;
  static const _windowChromeEstimate = 150.0;
  static const _minimumWindowSize = RpSizes.initialAppWindowSize;

  final configuration = WindowSizeConfiguration.defaultValue.obs;

  List<int> get desktopSizePercentages =>
      configuration.value.desktopSizePercentages;

  @override
  void onInit() {
    super.onInit();
    configuration.value =
        SettingsController.to.settings.windowSizeConfiguration;
  }

  Future<void> resizeToDesktopPercent(int percent) async {
    if (percent < WindowSizeConfiguration.minDesktopSizePercent ||
        percent > WindowSizeConfiguration.maxDesktopSizePercent) {
      RpSnackbar.error(message: LocaleKeys.windowSizeInvalid.tr);
      return;
    }
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      final bounds = await windowManager.getBounds();
      final aspect = bounds.width / bounds.height;
      final width = area.width * percent / 100;
      final height = width / aspect;
      await _resizeAndCenter(
        Size(width, height),
        area,
      );
    });
  }

  Future<bool> resizeToCustomSize(Size size) async {
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        size.width < minCustomDimension ||
        size.height < minCustomDimension ||
        size.width > maxCustomDimension ||
        size.height > maxCustomDimension) {
      RpSnackbar.error(message: LocaleKeys.windowSizeInvalid.tr);
      return false;
    }
    var resized = false;
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      await _resizeAndCenter(size, area);
      resized = true;
    });
    return resized;
  }

  Future<void> resizeByScale(double scale) async {
    if (!scale.isFinite || scale <= 0) {
      RpSnackbar.error(message: LocaleKeys.windowSizeInvalid.tr);
      return;
    }
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      final bounds = await windowManager.getBounds();
      await _resizeAndCenter(
        Size(bounds.width * scale, bounds.height * scale),
        area,
      );
    });
  }

  Future<void> resizeByStep({required bool increase}) =>
      resizeByScale(increase ? 1.1 : 1 / 1.1);

  Future<void> resizeToVideoOutputScale(double scale) async {
    if (!scale.isFinite || scale <= 0) {
      RpSnackbar.error(message: LocaleKeys.windowSizeInvalid.tr);
      return;
    }
    final state =
        VideoAndControlController.to.videoPlayerController.player.state;
    final width = state.width;
    final height = state.height;
    if (width == null || height == null || width <= 0 || height <= 0) {
      RpSnackbar.warning(message: LocaleKeys.windowSizeVideoRequired.tr);
      return;
    }
    await _runWindowAction(() async {
      final area = await _currentWorkArea();
      await _resizeAndCenter(
        Size(width * scale, height * scale + _windowChromeEstimate),
        area,
      );
    });
  }

  Future<void> resizeToMinimum() async {
    await _runWindowAction(() async {
      final area = await _currentWorkArea();
      await _resizeAndCenter(_minimumWindowSize, area);
    });
  }

  Future<void> maximizeToWorkArea() => _runWindowAction(() async {
        await _restoreWindowedState();
        await windowManager.maximize();
      });

  Future<void> fitToVideoAspectRatio() async {
    final state =
        VideoAndControlController.to.videoPlayerController.player.state;
    final width = state.width;
    final height = state.height;
    if (width == null || height == null || width <= 0 || height <= 0) {
      RpSnackbar.warning(message: LocaleKeys.windowSizeVideoRequired.tr);
      return;
    }
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      final bounds = await windowManager.getBounds();
      final targetHeight = windowHeightForVideoAspectRatio(
        videoAspectRatio: width / height,
        windowWidth: bounds.width,
        nonVideoHeight: math.max(
          80,
          bounds.height - bounds.width * 9 / 16,
        ),
      );
      await _resizeAndCenter(Size(bounds.width, targetHeight), area);
    });
  }

  Future<void> moveBy({required double dx, required double dy}) async {
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      await _moveWithinArea(area, dx, dy);
    });
  }

  Future<void> moveByDesktopFraction({
    required double dx,
    required double dy,
  }) async {
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      await _moveWithinArea(area, area.width * dx, area.height * dy);
    });
  }

  Future<void> placeWindow(WindowPlacement placement) async {
    await _runWindowAction(() async {
      await _restoreWindowedState();
      final area = await _currentWorkArea();
      final bounds = await windowManager.getBounds();
      final maxX = math.max(area.left, area.right - bounds.width);
      final maxY = math.max(area.top, area.bottom - bounds.height);
      final position = switch (placement) {
        WindowPlacement.center => Offset(
            area.center.dx - bounds.width / 2,
            area.center.dy - bounds.height / 2,
          ),
        WindowPlacement.topLeft => Offset(area.left, area.top),
        WindowPlacement.topRight => Offset(maxX, area.top),
        WindowPlacement.bottomLeft => Offset(area.left, maxY),
        WindowPlacement.bottomRight => Offset(maxX, maxY),
      };
      await windowManager.setPosition(position);
    });
  }

  Future<bool> updateConfiguration(
    WindowSizeConfiguration nextConfiguration,
  ) async {
    final validated =
        WindowSizeConfiguration.fromJson(nextConfiguration.toJson());
    if (validated != nextConfiguration) {
      RpSnackbar.error(message: LocaleKeys.windowSizeInvalid.tr);
      return false;
    }
    try {
      await SettingsController.to.updateWindowSizeConfiguration(validated);
      configuration.value = validated;
      return true;
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.windowSizeSaveFailed.trParams({
          'error': error.toString(),
        }),
      );
      return false;
    }
  }

  Future<void> _resizeAndCenter(Size requested, Rect area) async {
    await _restoreWindowedState();
    final target = constrainWindowSize(
      requested: requested,
      available: area.size,
      minimum: _minimumWindowSize,
    );
    await windowManager.setBounds(
      Rect.fromLTWH(
        area.left + (area.width - target.width) / 2,
        area.top + (area.height - target.height) / 2,
        target.width,
        target.height,
      ),
    );
  }

  Future<void> _restoreWindowedState() async {
    if (Get.isRegistered<WindowActionsController>() &&
        WindowActionsController.to.isFullScreenMode.value) {
      await WindowActionsController.to.exitFullscreen();
    }
    if (await windowManager.isMinimized()) {
      await windowManager.restore();
    }
    if (await windowManager.isFullScreen()) {
      await windowManager.setFullScreen(false);
    }
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    }
  }

  Future<Rect> _currentWorkArea() async {
    final displays = await screenRetriever.getAllDisplays();
    if (displays.isEmpty) {
      throw StateError('No display was reported by the desktop.');
    }
    final bounds = await windowManager.getBounds();
    final center = bounds.center;
    final display = displays.where((item) {
          final position = item.visiblePosition ?? Offset.zero;
          final size = item.visibleSize ?? item.size;
          return Rect.fromLTWH(
            position.dx,
            position.dy,
            size.width,
            size.height,
          ).contains(center);
        }).firstOrNull ??
        await screenRetriever.getPrimaryDisplay();
    final position = display.visiblePosition ?? Offset.zero;
    final size = display.visibleSize ?? display.size;
    if (size.width <= 0 || size.height <= 0) {
      throw StateError('The desktop reported an invalid work area.');
    }
    return Rect.fromLTWH(position.dx, position.dy, size.width, size.height);
  }

  Future<void> _moveWithinArea(Rect area, double dx, double dy) async {
    final bounds = await windowManager.getBounds();
    final maxX = math.max(area.left, area.right - bounds.width);
    final maxY = math.max(area.top, area.bottom - bounds.height);
    final x = (bounds.left + dx).clamp(area.left, maxX).toDouble();
    final y = (bounds.top + dy).clamp(area.top, maxY).toDouble();
    await windowManager.setPosition(Offset(x, y));
  }

  Future<void> _runWindowAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.windowSizeOperationFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }
}

Size constrainWindowSize({
  required Size requested,
  required Size available,
  required Size minimum,
}) {
  if (!requested.width.isFinite ||
      !requested.height.isFinite ||
      requested.width <= 0 ||
      requested.height <= 0 ||
      !available.width.isFinite ||
      !available.height.isFinite ||
      available.width <= 0 ||
      available.height <= 0) {
    throw ArgumentError('Window dimensions must be finite and positive.');
  }
  final scale = math.min(
    1.0,
    math.min(
      available.width / requested.width,
      available.height / requested.height,
    ),
  );
  return Size(
    math.max(minimum.width, requested.width * scale),
    math.max(minimum.height, requested.height * scale),
  );
}

double windowHeightForVideoAspectRatio({
  required double videoAspectRatio,
  required double windowWidth,
  required double nonVideoHeight,
}) {
  if (!videoAspectRatio.isFinite ||
      videoAspectRatio <= 0 ||
      !windowWidth.isFinite ||
      windowWidth <= 0 ||
      !nonVideoHeight.isFinite ||
      nonVideoHeight < 0) {
    throw ArgumentError('Window and video dimensions must be positive.');
  }
  return windowWidth / videoAspectRatio + nonVideoHeight;
}
