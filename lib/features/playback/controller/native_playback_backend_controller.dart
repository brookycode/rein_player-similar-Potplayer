import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/models/blu_ray_playlist_info.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';

class LinuxAudioCaptureDevice {
  const LinuxAudioCaptureDevice({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  static LinuxAudioCaptureDevice fromPlatformValue(Object? value) {
    if (value is! Map) {
      throw const FormatException('Invalid native audio capture device.');
    }
    final id = value['id'];
    final name = value['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      throw const FormatException('Invalid native audio capture device.');
    }
    return LinuxAudioCaptureDevice(id: id, name: name);
  }
}

class LinuxAudioOutputDevice {
  const LinuxAudioOutputDevice({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  static LinuxAudioOutputDevice fromPlatformValue(Object? value) {
    if (value is! Map) {
      throw const FormatException('Invalid native audio output device.');
    }
    final id = value['id'];
    final name = value['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      throw const FormatException('Invalid native audio output device.');
    }
    return LinuxAudioOutputDevice(id: id, name: name);
  }
}

class NativePlaybackBackendController extends GetxController {
  static NativePlaybackBackendController get to => Get.find();

  static const MethodChannel _channel =
      MethodChannel('rein_player/native_playback');
  static const Duration _statePollInterval = Duration(milliseconds: 200);

  final isPlaying = false.obs;
  final completed = false.obs;
  final position = Rx<Duration?>(null);
  final duration = Rx<Duration?>(null);
  final textureId = RxnInt();
  final lastError = ''.obs;
  final transitionCount = 0.obs;
  final RxList<SubtitleTrack> availableSubtitleTracks = <SubtitleTrack>[].obs;
  final Rxn<SubtitleTrack> currentSubtitleTrack = Rxn<SubtitleTrack>();
  final subtitleDelaySeconds = 0.0.obs;
  final gstreamerVideoSink = GStreamerVideoSink.flutterTexture.obs;
  final externalVideoSinkActive = false.obs;

  PlaybackBackendKind? _backend;
  Map<String, int>? _videoOutputRect;
  bool hasOpenedMedia = false;
  bool hasLiveAudioCapture = false;
  Future<int>? _initialization;
  Timer? _stateTimer;

  Future<int> _ensureInitialized() {
    if (!Platform.isLinux) {
      throw UnsupportedError(
        'The GStreamer and VLC playback backends are available on Linux only.',
      );
    }
    return _initialization ??= _initialize();
  }

  Future<int> _initialize() async {
    try {
      final id = await _channel.invokeMethod<int>('initialize');
      if (id == null || id < 0) {
        throw StateError('The native playback texture was not registered.');
      }
      textureId.value = id;
      _stateTimer ??= Timer.periodic(
        _statePollInterval,
        (_) => unawaited(_refreshState()),
      );
      return id;
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> setBackend(
    PlaybackBackendKind backend, {
    GStreamerVideoSink videoSink = GStreamerVideoSink.flutterTexture,
  }) async {
    try {
      final settings = Get.isRegistered<SettingsController>()
          ? SettingsController.to.settings
          : null;
      final audioOutputDevice = switch (backend) {
        PlaybackBackendKind.mpv => settings?.mpvAudioOutputDevice ?? 'auto',
        PlaybackBackendKind.gstreamer =>
          settings?.gstreamerAudioOutputDevice ?? '',
        PlaybackBackendKind.vlc => settings?.vlcAudioOutputDevice ?? '',
      };
      if (backend == PlaybackBackendKind.mpv) {
        if (Platform.isLinux && _initialization != null) {
          await _channel.invokeMethod<void>(
            'setBackend',
            {
              'backend': backend.name,
              'audioOutputDevice': audioOutputDevice,
            },
          );
        }
        _backend = backend;
        gstreamerVideoSink.value = GStreamerVideoSink.flutterTexture;
        externalVideoSinkActive.value = false;
        hasOpenedMedia = false;
        hasLiveAudioCapture = false;
        return;
      }
      await _ensureInitialized();
      final selectedSink = backend == PlaybackBackendKind.gstreamer
          ? videoSink
          : GStreamerVideoSink.flutterTexture;
      if (backend == PlaybackBackendKind.gstreamer) {
        await _channel.invokeMethod<void>(
          'setVideoOutputSink',
          {'sink': selectedSink.name},
        );
        if (Get.isRegistered<SettingsController>()) {
          await _applyConfiguredGStreamerShader();
          await _applyConfiguredGStreamerPostResizeShaderStack();
        }
      }
      await _channel.invokeMethod<void>(
        'setBackend',
        {
          'backend': backend.name,
          'audioOutputDevice': audioOutputDevice,
        },
      );
      _backend = backend;
      gstreamerVideoSink.value = selectedSink;
      externalVideoSinkActive.value = false;
      hasOpenedMedia = false;
      hasLiveAudioCapture = false;
      lastError.value = '';
      if (backend == PlaybackBackendKind.gstreamer &&
          Get.isRegistered<SettingsController>()) {
        final settings = SettingsController.to.settings;
        await _channel.invokeMethod<void>('setVideoTransform', {
          'transform': settings.videoTransform.name,
          'cropAspect': settings.videoCropAspect.name,
          'cropLeft': settings.videoCropLeft,
          'cropRight': settings.videoCropRight,
          'cropTop': settings.videoCropTop,
          'cropBottom': settings.videoCropBottom,
          'bottomMarginPercent': settings.videoBottomMarginPercent,
          'deinterlace': settings.videoDeinterlaceEnabled,
        });
        await _channel.invokeMethod<void>('setVideoEffects', {
          'gamma': settings.videoGamma,
          'sigma': settings.videoEffectSigma,
        });
        await _channel.invokeMethod<void>('setVideoStereoMode', {
          'layout': settings.videoStereoLayout.name,
          'eye': settings.videoStereoEye.name,
        });
      }
      if (Get.isRegistered<SettingsController>()) {
        final settings = SettingsController.to.settings;
        await setVideoResize(
          condition: settings.videoResizeCondition,
          width: settings.videoResizeWidth,
          height: settings.videoResizeHeight,
        );
      }
      await _applyVideoOutputRect();
    } catch (error) {
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<List<LinuxAudioCaptureDevice>> listAudioCaptureDevices() async {
    await _ensureInitialized();
    final devices =
        await _channel.invokeMethod<List<Object?>>('listAudioCaptureDevices');
    if (devices == null) {
      throw StateError(
          'The native audio capture device list was not returned.');
    }
    return devices
        .map(LinuxAudioCaptureDevice.fromPlatformValue)
        .toList(growable: false);
  }

  Future<List<LinuxAudioOutputDevice>> listAudioOutputDevices(
    PlaybackBackendKind backend,
  ) async {
    if (!Platform.isLinux || backend == PlaybackBackendKind.mpv) {
      throw UnsupportedError(
        'Native audio output enumeration requires GStreamer or VLC on Linux.',
      );
    }
    await _ensureInitialized();
    final devices = await _channel.invokeMethod<List<Object?>>(
      'listAudioOutputDevices',
      {'backend': backend.name},
    );
    if (devices == null) {
      throw StateError('The native audio output device list was not returned.');
    }
    return devices
        .map(LinuxAudioOutputDevice.fromPlatformValue)
        .toList(growable: false);
  }

  Future<void> setAudioOutputDevice({
    required PlaybackBackendKind backend,
    required String deviceId,
  }) async {
    if (!Platform.isLinux || backend == PlaybackBackendKind.mpv) {
      throw UnsupportedError(
        'Native audio output selection requires GStreamer or VLC on Linux.',
      );
    }
    if (deviceId.length > 4096) {
      throw ArgumentError.value(deviceId, 'deviceId', 'Device ID is too long.');
    }
    await _ensureInitialized();
    await _channel.invokeMethod<void>(
      'setAudioOutputDevice',
      {'backend': backend.name, 'deviceId': deviceId},
    );
  }

  Future<void> setAudioEqualizer({
    required bool enabled,
    required List<double> gains,
  }) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
          'Native audio equalizers are available on Linux only.');
    }
    if (gains.length != 10 ||
        gains.any((gain) => !gain.isFinite || gain < -20 || gain > 20)) {
      throw ArgumentError.value(
          gains, 'gains', 'Expected 10 gains from -20 to 20 dB.');
    }
    await _ensureInitialized();
    await _channel.invokeMethod<void>(
      'setAudioEqualizer',
      {'enabled': enabled, 'gains': gains},
    );
  }

  Future<int> findBluRayMainPlaylist({
    required String devicePath,
    required int minimumTitleLengthSeconds,
  }) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
          'Blu-ray playlist selection is supported on Linux only.');
    }
    if (!devicePath.startsWith('/') ||
        minimumTitleLengthSeconds < 0 ||
        minimumTitleLengthSeconds > 3600) {
      throw ArgumentError('Invalid Blu-ray playlist selection parameters.');
    }
    await _ensureInitialized();
    final playlistId = await _channel.invokeMethod<int>(
      'findBluRayMainPlaylist',
      {
        'devicePath': devicePath,
        'minimumTitleLengthSeconds': minimumTitleLengthSeconds,
      },
    );
    if (playlistId == null || playlistId < 0 || playlistId > 99999) {
      throw StateError('The native Blu-ray playlist ID was invalid.');
    }
    return playlistId;
  }

  Future<List<BluRayPlaylistInfo>> listBluRayPlaylists({
    required String devicePath,
    required int minimumTitleLengthSeconds,
  }) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('Blu-ray playlist listing is supported on Linux.');
    }
    if (!devicePath.startsWith('/') ||
        minimumTitleLengthSeconds < 0 ||
        minimumTitleLengthSeconds > 3600) {
      throw ArgumentError('Invalid Blu-ray playlist listing parameters.');
    }
    await _ensureInitialized();
    final values = await _channel.invokeMethod<List<Object?>>(
      'listBluRayPlaylists',
      {
        'devicePath': devicePath,
        'minimumTitleLengthSeconds': minimumTitleLengthSeconds,
      },
    );
    if (values == null) {
      throw StateError('The native Blu-ray playlist list was not returned.');
    }
    return values
        .map(BluRayPlaylistInfo.fromPlatformValue)
        .toList(growable: false);
  }

