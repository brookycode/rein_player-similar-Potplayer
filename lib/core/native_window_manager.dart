import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class NativeWindowManager {
  const NativeWindowManager();

  static const MethodChannel _channel =
      MethodChannel('rein_player/native_playback');

  Future<void> ensureInitialized() async {}
  Future<void> waitUntilReadyToShow() async {}

  Future<void> setSize(Size size) =>
      _channel.invokeMethod('setWindowSize', {
        'width': size.width,
        'height': size.height,
      });

  Future<void> setMinimumSize(Size size) =>
      _channel.invokeMethod('setWindowMinimumSize', {
        'width': size.width,
        'height': size.height,
      });

  Future<void> setAlignment(Alignment alignment) async {
    await setPosition(await calcAlignmentPosition(alignment));
  }

  Future<void> show() => _channel.invokeMethod('showWindow');
  Future<void> hide() => _channel.invokeMethod('hideWindow');
  Future<void> close() => _channel.invokeMethod('closeWindow');
  Future<void> focus() => _channel.invokeMethod('focusWindow');

  Future<void> maximize() => _channel.invokeMethod('maximizeWindow');
  Future<void> unmaximize() => _channel.invokeMethod('unmaximizeWindow');
  Future<void> minimize() => _channel.invokeMethod('minimizeWindow');
  Future<void> restore() => _channel.invokeMethod('restoreWindow');

  Future<bool> isMaximized() async =>
      await _channel.invokeMethod<bool>('isWindowMaximized') ?? false;
  Future<bool> isMinimized() async =>
      await _channel.invokeMethod<bool>('isWindowMinimized') ?? false;
  Future<bool> isFullScreen() async =>
      await _channel.invokeMethod<bool>('isWindowFullScreen') ?? false;

  Future<void> setFullScreen(bool fullScreen) =>
      _channel.invokeMethod('setWindowFullScreen', {'fullScreen': fullScreen});

  Future<void> setPreventClose(bool prevent) =>
      _channel.invokeMethod('setWindowPreventClose', {'prevent': prevent});

  Future<void> setAlwaysOnTop(bool alwaysOnTop) =>
      _channel.invokeMethod('setWindowAlwaysOnTop',
          {'alwaysOnTop': alwaysOnTop});

  Future<Size> getSize() async {
    final result =
        await _channel.invokeMapMethod<String, num>('getWindowSize');
    if (result == null) return Size.zero;
    return Size(result['width']!.toDouble(), result['height']!.toDouble());
  }

  Future<Rect> getBounds() async {
    final result =
        await _channel.invokeMapMethod<String, num>('getWindowBounds');
    if (result == null) return Rect.zero;
    return Rect.fromLTWH(
      result['x']!.toDouble(),
      result['y']!.toDouble(),
      result['width']!.toDouble(),
      result['height']!.toDouble(),
    );
  }

  Future<void> setPosition(Offset position) =>
      _channel.invokeMethod('setWindowPosition', {
        'x': position.dx,
        'y': position.dy,
      });

  Future<void> setBounds(Rect bounds) =>
      _channel.invokeMethod('setWindowBounds', {
        'x': bounds.left,
        'y': bounds.top,
        'width': bounds.width,
        'height': bounds.height,
      });

  Future<Offset> calcAlignmentPosition(Alignment alignment) async {
    final bounds =
        await _channel.invokeMapMethod<String, num>('getWorkArea');
    if (bounds == null) return Offset.zero;
    final size = await getSize();
    final left = bounds['x']!.toDouble();
    final top = bounds['y']!.toDouble();
    final width = bounds['width']!.toDouble();
    final height = bounds['height']!.toDouble();
    return Offset(
      left + (width - size.width) * (alignment.x + 1) / 2,
      top + (height - size.height) * (alignment.y + 1) / 2,
    );
  }

  Future<void> startWindowMove() =>
      _channel.invokeMethod('startWindowMove');

  Future<void> removeListener(Object listener) async {}
  Future<void> addListener(Object listener) async {}
}

const windowManager = NativeWindowManager();

class NativeDisplay {
  const NativeDisplay({
    required this.size,
    required this.visibleSize,
    required this.visiblePosition,
  });

  final Size size;
  final Size? visibleSize;
  final Offset? visiblePosition;
}

class NativeScreenRetriever {
  const NativeScreenRetriever();

  static const MethodChannel _channel =
      MethodChannel('rein_player/native_playback');

  Future<List<NativeDisplay>> getAllDisplays() async {
    final result =
        await _channel.invokeListMethod<Map<Object?, Object?>>('getDisplays');
    if (result == null) return const [];
    return result.map((item) {
      final x = (item['x'] as num? ?? 0).toDouble();
      final y = (item['y'] as num? ?? 0).toDouble();
      final width = (item['width'] as num? ?? 0).toDouble();
      final height = (item['height'] as num? ?? 0).toDouble();
      final workWidth =
          (item['workWidth'] as num? ?? width).toDouble();
      final workHeight =
          (item['workHeight'] as num? ?? height).toDouble();
      return NativeDisplay(
        size: Size(width, height),
        visibleSize: Size(workWidth, workHeight),
        visiblePosition: Offset(x, y),
      );
    }).toList();
  }

  Future<NativeDisplay> getPrimaryDisplay() async {
    final displays = await getAllDisplays();
    if (displays.isNotEmpty) return displays.first;
    throw StateError('No display was reported by the desktop.');
  }
}

const screenRetriever = NativeScreenRetriever();
