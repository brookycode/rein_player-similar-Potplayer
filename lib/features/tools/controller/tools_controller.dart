import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/tools/helpers/capture_image_composer.dart';
import 'package:rein_player/features/tools/helpers/ffmpeg_stream_recorder.dart';
import 'package:rein_player/features/tools/helpers/video_frame_image_encoder.dart';
import 'package:rein_player/features/tools/models/capture_region.dart';
import 'package:rein_player/features/tools/views/capture_area_selection_dialog.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/video_frame_sequence_filename.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:url_launcher/url_launcher.dart';

class ToolsController extends GetxController {
  static ToolsController get to => Get.find();

  static const MethodChannel _channel = MethodChannel(
    'rein_player/native_playback',
  );
  bool _thumbnailSheetRunning = false;
  final isStreamRecording = false.obs;
  final FfmpegStreamRecorder _ffmpegStreamRecorder = FfmpegStreamRecorder();
  String? _streamRecordingPath;
  PlaybackBackendKind? _streamRecordingBackend;
  bool _streamRecordingUsesFfmpeg = false;
  bool _streamRecordingAudioOnly = false;

  void openBrowserWindow(BuildContext context) {
    unawaited(_openBrowserWindow(context));
  }

  Future<void> _openBrowserWindow(BuildContext context) async {
    final urlController = TextEditingController(text: 'https://');
    try {
      final url = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(
            LocaleKeys.browserWindowTitle.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          content: TextField(
            controller: urlController,
            autofocus: true,
            keyboardType: TextInputType.url,
            style: const TextStyle(color: RpColors.white),
            decoration: InputDecoration(
              labelText: LocaleKeys.browserAddress.tr,
            ),
            onSubmitted: (value) => Navigator.pop(dialogContext, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(LocaleKeys.browserCancel.tr),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, urlController.text.trim()),
              child: Text(LocaleKeys.browserOpen.tr),
            ),
          ],
        ),
      );
      if (url == null) return;
      final uri = Uri.tryParse(url.trim());
      if (uri == null ||
          !const {'http', 'https'}.contains(uri.scheme) ||
          uri.host.isEmpty) {
        throw FormatException(LocaleKeys.browserInvalidAddress.tr);
      }
      if (Platform.isLinux) {
        final opened = await _channel.invokeMethod<bool>('openBrowserWindow', {
          'url': uri.toString(),
        });
        if (opened != true) {
          throw StateError('The in-app browser could not be opened.');
        }
      } else if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('No browser could open ${uri.toString()}.');
      }
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.browserOpenFailed.trParams({'error': '$error'}),
      );
    } finally {
      urlController.dispose();
    }
  }

  Future<void> captureFullScreen() => _capture();

  Future<void> captureVideoFrame() async {
    try {
      final outputDirectory = await _outputDirectory();
      final format = SettingsController.to.settings.videoFrameImageFormat;
      final outputPath = path.join(
        outputDirectory.path,
        'rein-player-frame-${_timestampSuffix()}.${format.fileExtension}',
      );
      await _captureVideoFrameWithFormat(outputPath, format);

      RpSnackbar.success(
        message: LocaleKeys.videoFrameSaved.trParams({'path': outputPath}),
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoFrameCaptureFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Future<void> copyVideoFrameToClipboard() async {
    Directory? temporaryDirectory;
    try {
      if (!Platform.isLinux) {
        throw UnsupportedError(
          'Copying video frames to the clipboard is supported on Linux only.',
        );
      }
      temporaryDirectory = await Directory.systemTemp.createTemp(
        'rein-player-frame-',
      );
      final outputPath = path.join(temporaryDirectory.path, 'frame.png');
      await _captureVideoFrameToPath(outputPath);
      final copied = await _channel.invokeMethod<bool>(
        'copyVideoFrameToClipboard',
        {'path': outputPath},
      );
      if (copied != true) {
        throw StateError('The desktop clipboard did not accept the image.');
      }
      RpSnackbar.success(message: LocaleKeys.videoFrameCopiedToClipboard.tr);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoFrameClipboardFailed.trParams({
          'error': '$error',
        }),
      );
    } finally {
      if (temporaryDirectory != null) {
        try {
          await temporaryDirectory.delete(recursive: true);
        } catch (error) {
          RpSnackbar.error(
            message: LocaleKeys.videoFrameClipboardCleanupFailed.trParams({
              'error': '$error',
            }),
          );
        }
      }
    }
  }

  Future<void> captureVideoFrameSequence() async {
    final settings = SettingsController.to.settings;
    final backend = settings.playbackBackend;
    final frameInterval =
        settings.videoFrameSequenceIntervalMode ==
            VideoFrameSequenceIntervalMode.frames
        ? settings.videoFrameSequenceIntervalFrames
        : null;
    if (frameInterval != null && backend != PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.videoFrameSequenceFrameModeMpvOnly.tr,
      );
      return;
    }
    final isPlaying = backend == PlaybackBackendKind.mpv
        ? VideoAndControlController.to.isVideoPlaying.value
        : NativePlaybackBackendController.to.isPlaying.value;
    final isMpvFrameCapture = frameInterval != null;
    if (!isPlaying &&
        !(isMpvFrameCapture &&
            VideoAndControlController.to.currentVideo.value != null)) {
      RpSnackbar.error(message: LocaleKeys.videoFrameSequenceNeedsPlayback.tr);
      return;
    }

    try {
      final outputDirectory = await _outputDirectory();
      final frameCount = settings.videoFrameSequenceCount;
      final frameIntervalMs = settings.videoFrameSequenceIntervalMs;
      final format = settings.videoFrameImageFormat;
      final filenameTemplate = settings.videoFrameSequenceFilenameTemplate;
      final mediaName =
          VideoAndControlController.to.currentVideo.value?.name ?? 'video';
      final capturedAt = DateTime.now();
      final outputPaths = List.generate(frameCount, (index) {
        final outputFilename = videoFrameSequenceFilename(
          template: filenameTemplate,
          capturedAt: capturedAt,
          mediaName: mediaName,
          index: index + 1,
          format: format,
          fallbackTimestamp: _timestampSuffix(),
        );
        return path.join(outputDirectory.path, outputFilename);
      });
      if (filenameTemplate.isNotEmpty) {
        if (outputPaths.toSet().length != outputPaths.length) {
          throw StateError(LocaleKeys.videoFrameSequenceFilenameConflict.tr);
        }
        for (final outputPath in outputPaths) {
          if (await File(outputPath).exists()) {
            throw StateError(LocaleKeys.videoFrameSequenceFilenameConflict.tr);
          }
        }
      }
      var pausedForFrameCapture = false;
      if (isMpvFrameCapture && isPlaying) {
        await VideoPlayer.getInstance.player.pause();
        pausedForFrameCapture = true;
      }
      try {
        for (var index = 0; index < frameCount; index++) {
          await _captureVideoFrameWithFormat(outputPaths[index], format);
          if (index < frameCount - 1) {
            if (frameInterval != null) {
              await VideoPlayer.getInstance.command([
                'frame-step',
                '$frameInterval',
              ]);
              await Future<void>.delayed(const Duration(milliseconds: 50));
            } else {
              await Future<void>.delayed(
                Duration(milliseconds: frameIntervalMs),
              );
            }
          }
        }
      } finally {
        if (pausedForFrameCapture) {
          await VideoPlayer.getInstance.player.play();
        }
      }
      RpSnackbar.success(
        message: LocaleKeys.videoFrameSequenceSaved.trParams({
          'count': '$frameCount',
          'path': outputDirectory.path,
        }),
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoFrameSequenceFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Future<void> toggleStreamRecording() async {
    if (isStreamRecording.value) {
      await stopStreamRecording();
    } else {
      await startStreamRecording();
    }
  }

  Future<void> startStreamRecording() async {
    final backend = SettingsController.to.settings.playbackBackend;
    final media = VideoAndControlController.to.currentVideo.value;
    if (media == null) {
      RpSnackbar.error(message: LocaleKeys.videoRecordingNoMedia.tr);
      return;
    }

    try {
      final outputDirectory = await _outputDirectory();
      final settings = SettingsController.to.settings;
      final audioOnly = settings.ffmpegAudioOnlyRecording;
      final usesFfmpeg = FfmpegStreamRecorder.shouldUseFfmpegForVideoRecording(
        backend: backend,
        videoCodec: settings.ffmpegVideoRecordingCodec,
        segmentDuration: settings.ffmpegRecordingSegmentDuration,
        audioOnly: audioOnly,
      );
      final outputPath = path.join(
        outputDirectory.path,
        'rein-player-recording-${_timestampSuffix()}.${audioOnly ? 'mka' : 'mkv'}',
      );
      final segmentDuration = !usesFfmpeg
          ? FfmpegRecordingSegmentDuration.off
          : settings.ffmpegRecordingSegmentDuration;
      if (!usesFfmpeg) {
        await VideoPlayer.getInstance.setProperty('stream-record', outputPath);
      } else {
        if (media.sourceDevice != null) {
          throw UnsupportedError(
            'Source recording is not supported for device or disc inputs.',
          );
        }
        await _ffmpegStreamRecorder.start(
          source: media.playbackLocation ?? media.location,
          outputPath: outputPath,
          position: ControlsController.to.videoPosition.value ?? Duration.zero,
          videoCodec: settings.ffmpegVideoRecordingCodec,
          segmentDuration: segmentDuration,
          audioOnly: audioOnly,
        );
      }
      _streamRecordingPath = outputPath;
      _streamRecordingBackend = backend;
      _streamRecordingUsesFfmpeg = usesFfmpeg;
      _streamRecordingAudioOnly = audioOnly;
      isStreamRecording.value = true;
      final displayPath = backend == PlaybackBackendKind.mpv && !usesFfmpeg
          ? outputPath
          : FfmpegStreamRecorder.outputPatternFor(outputPath, segmentDuration);
      RpSnackbar.success(
        message: LocaleKeys.videoRecordingStarted.trParams({
          'path': displayPath,
        }),
      );
      RpSnackbar.info(
        message: audioOnly
            ? LocaleKeys.videoRecordingAudioOnlyCaution.tr
            : !usesFfmpeg
            ? LocaleKeys.videoRecordingCaution.tr
            : LocaleKeys.videoRecordingSourceCaution.tr,
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoRecordingStartFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Future<void> stopStreamRecording() async {
    final outputPath = _streamRecordingPath;
    final backend = _streamRecordingBackend;
    final usesFfmpeg = _streamRecordingUsesFfmpeg;
    if (!isStreamRecording.value || outputPath == null || backend == null) {
      RpSnackbar.error(message: LocaleKeys.videoRecordingNotStarted.tr);
      return;
    }

    try {
      int? exitCode;
      final audioOnly = _streamRecordingAudioOnly;
      late final List<File> outputFiles;
      if (!usesFfmpeg) {
        await VideoPlayer.getInstance.setProperty('stream-record', '');
        outputFiles = [File(outputPath)];
      } else {
        exitCode = await _ffmpegStreamRecorder.stop();
        outputFiles = await _ffmpegStreamRecorder.outputFiles();
      }
      isStreamRecording.value = false;
      _streamRecordingPath = null;
      _streamRecordingBackend = null;
      _streamRecordingUsesFfmpeg = false;
      _streamRecordingAudioOnly = false;
      if (outputFiles.isEmpty) {
        throw StateError('The selected recorder produced no output files.');
      }
      for (final outputFile in outputFiles) {
        if (!await outputFile.exists() || await outputFile.length() == 0) {
          throw StateError('The selected recorder produced no output file.');
        }
        if (usesFfmpeg) {
          final probe = await Process.run('ffprobe', [
            '-v',
            'error',
            '-show_entries',
            'stream=codec_type',
            '-of',
            'csv=p=0',
            outputFile.path,
          ], runInShell: false);
          final streamTypes = probe.stdout.toString().trim().split('\n');
          if (probe.exitCode != 0 ||
              !(audioOnly
                  ? streamTypes.any((type) => type == 'audio')
                  : streamTypes.any(
                      (type) => type == 'video' || type == 'audio',
                    ))) {
            final details = probe.stderr.toString().trim();
            throw StateError(
              details.isEmpty ? 'FFprobe found no playable streams.' : details,
            );
          }
        }
      }
      if (exitCode != null &&
          exitCode != 0 &&
          exitCode != 130 &&
          exitCode != 255) {
        final details = _ffmpegStreamRecorder.errorOutput;
        throw StateError(
          details.isEmpty ? 'FFmpeg exited with status $exitCode.' : details,
        );
      }
      if (outputFiles.length > 1) {
        RpSnackbar.success(
          message: LocaleKeys.videoRecordingStoppedSegments.trParams({
            'count': '${outputFiles.length}',
            'path': outputFiles.first.parent.path,
          }),
        );
      } else {
        RpSnackbar.success(
          message: LocaleKeys.videoRecordingStopped.trParams({
            'path': outputFiles.single.path,
          }),
        );
      }
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoRecordingStopFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Future<void> createVideoThumbnailSheet() async {
    if (_thumbnailSheetRunning) return;
    final frameBytes = <Uint8List>[];
    final positions = <Duration>[];
    final backend = SettingsController.to.settings.playbackBackend;
    final nativeController = NativePlaybackBackendController.to;
    final controls = ControlsController.to;
    final playerController = VideoAndControlController.to;
    final wasPlaying = backend == PlaybackBackendKind.mpv
        ? playerController.isVideoPlaying.value
        : nativeController.isPlaying.value;
    final originalPosition = controls.videoPosition.value;
    if (originalPosition == null) {
      RpSnackbar.error(
        message: LocaleKeys.videoThumbnailSheetFailed.trParams({
          'error': 'There is no active video position.',
        }),
      );
      return;
    }
    _thumbnailSheetRunning = true;
    var shouldRestorePlayback = false;
    Directory? temporaryDirectory;

    try {
      final tempDirectory = await Directory.systemTemp.createTemp(
        'rein-player-thumbnails-',
      );
      temporaryDirectory = tempDirectory;
      final settings = SettingsController.to.settings;
      final duration = controls.videoDuration.value;
      if (duration == null || duration.inSeconds < 2) {
        throw StateError('The current video has no usable duration.');
      }
      shouldRestorePlayback = true;
      await _pauseForThumbnailCapture(backend);

      const frameCount = 6;
      for (var index = 0; index < frameCount; index++) {
        final position = Duration(
          milliseconds:
              (duration.inMilliseconds * (index + 1) / (frameCount + 1))
                  .round(),
        );
        positions.add(position);
        await _seekForThumbnailCapture(backend, position);
        await Future<void>.delayed(const Duration(milliseconds: 500));

        final framePath = path.join(tempDirectory.path, 'frame-$index.png');
        await _captureVideoFrameToPath(framePath);
        frameBytes.add(
          await resizeVideoThumbnailFramePng(
            await File(framePath).readAsBytes(),
            targetWidth: videoThumbnailSheetFrameWidth(
              settings.videoThumbnailSheetWidth,
              settings.videoThumbnailSheetColumns,
              settings.videoThumbnailSheetMargin,
            ).round(),
          ),
        );
      }

      final sheet = await composeVideoThumbnailSheetPng(
        frameBytes: frameBytes,
        positions: positions,
        sheetWidth: settings.videoThumbnailSheetWidth,
        columns: settings.videoThumbnailSheetColumns,
        margin: settings.videoThumbnailSheetMargin,
        includeTimestamps: settings.videoThumbnailSheetShowTimestamps,
        mediaName: playerController.currentVideo.value?.name,
        showMediaName: settings.videoThumbnailSheetShowMediaName,
        labelFontSize: settings.videoThumbnailSheetLabelFontSize,
        boldLabels: settings.videoThumbnailSheetBoldLabels,
        showPlayerMark: settings.videoThumbnailSheetShowPlayerMark,
      );
      final outputDirectory = await _outputDirectory();
      final outputPath = path.join(
        outputDirectory.path,
        'rein-player-thumbnails-${_timestampSuffix()}.png',
      );
      await File(outputPath).writeAsBytes(sheet, flush: true);
      RpSnackbar.success(
        message: LocaleKeys.videoThumbnailSheetSaved.trParams({
          'path': outputPath,
        }),
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.videoThumbnailSheetFailed.trParams({
          'error': '$error',
        }),
      );
    } finally {
      try {
        if (shouldRestorePlayback) {
          await _seekForThumbnailCapture(backend, originalPosition);
          if (wasPlaying) {
            await _resumeAfterThumbnailCapture(backend);
          }
        }
      } catch (error) {
        RpSnackbar.error(
          message: LocaleKeys.videoThumbnailRestoreFailed.trParams({
            'error': '$error',
          }),
        );
      } finally {
        try {
          if (temporaryDirectory != null) {
            await temporaryDirectory.delete(recursive: true);
          }
        } finally {
          _thumbnailSheetRunning = false;
        }
      }
    }
  }

  Future<void> _captureVideoFrameToPath(String outputPath) async {
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      final bytes = await VideoPlayer.getInstance.player.screenshot(
        format: 'image/png',
      );
      if (bytes == null || bytes.isEmpty) {
        throw StateError('The mpv backend returned no video frame.');
      }
      await File(outputPath).writeAsBytes(bytes, flush: true);
      return;
    }
    await NativePlaybackBackendController.to.captureVideoFrame(outputPath);
  }

  Future<void> _captureVideoFrameWithFormat(
    String outputPath,
    VideoFrameImageFormat format,
  ) async {
    if (format == VideoFrameImageFormat.png) {
      await _captureVideoFrameToPath(outputPath);
      return;
    }

    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'rein-player-frame-encode-',
    );
    try {
      final pngPath = path.join(temporaryDirectory.path, 'frame.png');
      await _captureVideoFrameToPath(pngPath);
      final pngBytes = await File(pngPath).readAsBytes();
      final encodedBytes = await encodeVideoFrameImage(pngBytes, format);
      await File(outputPath).writeAsBytes(encodedBytes, flush: true);
    } finally {
      await temporaryDirectory.delete(recursive: true);
    }
  }

  Future<void> _pauseForThumbnailCapture(PlaybackBackendKind backend) async {
    if (backend == PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.player.pause();
    } else {
      await NativePlaybackBackendController.to.pause();
    }
  }

  Future<void> _resumeAfterThumbnailCapture(PlaybackBackendKind backend) async {
    if (backend == PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.player.play();
    } else {
      await NativePlaybackBackendController.to.play();
    }
  }

  Future<void> _seekForThumbnailCapture(
    PlaybackBackendKind backend,
    Duration position,
  ) async {
    if (backend == PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.player.seek(position);
    } else {
      await NativePlaybackBackendController.to.seek(
        position.inMilliseconds / 1000,
      );
    }
  }

  String _timestampSuffix() => DateTime.now()
      .toIso8601String()
      .replaceAll(':', '-')
      .replaceAll('.', '-');

  Future<void> captureArea1() {
    final settings = SettingsController.to.settings;
    return _capture(
      x: settings.captureArea1X,
      y: settings.captureArea1Y,
      width: settings.captureArea1Width,
      height: settings.captureArea1Height,
      areaNumber: 1,
    );
  }

  Future<void> captureArea2() {
    final settings = SettingsController.to.settings;
    return _capture(
      x: settings.captureArea2X,
      y: settings.captureArea2Y,
      width: settings.captureArea2Width,
      height: settings.captureArea2Height,
      areaNumber: 2,
    );
  }

  Future<void> setCapturePipPrimaryArea(int areaNumber) async {
    if (!Platform.isLinux) {
      RpSnackbar.error(message: LocaleKeys.capturePipUnsupported.tr);
      return;
    }
    if (areaNumber != 1 && areaNumber != 2) {
      RpSnackbar.error(message: LocaleKeys.capturePipConfigureAreas.tr);
      return;
    }

    await SettingsController.to.updateCapturePipPrimaryArea(areaNumber);
    RpSnackbar.success(
      message: LocaleKeys.capturePipPrimaryAreaSelected.trParams({
        'area': '$areaNumber',
      }),
    );
  }

  Future<void> capturePip() async {
    final settings = SettingsController.to.settings;
    if (!settings.capturePipEnabled) {
      RpSnackbar.error(message: LocaleKeys.capturePipDisabled.tr);
      return;
    }

    final selectedPrimary = settings.capturePipPrimaryArea;
    final primary = _captureRegion(settings, selectedPrimary);
    final secondary = _captureRegion(settings, selectedPrimary == 1 ? 2 : 1);
    if (primary.width <= 0 ||
        primary.height <= 0 ||
        secondary.width <= 0 ||
        secondary.height <= 0) {
      RpSnackbar.error(message: LocaleKeys.capturePipConfigureAreas.tr);
      return;
    }

    try {
      final screenshotBytes = await _captureScreenshotBytes();
      final pipBytes = await composePictureInPicturePng(
        screenshotBytes: screenshotBytes,
        primaryRegion: primary,
        secondaryRegion: secondary,
        sizePercent: settings.capturePipSizePercent,
        horizontalPosition: settings.capturePipHorizontalPosition,
        verticalPosition: settings.capturePipVerticalPosition,
      );
      final outputDirectory = await _outputDirectory();
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .replaceAll('.', '-');
      final outputPath = path.join(
        outputDirectory.path,
        'rein-player-pip-area-$selectedPrimary-$timestamp.png',
      );
      await File(outputPath).writeAsBytes(pipBytes, flush: true);
      RpSnackbar.success(
        message: LocaleKeys.capturePipSaved.trParams({'path': outputPath}),
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.capturePipFailed.trParams({'error': '$error'}),
      );
    }
  }

  Future<void> selectCaptureArea(
    int areaNumber, {
    bool closeSettingsModal = false,
  }) async {
    if (!Platform.isLinux || (areaNumber != 1 && areaNumber != 2)) {
      RpSnackbar.error(message: LocaleKeys.captureAreaSelectionUnsupported.tr);
      return;
    }

    if (Get.context == null) {
      RpSnackbar.error(
        message: LocaleKeys.captureAreaSelectionFailed.trParams({
          'error': 'Could not open the screen area selector.',
        }),
      );
      return;
    }

    if (closeSettingsModal) Get.back();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    try {
      final screenshotBytes = await _captureScreenshotBytes();
      final region = await Get.dialog<CaptureRegion>(
        CaptureAreaSelectionDialog(screenshotBytes: screenshotBytes),
        barrierDismissible: false,
      );
      if (region == null) return;

      final settings = SettingsController.to.settings;
      await SettingsController.to.updateCaptureSettings(
        area1X: areaNumber == 1 ? region.x : settings.captureArea1X,
        area1Y: areaNumber == 1 ? region.y : settings.captureArea1Y,
        area1Width: areaNumber == 1 ? region.width : settings.captureArea1Width,
        area1Height: areaNumber == 1
            ? region.height
            : settings.captureArea1Height,
        area2X: areaNumber == 2 ? region.x : settings.captureArea2X,
        area2Y: areaNumber == 2 ? region.y : settings.captureArea2Y,
        area2Width: areaNumber == 2 ? region.width : settings.captureArea2Width,
        area2Height: areaNumber == 2
            ? region.height
            : settings.captureArea2Height,
        outputDirectory: settings.captureOutputDirectory,
        pipEnabled: settings.capturePipEnabled,
        pipPrimaryArea: settings.capturePipPrimaryArea,
        pipSizePercent: settings.capturePipSizePercent,
        pipHorizontalPosition: settings.capturePipHorizontalPosition,
        pipVerticalPosition: settings.capturePipVerticalPosition,
      );
      RpSnackbar.success(
        message: LocaleKeys.captureAreaSaved.trParams({
          'area': '$areaNumber',
          'width': '${region.width}',
          'height': '${region.height}',
        }),
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.captureAreaSelectionFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Future<void> _capture({
    int? x,
    int? y,
    int? width,
    int? height,
    int? areaNumber,
  }) async {
    if (!Platform.isLinux) {
      RpSnackbar.error(
        message: 'Desktop screen capture is available on Linux only.',
      );
      return;
    }
    if (areaNumber != null &&
        (width == null ||
            height == null ||
            width <= 0 ||
            height <= 0 ||
            x == null ||
            y == null)) {
      RpSnackbar.error(
        message:
            'Configure a positive width and height for capture area '
            '$areaNumber first.',
      );
      return;
    }

    try {
      final outputDirectory = await _outputDirectory();
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .replaceAll('.', '-');
      final suffix = areaNumber == null ? 'fullscreen' : 'area-$areaNumber';
      final outputPath = path.join(
        outputDirectory.path,
        'rein-player-$suffix-$timestamp.png',
      );
      final savedPath = await _channel.invokeMethod<String>('captureScreen', {
        'outputPath': outputPath,
        'x': x ?? 0,
        'y': y ?? 0,
        'width': width ?? 0,
        'height': height ?? 0,
      });
      if (savedPath == null || savedPath.isEmpty) {
        throw StateError('The screen capture backend returned no file path.');
      }
      RpSnackbar.success(message: 'Screenshot saved to $savedPath');
    } catch (error) {
      RpSnackbar.error(message: 'Screen capture failed: $error');
    }
  }

  Future<Directory> _outputDirectory() async {
    final configured = SettingsController.to.settings.captureOutputDirectory;
    final home = Platform.environment['HOME'];
    final outputPath = configured.isNotEmpty
        ? configured
        : path.join(home ?? Directory.current.path, 'Pictures', 'ReinPlayer');
    final directory = Directory(outputPath);
    await directory.create(recursive: true);
    return directory;
  }

  Future<Uint8List> _captureScreenshotBytes() async {
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'rein-player-capture-',
    );
    try {
      final outputPath = path.join(temporaryDirectory.path, 'screen.png');
      final savedPath = await _channel.invokeMethod<String>('captureScreen', {
        'outputPath': outputPath,
        'x': 0,
        'y': 0,
        'width': 0,
        'height': 0,
      });
      if (savedPath == null || savedPath.isEmpty) {
        throw StateError('The screen capture backend returned no file path.');
      }
      return await File(savedPath).readAsBytes();
    } finally {
      await temporaryDirectory.delete(recursive: true);
    }
  }

  CaptureRegion _captureRegion(Settings settings, int areaNumber) {
    return areaNumber == 1
        ? CaptureRegion(
            x: settings.captureArea1X,
            y: settings.captureArea1Y,
            width: settings.captureArea1Width,
            height: settings.captureArea1Height,
          )
        : CaptureRegion(
            x: settings.captureArea2X,
            y: settings.captureArea2Y,
            width: settings.captureArea2Width,
            height: settings.captureArea2Height,
          );
  }
}