  Future<String> startV4l2Timeshift({
    required String devicePath,
    String? audioCaptureDevice,
  }) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('V4L2 timeshift is supported on Linux only.');
    }
    await _ensureInitialized();
    final playlist = await _channel.invokeMethod<String>(
      'startV4l2Timeshift',
      {
        'devicePath': devicePath,
        if (audioCaptureDevice != null)
          'audioCaptureDevice': audioCaptureDevice,
      },
    );
    if (playlist == null || Uri.tryParse(playlist)?.scheme != 'file') {
      throw StateError('The V4L2 timeshift playlist was not returned.');
    }
    return playlist;
  }

  Future<String> getV4l2TimeshiftError() async {
    await _ensureInitialized();
    return await _channel.invokeMethod<String>('getV4l2TimeshiftError') ?? '';
  }

  Future<void> stopV4l2Timeshift() async {
    if (!Platform.isLinux || _initialization == null) return;
    await _channel.invokeMethod<void>('stopV4l2Timeshift');
  }

  Future<void> open(
    String location, {
    String? sourceDevice,
    String? audioCaptureDevice,
  }) async {
    try {
      await _ensureInitialized();
      final isLiveScreenCapture = sourceDevice ==
          LinuxMediaInputLocations.liveScreenCaptureSourceDevice;
      final isLivePipCapture =
          isLiveScreenCapture && location == 'screen-capture://desktop-pip';
      final captureSettings =
          isLiveScreenCapture && Get.isRegistered<SettingsController>()
              ? SettingsController.to.settings
              : null;
      await _channel.invokeMethod<void>('open', {
        'location': location,
        if (sourceDevice != null) 'sourceDevice': sourceDevice,
        if (audioCaptureDevice != null)
          'audioCaptureDevice': audioCaptureDevice,
        if (isLiveScreenCapture)
          'captureFrameRate': captureSettings?.liveScreenCaptureFrameRate ??
              Settings.defaultLiveScreenCaptureFrameRate,
        if (isLiveScreenCapture)
          'captureSmoothingSigma':
              captureSettings?.liveScreenCaptureSmoothingEnabled == true
                  ? 1.5
                  : 0.0,
        if (isLiveScreenCapture)
          'captureIncludeCursor':
              captureSettings?.liveScreenCaptureIncludeCursor ?? true,
        if (isLiveScreenCapture)
          'captureSplit':
              captureSettings?.liveScreenCaptureSplitEnabled ?? false,
        if (isLivePipCapture) 'capturePip': true,
        if (isLivePipCapture)
          'captureArea1X': captureSettings?.captureArea1X ?? 0,
        if (isLivePipCapture)
          'captureArea1Y': captureSettings?.captureArea1Y ?? 0,
        if (isLivePipCapture)
          'captureArea1Width': captureSettings?.captureArea1Width ?? 0,
        if (isLivePipCapture)
          'captureArea1Height': captureSettings?.captureArea1Height ?? 0,
        if (isLivePipCapture)
          'captureArea2X': captureSettings?.captureArea2X ?? 0,
        if (isLivePipCapture)
          'captureArea2Y': captureSettings?.captureArea2Y ?? 0,
        if (isLivePipCapture)
          'captureArea2Width': captureSettings?.captureArea2Width ?? 0,
        if (isLivePipCapture)
          'captureArea2Height': captureSettings?.captureArea2Height ?? 0,
        if (isLivePipCapture)
          'capturePipPrimaryArea': captureSettings?.capturePipPrimaryArea ?? 1,
        if (isLivePipCapture)
          'capturePipSizePercent': captureSettings?.capturePipSizePercent ?? 50,
        if (isLivePipCapture)
          'capturePipHorizontalPosition':
              captureSettings?.capturePipHorizontalPosition ?? 50,
        if (isLivePipCapture)
          'capturePipVerticalPosition':
              captureSettings?.capturePipVerticalPosition ?? 50,
      });
      hasOpenedMedia = true;
      hasLiveAudioCapture = audioCaptureDevice != null;
      externalVideoSinkActive.value =
          _backend == PlaybackBackendKind.gstreamer &&
              gstreamerVideoSink.value != GStreamerVideoSink.flutterTexture &&
              sourceDevice !=
                  LinuxMediaInputLocations.liveScreenCaptureSourceDevice &&
              audioCaptureDevice == null;
      await _applyVideoOutputRect();
      completed.value = false;
      lastError.value = '';
      await _refreshState();
    } catch (error) {
      hasOpenedMedia = false;
      hasLiveAudioCapture = false;
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<bool> setNextMedia(String? location) async {
    if ((_backend != PlaybackBackendKind.gstreamer &&
            _backend != PlaybackBackendKind.vlc) ||
        !hasOpenedMedia) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('setNextMedia', {
      'location': location ?? '',
    });
    return result ?? false;
  }

  Future<bool> skipChapter({required bool forward}) async {
    if (_backend == null || _backend == PlaybackBackendKind.mpv) {
      return false;
    }
    final result = await _channel.invokeMethod<bool>('skipChapter', {
      'direction': forward ? 'next' : 'previous',
    });
    return result ?? false;
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    final trackId =
        track.id == SubtitleTrack.no().id ? -1 : int.tryParse(track.id);
    if (trackId == null) {
      throw ArgumentError.value(track.id, 'track.id', 'Invalid subtitle ID.');
    }
    await _invokePlayerCommand(
      'setSubtitleTrack',
      {'trackId': trackId},
    );
  }

  Future<void> loadExternalSubtitle(String filePath) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
          'External native subtitles are supported on Linux.');
    }
    if (_backend == null || _backend == PlaybackBackendKind.mpv) {
      throw StateError('Select the GStreamer or VLC backend first.');
    }
    if (!hasOpenedMedia) {
      throw StateError('Open media before loading an external subtitle.');
    }
    if (filePath.trim().isEmpty || !await File(filePath).exists()) {
      throw ArgumentError.value(
          filePath, 'filePath', 'Subtitle file not found.');
    }
    final loaded = await _channel.invokeMethod<bool>(
      'loadExternalSubtitle',
      {'path': File(filePath).absolute.path},
    );
    if (loaded != true) {
      throw StateError('The native backend could not load the subtitle.');
    }
  }

  Future<void> setSubtitleDelay(double seconds) async {
    if (!seconds.isFinite || seconds.abs() > 3600) {
      throw RangeError.range(seconds, -3600, 3600, 'seconds');
    }
    await _invokePlayerCommand(
      'setSubtitleDelay',
      {'delaySeconds': seconds},
    );
    subtitleDelaySeconds.value = seconds;
  }

  Future<void> setDvbChannelsFile(String filePath) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('DVB playback is supported on Linux only.');
    }
    await _channel.invokeMethod<void>(
      'setDvbChannelsFile',
      {'path': filePath},
    );
  }

  Future<void> selectGStreamerVideoSink(GStreamerVideoSink sink) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('GStreamer video sinks are available on Linux.');
    }
    if (_backend == PlaybackBackendKind.gstreamer && hasOpenedMedia) {
      throw StateError('Stop GStreamer playback before changing its sink.');
    }
    await _channel.invokeMethod<void>(
      'setVideoOutputSink',
      {'sink': sink.name},
    );
    gstreamerVideoSink.value = sink;
  }

  Future<void> selectGStreamerVideoShader(GStreamerVideoShader shader) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('GStreamer GLSL shaders are available on Linux.');
    }
    if (shader == GStreamerVideoShader.stack) {
      throw ArgumentError.value(shader, 'shader', 'Use the shader stack API.');
    }
    if (_backend == PlaybackBackendKind.gstreamer && hasOpenedMedia) {
      throw StateError('Stop GStreamer playback before changing its shader.');
    }
    await _channel.invokeMethod<void>(
      'setVideoShader',
      {'shader': shader.name},
    );
  }

  Future<void> selectGStreamerShaderStack(List<String> fragments) =>
      _selectGStreamerShaderStack(fragments, postResize: false);

  Future<void> selectGStreamerPostResizeShaderStack(
    List<String> fragments,
  ) =>
      _selectGStreamerShaderStack(fragments, postResize: true);

  Future<void> _selectGStreamerShaderStack(
    List<String> fragments, {
    required bool postResize,
  }) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('GStreamer GLSL shaders are available on Linux.');
    }
    if (_backend == PlaybackBackendKind.gstreamer && hasOpenedMedia) {
      throw StateError(
        postResize
            ? 'Stop GStreamer playback before changing its post-resize shader '
                'stack.'
            : 'Stop GStreamer playback before changing its shader stack.',
      );
    }
    if (fragments.length > 16 || (fragments.isEmpty && !postResize)) {
      throw ArgumentError.value(
        fragments.length,
        'fragments',
        postResize
            ? 'A post-resize shader stack can contain at most 16 fragments.'
            : 'A shader stack must contain between 1 and 16 fragments.',
      );
    }
    var totalBytes = 0;
    for (final fragment in fragments) {
      final byteLength = utf8.encode(fragment).length;
      if (fragment.trim().isEmpty ||
          byteLength > 262144 ||
          byteLength > 4194304 - totalBytes) {
        throw ArgumentError(
          postResize
              ? 'Post-resize shader fragments must be nonempty, at most '
                  '256 KiB each, and at most 4 MiB total.'
              : 'Shader fragments must be nonempty, at most 256 KiB each, '
                  'and at most 4 MiB total.',
        );
      }
      totalBytes += byteLength;
    }
    final arguments = <String, Object>{'fragments': fragments};
    if (postResize) arguments['stage'] = 'postResize';
    await _channel.invokeMethod<void>('setVideoShaderStack', {
      ...arguments,
    });
  }

  Future<void> reloadGStreamerShaderStack() async {
    final settings = SettingsController.to.settings;
    if (settings.gstreamerVideoShader != GStreamerVideoShader.stack) {
      throw StateError('No GStreamer shader stack is configured.');
    }
    await _applyConfiguredGStreamerShader();
  }

  Future<void> selectGStreamerPostResizeShaderStackFromPaths(
    List<String> paths,
  ) =>
      _selectGStreamerShaderStackFromPaths(paths, postResize: true);

  Future<void> selectGStreamerShaderStackFromPaths(List<String> paths) =>
      _selectGStreamerShaderStackFromPaths(paths, postResize: false);

  Future<void> _selectGStreamerShaderStackFromPaths(
    List<String> paths, {
    required bool postResize,
  }) async {
    if (paths.length > 16 ||
        (paths.isEmpty && !postResize) ||
        paths.toSet().length != paths.length) {
      throw ArgumentError.value(
        paths,
        'paths',
        postResize
            ? 'A post-resize shader stack can contain at most 16 unique files.'
            : 'A shader stack must contain 1 to 16 unique files.',
      );
    }
    final fragments = <String>[];
    var totalBytes = 0;
    for (final path in paths) {
      final shaderFile = File(path);
      if (!await shaderFile.exists()) {
        throw StateError(
          postResize
              ? 'A post-resize GStreamer shader file is unavailable.'
              : 'A GStreamer shader file is unavailable.',
        );
      }
      final fileLength = await shaderFile.length();
      if (fileLength == 0 ||
          fileLength > 262144 ||
          fileLength > 4194304 - totalBytes) {
        throw StateError(
          postResize
              ? 'Post-resize shader files must be nonempty, at most 256 KiB '
                  'each, and at most 4 MiB total.'
              : 'Shader files must be nonempty, at most 256 KiB each, and '
                  'at most 4 MiB total.',
        );
      }
      final fragment = await shaderFile.readAsString();
      if (fragment.trim().isEmpty) {
        throw StateError(
          postResize
              ? 'A post-resize GStreamer shader file is empty.'
              : 'A GStreamer shader file is empty.',
        );
      }
      fragments.add(fragment);
      totalBytes += fileLength;
    }
    await _selectGStreamerShaderStack(fragments, postResize: postResize);
  }

  Future<void> reloadGStreamerPostResizeShaderStack() async {
    final paths =
        SettingsController.to.settings.gstreamerVideoPostResizeShaderStackPaths;
    await selectGStreamerPostResizeShaderStackFromPaths(paths);
  }

  Future<void> selectGStreamerCustomShader(String fragment) async {
    if (!Platform.isLinux) {
      throw UnsupportedError('GStreamer GLSL shaders are available on Linux.');
    }
    if (_backend == PlaybackBackendKind.gstreamer && hasOpenedMedia) {
      throw StateError('Stop GStreamer playback before changing its shader.');
    }
    if (fragment.trim().isEmpty || fragment.length > 262144) {
      throw ArgumentError.value(
        fragment.length,
        'fragment',
        'Shader source must be between 1 and 262144 characters.',
      );
    }
    await _channel.invokeMethod<void>('setVideoShader', {
      'shader': GStreamerVideoShader.custom.name,
      'fragment': fragment,
    });
  }

  Future<void> _applyConfiguredGStreamerShader() async {
    final settings = SettingsController.to.settings;
    if (settings.gstreamerVideoShader == GStreamerVideoShader.stack) {
      final paths = settings.gstreamerVideoShaderStackPaths;
      await selectGStreamerShaderStackFromPaths(paths);
      return;
    }
    if (settings.gstreamerVideoShader != GStreamerVideoShader.custom) {
      await _channel.invokeMethod<void>('setVideoShader', {
        'shader': settings.gstreamerVideoShader.name,
      });
      return;
    }
    final path = settings.gstreamerVideoShaderPath;
    if (path.isEmpty) {
      throw StateError('The selected custom GLSL shader has no file path.');
    }
    final shaderFile = File(path);
    if (!await shaderFile.exists() || await shaderFile.length() > 262144) {
      throw StateError('The selected custom GLSL shader file is unavailable.');
    }
    final fragment = await shaderFile.readAsString();
    await selectGStreamerCustomShader(fragment);
  }

  Future<void> _applyConfiguredGStreamerPostResizeShaderStack() async {
    final paths =
        SettingsController.to.settings.gstreamerVideoPostResizeShaderStackPaths;
    await selectGStreamerPostResizeShaderStackFromPaths(paths);
  }

  Future<void> play() async {
    await _invokePlayerCommand('play');
  }

  Future<void> pause() async {
    await _invokePlayerCommand('pause');
  }

  Future<void> setScreenSaverInhibited(bool inhibited) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
        'Screen saver inhibition is available on Linux only.',
      );
    }
    await _channel.invokeMethod<void>(
      'setScreenSaverInhibited',
      {'inhibited': inhibited},
    );
  }

  Future<void> stop() async {
    await _invokePlayerCommand('stop');
    hasOpenedMedia = false;
    hasLiveAudioCapture = false;
    externalVideoSinkActive.value = false;
    isPlaying.value = false;
    completed.value = false;
    position.value = Duration.zero;
  }

  Future<void> seek(double seconds) async {
    if (hasLiveAudioCapture) return;
    await _invokePlayerCommand('seek', {'seconds': seconds});
  }

  Future<void> setVolume(double volume) async {
    if (_backend == PlaybackBackendKind.mpv) return;
    if (!hasOpenedMedia) return;
    await _invokePlayerCommand('setVolume', {'volume': volume});
  }

  Future<void> setRate(double rate) async {
    if (hasLiveAudioCapture) return;
    if (_backend == PlaybackBackendKind.mpv) return;
    if (!hasOpenedMedia) return;
    await _invokePlayerCommand('setRate', {'rate': rate});
  }

  Future<void> moveToTrash(String location) async {
    if (!Platform.isLinux) {
      throw UnsupportedError(
          'Moving files to Trash is supported on Linux only.');
    }
    try {
      await _channel.invokeMethod<void>('moveToTrash', {'location': location});
      lastError.value = '';
    } catch (error) {
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<void> setVideoProperties({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
  }) async {
    if (_backend == PlaybackBackendKind.mpv || !hasOpenedMedia) return;
    await _invokePlayerCommand('setVideoProperties', {
      'brightness': brightness,
      'contrast': contrast,
      'saturation': saturation,
      'hue': hue,
    });
  }

  Future<void> setVideoTransform({
    required VideoTransform transform,
    VideoCropAspect cropAspect = VideoCropAspect.original,
    int cropLeft = 0,
    int cropRight = 0,
    int cropTop = 0,
    int cropBottom = 0,
    int bottomMarginPercent = 0,
    required bool deinterlaceEnabled,
  }) async {
    if (_backend != PlaybackBackendKind.gstreamer) {
      throw UnsupportedError(
        'Video geometry and deinterlacing currently require GStreamer.',
      );
    }
    await _channel.invokeMethod<void>('setVideoTransform', {
      'transform': transform.name,
      'cropAspect': cropAspect.name,
      'cropLeft': cropLeft,
      'cropRight': cropRight,
      'cropTop': cropTop,
      'cropBottom': cropBottom,
      'bottomMarginPercent': bottomMarginPercent,
      'deinterlace': deinterlaceEnabled,
    });
  }

  Future<void> setVideoResize({
    required VideoResizeCondition condition,
    required int width,
    required int height,
  }) async {
    if (_backend != PlaybackBackendKind.gstreamer &&
        _backend != PlaybackBackendKind.vlc) {
      throw UnsupportedError(
        'Native video resizing requires GStreamer or VLC on Linux.',
      );
    }
    if (width < Settings.minVideoResizeDimension ||
        width > Settings.maxVideoResizeDimension) {
      throw RangeError.range(
        width,
        Settings.minVideoResizeDimension,
        Settings.maxVideoResizeDimension,
        'width',
      );
    }
    if (height < Settings.minVideoResizeDimension ||
        height > Settings.maxVideoResizeDimension) {
      throw RangeError.range(
        height,
        Settings.minVideoResizeDimension,
        Settings.maxVideoResizeDimension,
        'height',
      );
    }
    await _channel.invokeMethod<void>('setVideoResize', {
      'condition': condition.name,
      'width': width,
      'height': height,
    });
  }

  Future<void> setVideoEffects({
    required double gamma,
    required double sigma,
  }) async {
    if (_backend != PlaybackBackendKind.gstreamer) {
      throw UnsupportedError('Video effects currently require GStreamer.');
    }
    if (!gamma.isFinite || gamma < 0.1 || gamma > 4.0) {
      throw ArgumentError.value(
        gamma,
        'gamma',
        'Must be between 0.1 and 4.0.',
      );
    }
    if (!sigma.isFinite || sigma < -20.0 || sigma > 20.0) {
      throw ArgumentError.value(
        sigma,
        'sigma',
        'Must be between -20 and 20.',
      );
    }
    await _channel.invokeMethod<void>('setVideoEffects', {
      'gamma': gamma,
      'sigma': sigma,
    });
  }

  Future<void> setVideoStereoMode({
    required VideoStereoLayout layout,
    required VideoStereoEye eye,
  }) async {
    if (_backend != PlaybackBackendKind.gstreamer) {
      throw UnsupportedError('SBS/TAB to 2D conversion requires GStreamer.');
    }
    await _channel.invokeMethod<void>('setVideoStereoMode', {
      'layout': layout.name,
      'eye': eye.name,
    });
  }

  Future<void> captureVideoFrame(String outputPath) async {
    if (!hasOpenedMedia) {
      throw StateError('There is no open video to capture.');
    }
    if (_backend == null || _backend == PlaybackBackendKind.mpv) {
      throw StateError('The native video capture backend is not selected.');
    }
    final savedPath = await _channel.invokeMethod<String>(
      'captureVideoFrame',
      {'outputPath': outputPath},
    );
    if (savedPath != outputPath) {
      throw StateError('The native playback backend did not save the frame.');
    }
  }

  Future<void> setVideoOutputRect({
    required int x,
    required int y,
    required int width,
    required int height,
  }) async {
    _videoOutputRect = {'x': x, 'y': y, 'width': width, 'height': height};
    await _applyVideoOutputRect();
  }

  Future<void> _applyVideoOutputRect() async {
    final rect = _videoOutputRect;
    if (_backend != PlaybackBackendKind.gstreamer ||
        gstreamerVideoSink.value == GStreamerVideoSink.flutterTexture ||
        rect == null ||
        !hasOpenedMedia) {
      return;
    }
    await _channel.invokeMethod<void>('setVideoOutputRect', rect);
  }

  Future<void> _invokePlayerCommand(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    if (_backend == PlaybackBackendKind.mpv) return;
    try {
      await _ensureInitialized();
      await _channel.invokeMethod<void>(method, arguments);
    } catch (error) {
      lastError.value = error.toString();
      rethrow;
    }
  }

  Future<void> _refreshState() async {
    if (_backend == null || _backend == PlaybackBackendKind.mpv) return;
    try {
      final state = await _channel.invokeMapMethod<String, dynamic>('getState');
      if (state == null) {
        throw StateError('The native playback backend returned no state.');
      }
      isPlaying.value = state['isPlaying'] == true;
      completed.value = state['completed'] == true;
      position.value = _durationFromSeconds(state['position']);
      duration.value = _durationFromSeconds(state['duration']);
      final count = state['transitionCount'];
      if (count is int && count > transitionCount.value) {
        transitionCount.value = count;
      }
      final error = state['error'];
      if (error is String && error.isNotEmpty) {
        lastError.value = error;
      }
      _updateSubtitleTracks(state);
      final subtitleDelay = state['subtitleDelaySeconds'];
      if (subtitleDelay is num && subtitleDelay.isFinite) {
        subtitleDelaySeconds.value = subtitleDelay.toDouble();
      }
    } catch (error, stackTrace) {
      lastError.value = 'Could not read native playback state: $error';
      debugPrintStack(
        label: 'Native playback state polling failed',
        stackTrace: stackTrace,
      );
    }
  }

  void _updateSubtitleTracks(Map<String, dynamic> state) {
    final rawTracks = state['subtitleTracks'];
    if (rawTracks is! List) return;
    final tracks = <SubtitleTrack>[];
    for (final entry in rawTracks) {
      if (entry is! Map || entry['id'] is! num) continue;
      final id = (entry['id'] as num).toInt().toString();
      final title = entry['title'];
      tracks.add(SubtitleTrack(
        id,
        title is String && title.isNotEmpty ? title : null,
        null,
      ));
    }

    var tracksChanged = tracks.length != availableSubtitleTracks.length;
    for (var index = 0; !tracksChanged && index < tracks.length; index++) {
      final left = tracks[index];
      final right = availableSubtitleTracks[index];
      tracksChanged = left.id != right.id || left.title != right.title;
    }
    if (tracksChanged) availableSubtitleTracks.assignAll(tracks);

    final rawCurrentTrack = state['subtitleTrack'];
    final currentTrackId =
        rawCurrentTrack is num ? rawCurrentTrack.toInt().toString() : null;
    SubtitleTrack? currentTrack;
    if (currentTrackId == null || currentTrackId == '-1') {
      currentTrack = SubtitleTrack.no();
    } else {
      for (final track in tracks) {
        if (track.id == currentTrackId) {
          currentTrack = track;
          break;
        }
      }
    }
    if (currentSubtitleTrack.value?.id != currentTrack?.id) {
      currentSubtitleTrack.value = currentTrack;
    }
  }

  Duration? _durationFromSeconds(dynamic value) {
    if (value is! num || !value.isFinite || value < 0) return null;
    return Duration(milliseconds: (value * 1000).round());
  }

  @override
  void onClose() {
    _stateTimer?.cancel();
    final initialized = _initialization;
    if (initialized != null) {
      unawaited(_disposePlayer(initialized));
    }
    super.onClose();
  }

  Future<void> _disposePlayer(Future<int> initialized) async {
    try {
      await initialized;
      await _channel.invokeMethod<void>('dispose');
    } catch (error, stackTrace) {
      lastError.value = 'Could not dispose native playback: $error';
      debugPrintStack(
        label: 'Native playback disposal failed',
        stackTrace: stackTrace,
      );
    }
  }
}
