import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('rein_player/native_playback');
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  final calls = <MethodCall>[];
  late Directory storageDirectory;

  setUpAll(() async {
    storageDirectory = await Directory.systemTemp.createTemp(
      'rein-player-native-tests-',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          pathProviderChannel,
          (_) async => storageDirectory.path,
        );
    await GetStorage.init();
  });

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'initialize' => 17,
            'captureVideoFrame' => '/tmp/frame.png',
            'startV4l2Timeshift' => 'file:///tmp/playlist.m3u8',
            'getV4l2TimeshiftError' => '',
            'getState' => {
              'isPlaying': true,
              'completed': false,
              'position': 5.25,
              'duration': 120.0,
              'error': '',
            },
            'listAudioOutputDevices' => [
              {'id': 'alsa:device-1', 'name': 'Built-in Audio'},
            ],
            _ => true,
          };
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (Get.isRegistered<SettingsController>()) {
      await Get.delete<SettingsController>();
    }
  });

  tearDownAll(() async {
    Get.reset();
    await GetStorage().erase();
    await storageDirectory.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
  });

  test(
    'opens selected native backend and reflects texture and playback state',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      await controller.open('/tmp/video.mp4');

      expect(controller.textureId.value, 17);
      expect(controller.isPlaying.value, isTrue);
      expect(controller.position.value, const Duration(milliseconds: 5250));
      expect(controller.duration.value, const Duration(seconds: 120));
      expect(
        calls.map((call) => call.method),
        containsAll(['initialize', 'setBackend', 'open', 'getState']),
      );
      expect(calls.firstWhere((call) => call.method == 'open').arguments, {
        'location': '/tmp/video.mp4',
      });

      controller.onClose();
    },
  );

  test('loads an external subtitle on a native Linux backend', () async {
    final subtitleFile = File('${storageDirectory.path}/native-subtitle.srt');
    await subtitleFile.writeAsString('1\n00:00:01,000 --> 00:00:02,000\nHello');
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);
    await controller.open('/tmp/video.mp4');
    await controller.loadExternalSubtitle(subtitleFile.path);

    expect(
      calls
          .lastWhere((call) => call.method == 'loadExternalSubtitle')
          .arguments,
      {'path': subtitleFile.path},
    );
    controller.onClose();
    await subtitleFile.delete();
  }, skip: !Platform.isLinux);

  test(
    'passes Linux live capture rate and smoothing settings to native code',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.open(
        '',
        sourceDevice: LinuxMediaInputLocations.liveScreenCaptureSourceDevice,
      );

      expect(calls.firstWhere((call) => call.method == 'open').arguments, {
        'location': '',
        'sourceDevice': LinuxMediaInputLocations.liveScreenCaptureSourceDevice,
        'captureFrameRate': 30,
        'captureSmoothingSigma': 0.0,
        'captureIncludeCursor': true,
        'captureSplit': false,
      });
      controller.onClose();
    },
    skip: !Platform.isLinux,
  );

  testWidgets('passes saved areas and layout settings for Linux live PIP '
      'capture', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    final settingsController = Get.put(SettingsController());
    await tester.pump();
    settingsController.settings = Settings(
      captureArea1X: 10,
      captureArea1Y: 20,
      captureArea1Width: 320,
      captureArea1Height: 180,
      captureArea2X: 40,
      captureArea2Y: 60,
      captureArea2Width: 160,
      captureArea2Height: 90,
      capturePipPrimaryArea: 2,
      capturePipSizePercent: 35,
      capturePipHorizontalPosition: 75,
      capturePipVerticalPosition: 25,
      liveScreenCaptureSplitEnabled: true,
    );
    final controller = NativePlaybackBackendController();
    await controller.open(
      'screen-capture://desktop-pip',
      sourceDevice: LinuxMediaInputLocations.liveScreenCaptureSourceDevice,
    );

    expect(calls.firstWhere((call) => call.method == 'open').arguments, {
      'location': 'screen-capture://desktop-pip',
      'sourceDevice': LinuxMediaInputLocations.liveScreenCaptureSourceDevice,
      'captureFrameRate': Settings.defaultLiveScreenCaptureFrameRate,
      'captureSmoothingSigma': 0.0,
      'capturePip': true,
      'captureArea1X': 10,
      'captureArea1Y': 20,
      'captureArea1Width': 320,
      'captureArea1Height': 180,
      'captureArea2X': 40,
      'captureArea2Y': 60,
      'captureArea2Width': 160,
      'captureArea2Height': 90,
      'capturePipPrimaryArea': 2,
      'capturePipSizePercent': 35,
      'capturePipHorizontalPosition': 75,
      'capturePipVerticalPosition': 25,
      'captureIncludeCursor': true,
      'captureSplit': true,
    });
    controller.onClose();
  }, skip: !Platform.isLinux);

  test('starts and stops V4L2 timeshift through the native bridge', () async {
    final controller = NativePlaybackBackendController();
    final playlist = await controller.startV4l2Timeshift(
      devicePath: '/dev/video2',
      audioCaptureDevice: 'alsa_input.test',
    );
    final error = await controller.getV4l2TimeshiftError();
    await controller.stopV4l2Timeshift();

    expect(playlist, 'file:///tmp/playlist.m3u8');
    expect(error, isEmpty);
    expect(
      calls.firstWhere((call) => call.method == 'startV4l2Timeshift').arguments,
      {'devicePath': '/dev/video2', 'audioCaptureDevice': 'alsa_input.test'},
    );
    expect(calls.map((call) => call.method), contains('stopV4l2Timeshift'));
    controller.onClose();
  }, skip: !Platform.isLinux);

  test('selects and persists the requested GStreamer output sink', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(
      PlaybackBackendKind.gstreamer,
      videoSink: GStreamerVideoSink.glimagesink,
    );

    expect(
      calls.firstWhere((call) => call.method == 'setVideoOutputSink').arguments,
      {'sink': 'glimagesink'},
    );
    expect(controller.gstreamerVideoSink.value, GStreamerVideoSink.glimagesink);

    controller.onClose();
  });

  test('lists and selects a native audio output device', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);

    final devices = await controller.listAudioOutputDevices(
      PlaybackBackendKind.gstreamer,
    );
    await controller.setAudioOutputDevice(
      backend: PlaybackBackendKind.gstreamer,
      deviceId: devices.single.id,
    );

    expect(devices.single.name, 'Built-in Audio');
    expect(
      calls
          .lastWhere((call) => call.method == 'setAudioOutputDevice')
          .arguments,
      {'backend': 'gstreamer', 'deviceId': 'alsa:device-1'},
    );
    controller.onClose();
  });

  test('sends validated equalizer state to the Linux backend', () async {
    final controller = NativePlaybackBackendController();
    await controller.setAudioEqualizer(
      enabled: true,
      gains: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    );

    expect(
      calls.lastWhere((call) => call.method == 'setAudioEqualizer').arguments,
      {
        'enabled': true,
        'gains': [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
      },
    );
    controller.onClose();
  });

  test('selects a GStreamer GLSL shader before playback starts', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);
    await controller.selectGStreamerVideoShader(GStreamerVideoShader.grayscale);

    expect(
      calls.firstWhere((call) => call.method == 'setVideoShader').arguments,
      {'shader': 'grayscale'},
    );
    controller.onClose();
  });

  test(
    'sends a bounded custom GStreamer fragment shader to native code',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      await controller.selectGStreamerCustomShader(
        'void main() { gl_FragColor = vec4(1.0); }',
      );

      expect(
        calls.lastWhere((call) => call.method == 'setVideoShader').arguments,
        {
          'shader': 'custom',
          'fragment': 'void main() { gl_FragColor = vec4(1.0); }',
        },
      );
      await expectLater(
        controller.selectGStreamerCustomShader(''),
        throwsArgumentError,
      );
      controller.onClose();
    },
  );

  test('sends an ordered GStreamer GLSL stack to native code', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);
    const fragments = [
      'void main() { gl_FragColor = vec4(0.5); }',
      'void main() { gl_FragColor = vec4(1.0); }',
    ];
    await controller.selectGStreamerShaderStack(fragments);

    expect(
      calls.lastWhere((call) => call.method == 'setVideoShaderStack').arguments,
      {'fragments': fragments},
    );
    await expectLater(
      controller.selectGStreamerShaderStack(const []),
      throwsArgumentError,
    );
    controller.onClose();
  });

  test(
    'sends and clears an ordered GStreamer post-resize shader stack',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      const fragments = [
        'void main() { gl_FragColor = vec4(0.5); }',
        'void main() { gl_FragColor = vec4(1.0); }',
      ];

      await controller.selectGStreamerPostResizeShaderStack(fragments);
      expect(
        calls
            .lastWhere((call) => call.method == 'setVideoShaderStack')
            .arguments,
        {'fragments': fragments, 'stage': 'postResize'},
      );

      await controller.selectGStreamerPostResizeShaderStack(const []);
      expect(
        calls
            .lastWhere((call) => call.method == 'setVideoShaderStack')
            .arguments,
        {'fragments': <String>[], 'stage': 'postResize'},
      );
      await expectLater(
        controller.selectGStreamerPostResizeShaderStack(
          List.filled(17, fragments.first),
        ),
        throwsArgumentError,
      );
      await expectLater(
        controller.selectGStreamerPostResizeShaderStack(['']),
        throwsArgumentError,
      );
      controller.onClose();
    },
  );

  test(
    'sends GStreamer geometry and deinterlace settings to native backend',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      await controller.setVideoTransform(
        transform: VideoTransform.rotate90,
        cropAspect: VideoCropAspect.ratio185x100,
        cropLeft: 1,
        cropRight: 2,
        cropTop: 3,
        cropBottom: 4,
        bottomMarginPercent: 15,
        deinterlaceEnabled: true,
      );

      expect(
        calls.lastWhere((call) => call.method == 'setVideoTransform').arguments,
        {
          'transform': 'rotate90',
          'cropAspect': 'ratio185x100',
          'cropLeft': 1,
          'cropRight': 2,
          'cropTop': 3,
          'cropBottom': 4,
          'bottomMarginPercent': 15,
          'deinterlace': true,
        },
      );
      controller.onClose();
    },
  );

  test(
    'sends native video resize settings and validates target dimensions',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      await controller.setVideoResize(
        condition: VideoResizeCondition.largerThanTarget,
        width: 1920,
        height: 1080,
      );

      expect(
        calls.lastWhere((call) => call.method == 'setVideoResize').arguments,
        {'condition': 'largerThanTarget', 'width': 1920, 'height': 1080},
      );
      await expectLater(
        controller.setVideoResize(
          condition: VideoResizeCondition.always,
          width: 1,
          height: 720,
        ),
        throwsRangeError,
      );
      controller.onClose();
    },
  );

  test('routes video resize settings to VLC', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.vlc);
    await controller.setVideoResize(
      condition: VideoResizeCondition.always,
      width: 1280,
      height: 720,
    );

    expect(
      calls.lastWhere((call) => call.method == 'setVideoResize').arguments,
      {'condition': 'always', 'width': 1280, 'height': 720},
    );
    controller.onClose();
  });

  test('sends a validated gamma value to GStreamer', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);
    await controller.setVideoEffects(gamma: 1.5, sigma: -2);

    expect(
      calls.lastWhere((call) => call.method == 'setVideoEffects').arguments,
      {'gamma': 1.5, 'sigma': -2.0},
    );
    await expectLater(
      controller.setVideoEffects(gamma: 5, sigma: 0),
      throwsArgumentError,
    );
    await expectLater(
      controller.setVideoEffects(gamma: 1, sigma: 21),
      throwsArgumentError,
    );
    controller.onClose();
  });

  test('sends SBS/TAB layout and selected eye to GStreamer', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);
    await controller.setVideoStereoMode(
      layout: VideoStereoLayout.sideBySide,
      eye: VideoStereoEye.right,
    );

    expect(
      calls.lastWhere((call) => call.method == 'setVideoStereoMode').arguments,
      {'layout': 'sideBySide', 'eye': 'right'},
    );
    controller.onClose();
  });

  test('routes playback speed to the selected native backend', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.vlc);
    await controller.open('/tmp/video.mp4');
    await controller.setRate(1.5);

    expect(calls.firstWhere((call) => call.method == 'setRate').arguments, {
      'rate': 1.5,
    });

    controller.onClose();
  });

  test(
    'captures the current frame through the selected native backend',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.setBackend(PlaybackBackendKind.gstreamer);
      await controller.open('/tmp/video.mp4');
      await controller.captureVideoFrame('/tmp/frame.png');

      expect(
        calls
            .firstWhere((call) => call.method == 'captureVideoFrame')
            .arguments,
        {'outputPath': '/tmp/frame.png'},
      );

      controller.onClose();
    },
  );

  test('moves files to Trash through the Linux native handler', () async {
    final controller = NativePlaybackBackendController();
    await controller.moveToTrash('/tmp/test-video.mp4');

    expect(calls.map((call) => call.method), contains('moveToTrash'));
    expect(calls.firstWhere((call) => call.method == 'moveToTrash').arguments, {
      'location': '/tmp/test-video.mp4',
    });
  }, skip: !Platform.isLinux);
}
