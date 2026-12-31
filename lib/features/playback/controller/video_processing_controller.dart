import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum VideoColorControl { brightness, contrast, saturation, hue }

class VideoProcessingController extends GetxController {
  static VideoProcessingController get to => Get.find();

  final brightness = 0.0.obs;
  final contrast = 0.0.obs;
  final saturation = 0.0.obs;
  final hue = 0.0.obs;
  final colorControlsEnabled = true.obs;
  final videoTransform = VideoTransform.identity.obs;
  final videoCropAspect = VideoCropAspect.original.obs;
  final videoCropLeft = 0.obs;
  final videoCropRight = 0.obs;
  final videoCropTop = 0.obs;
  final videoCropBottom = 0.obs;
  final videoBottomMarginPercent = 0.obs;
  final videoBottomMarginSubtitleOnly = false.obs;
  final videoDisplayScalingQuality =
      VideoDisplayScalingQuality.backendDefault.obs;
  final videoResizeCondition = VideoResizeCondition.never.obs;
  final videoResizeWidth = Settings.defaultVideoResizeWidth.obs;
  final videoResizeHeight = Settings.defaultVideoResizeHeight.obs;
  final videoResizer = VideoResizer.backendDefault.obs;
  final videoPanScanZoom = Settings.defaultVideoPanScanZoom.obs;
  final videoPanScanX = Settings.defaultVideoPanScanOffset.obs;
  final videoPanScanY = Settings.defaultVideoPanScanOffset.obs;
  final deinterlaceEnabled = false.obs;
  final gamma = 1.0.obs;
  final effectSigma = 0.0.obs;
  final stereoLayout = VideoStereoLayout.disabled.obs;
  final stereoEye = VideoStereoEye.left.obs;
  final mpvStereoOutput = MpvStereoOutput.mono.obs;
  final stereoSwapEyes = false.obs;
  final video360Enabled = false.obs;
  final video360AutoDetect = false.obs;
  final video360Projection = Video360Projection.equirectangular.obs;
  final video360Yaw = 0.obs;
  final video360Pitch = 0.obs;
  final videoHdrToneMappingEnabled = false.obs;
  final videoHdrToneMappingAutoDetect = false.obs;
  final mpvHdr10PlusToneMappingEnabled = false.obs;
  final mpvYcgcoConversionEnabled = false.obs;
  final videoSdrLuminanceNits = Settings.defaultVideoSdrLuminanceNits.obs;
  final mpvVideoEffect = MpvVideoEffect.none.obs;
  final mpvVideoEffectStack = <MpvVideoEffect>[].obs;
  final mpvVideoEffectStrengthPercent =
      Settings.defaultMpvVideoEffectStrengthPercent.obs;
  final mpvVapourSynthScriptPath = ''.obs;
  final mpvIccProfilePath = ''.obs;

  Timer? _applyTimer;
  Timer? _video360DragTimer;
  StreamSubscription? _videoParamsSubscription;
  final Map<String, String> _appliedMpvFilters = {};
  Future<void> _video360FilterQueue = Future<void>.value();
  double _video360YawRemainder = 0;
  double _video360PitchRemainder = 0;
  bool _video360DragChanged = false;

  bool get isSubtitleOnlyBottomMarginActive =>
      SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv &&
      videoBottomMarginSubtitleOnly.value;

  double subtitleOnlyMarginPixels(double videoHeight) =>
      isSubtitleOnlyBottomMarginActive
          ? videoHeight * videoBottomMarginPercent.value / 100
          : 0;

  @override
  void onInit() {
    super.onInit();
    final settings = SettingsController.to.settings;
    brightness.value = settings.videoBrightness;
    contrast.value = settings.videoContrast;
    saturation.value = settings.videoSaturation;
    hue.value = settings.videoHue;
    colorControlsEnabled.value = settings.videoColorControlsEnabled;
    videoTransform.value = settings.videoTransform;
    videoCropAspect.value = settings.videoCropAspect;
    videoCropLeft.value = settings.videoCropLeft;
    videoCropRight.value = settings.videoCropRight;
    videoCropTop.value = settings.videoCropTop;
    videoCropBottom.value = settings.videoCropBottom;
    videoBottomMarginPercent.value = settings.videoBottomMarginPercent;
    videoBottomMarginSubtitleOnly.value =
        settings.videoBottomMarginSubtitleOnly;
    videoDisplayScalingQuality.value = settings.videoDisplayScalingQuality;
    videoResizeCondition.value = settings.videoResizeCondition;
    videoResizeWidth.value = settings.videoResizeWidth;
    videoResizeHeight.value = settings.videoResizeHeight;
    videoResizer.value = settings.videoResizer;
    videoPanScanZoom.value = settings.videoPanScanZoom;
    videoPanScanX.value = settings.videoPanScanX;
    videoPanScanY.value = settings.videoPanScanY;
    deinterlaceEnabled.value = settings.videoDeinterlaceEnabled;
    gamma.value = settings.videoGamma;
    effectSigma.value = settings.videoEffectSigma;
    stereoLayout.value = settings.videoStereoLayout;
    stereoEye.value = settings.videoStereoEye;
    mpvStereoOutput.value = settings.mpvStereoOutput;
    stereoSwapEyes.value = settings.videoStereoSwapEyes;
    video360Enabled.value = settings.video360Enabled;
    video360AutoDetect.value = settings.video360AutoDetect;
    video360Projection.value = settings.video360Projection;
    video360Yaw.value = settings.video360Yaw;
    video360Pitch.value = settings.video360Pitch;
    videoHdrToneMappingEnabled.value = settings.videoHdrToneMappingEnabled;
    videoHdrToneMappingAutoDetect.value =
        settings.videoHdrToneMappingAutoDetect;
    mpvHdr10PlusToneMappingEnabled.value =
        settings.mpvHdr10PlusToneMappingEnabled;
    mpvYcgcoConversionEnabled.value = settings.mpvYcgcoConversionEnabled;
    videoSdrLuminanceNits.value = settings.videoSdrLuminanceNits;
    mpvVideoEffect.value = settings.mpvVideoEffect;
    mpvVideoEffectStack.assignAll(settings.effectiveMpvVideoEffectStack);
    mpvVideoEffectStrengthPercent.value =
        settings.mpvVideoEffectStrengthPercent;
    mpvVapourSynthScriptPath.value = settings.mpvVapourSynthScriptPath;
    mpvIccProfilePath.value = settings.mpvIccProfilePath;
    if (video360AutoDetect.value) _startVideoParamsListener();
  }

  void updateValues({
    double? brightness,
    double? contrast,
    double? saturation,
    double? hue,
  }) {
    if (brightness != null) this.brightness.value = brightness;
    if (contrast != null) this.contrast.value = contrast;
    if (saturation != null) this.saturation.value = saturation;
    if (hue != null) this.hue.value = hue;
    _applyTimer?.cancel();
    _applyTimer = Timer(
      const Duration(milliseconds: 40),
      () => unawaited(applyToActiveBackend()),
    );
  }

  Future<void> save() async {
    _applyTimer?.cancel();
    final settings = SettingsController.to;
    await settings.updateVideoProcessing(
      brightness: brightness.value,
      contrast: contrast.value,
      saturation: saturation.value,
      hue: hue.value,
      colorControlsEnabled: colorControlsEnabled.value,
    );
    await applyToActiveBackend();
  }

  Future<void> adjustColor(VideoColorControl control, int amount) async {
    final currentValue = switch (control) {
      VideoColorControl.brightness => brightness.value,
      VideoColorControl.contrast => contrast.value,
      VideoColorControl.saturation => saturation.value,
      VideoColorControl.hue => hue.value,
    };
    final updatedValue = adjustedColorValue(control, currentValue, amount);

    switch (control) {
      case VideoColorControl.brightness:
        updateValues(brightness: updatedValue);
      case VideoColorControl.contrast:
        updateValues(contrast: updatedValue);
      case VideoColorControl.saturation:
        updateValues(saturation: updatedValue);
      case VideoColorControl.hue:
        updateValues(hue: updatedValue);
    }
    await save();
  }

  static double adjustedColorValue(
    VideoColorControl control,
    double currentValue,
    int amount,
  ) {
    final limit = control == VideoColorControl.hue ? 180.0 : 100.0;
    return (currentValue + amount).clamp(-limit, limit).toDouble();
  }

  static int nextVideoBottomMarginPercent(int current) {
    const values = [0, 5, 10, 15, 20, 25, 30];
    final index = values.indexOf(current);
    return values[(index + 1) % values.length];
  }

  Future<void> cycleVideoBottomMargin() async {
    final next = nextVideoBottomMarginPercent(
      videoBottomMarginPercent.value,
    );
    await updateVideoTransform(bottomMarginPercent: next);
    if (videoBottomMarginPercent.value == next) {
      RpSnackbar.info(
        message: LocaleKeys.menuVideoBottomMarginSelected.trParams(
          {'percent': '$next'},
        ),
      );
    }
  }

  Future<void> toggleColorControls() async {
    colorControlsEnabled.toggle();
    await save();
  }

  Future<void> updateVideoTransform({
    VideoTransform? transform,
    VideoCropAspect? cropAspect,
    int? cropLeft,
    int? cropRight,
    int? cropTop,
    int? cropBottom,
    int? bottomMarginPercent,
    bool? subtitleOnlyBottomMargin,
    bool? deinterlace,
  }) async {
    final nextTransform = transform ?? videoTransform.value;
    final nextCropAspect = cropAspect ?? videoCropAspect.value;
    final nextCropLeft = cropLeft ?? videoCropLeft.value;
    final nextCropRight = cropRight ?? videoCropRight.value;
    final nextCropTop = cropTop ?? videoCropTop.value;
    final nextCropBottom = cropBottom ?? videoCropBottom.value;
    final nextBottomMarginPercent =
        bottomMarginPercent ?? videoBottomMarginPercent.value;
    final nextSubtitleOnlyBottomMargin =
        subtitleOnlyBottomMargin ?? videoBottomMarginSubtitleOnly.value;
    final nextDeinterlace = deinterlace ?? deinterlaceEnabled.value;
    final margins = [
      nextCropLeft,
      nextCropRight,
      nextCropTop,
      nextCropBottom,
    ];
    if (margins.any((margin) => margin < 0 || margin > 4096)) {
      RpSnackbar.error(message: LocaleKeys.menuVideoCropMarginsInvalid.tr);
      return;
    }
    if (nextBottomMarginPercent < 0 ||
        nextBottomMarginPercent > 30 ||
        nextBottomMarginPercent % 5 != 0) {
      RpSnackbar.error(message: LocaleKeys.menuVideoBottomMarginInvalid.tr);
      return;
    }
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      if (backend == PlaybackBackendKind.mpv) {
        final graph = mpvVideoGeometryFilterGraph(
          transform: nextTransform,
          cropAspect: nextCropAspect,
          cropLeft: nextCropLeft,
          cropRight: nextCropRight,
          cropTop: nextCropTop,
          cropBottom: nextCropBottom,
          bottomMarginPercent: nextBottomMarginPercent,
          subtitleOnlyBottomMargin: nextSubtitleOnlyBottomMargin,
          deinterlaceEnabled: nextDeinterlace,
        );
        await _applyMpvFilter(
          name: 'reinplayer-geometry',
          graph: graph ?? '',
          enabled: graph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoTransform(
          transform: nextTransform,
          cropAspect: nextCropAspect,
          cropLeft: nextCropLeft,
          cropRight: nextCropRight,
          cropTop: nextCropTop,
          cropBottom: nextCropBottom,
          bottomMarginPercent: nextBottomMarginPercent,
          deinterlaceEnabled: nextDeinterlace,
        );
      }
      videoTransform.value = nextTransform;
      videoCropAspect.value = nextCropAspect;
      videoCropLeft.value = nextCropLeft;
      videoCropRight.value = nextCropRight;
      videoCropTop.value = nextCropTop;
      videoCropBottom.value = nextCropBottom;
      videoBottomMarginPercent.value = nextBottomMarginPercent;
      videoBottomMarginSubtitleOnly.value = nextSubtitleOnlyBottomMargin;
      deinterlaceEnabled.value = nextDeinterlace;
      await SettingsController.to.updateVideoTransform(
        transform: nextTransform,
        cropAspect: nextCropAspect,
        cropLeft: nextCropLeft,
        cropRight: nextCropRight,
        cropTop: nextCropTop,
        cropBottom: nextCropBottom,
        bottomMarginPercent: nextBottomMarginPercent,
        subtitleOnlyBottomMargin: nextSubtitleOnlyBottomMargin,
        deinterlaceEnabled: nextDeinterlace,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video geometry: $error');
    }
  }

  Future<void> updateVideoDisplayScalingQuality(
    VideoDisplayScalingQuality quality,
  ) async {
    await SettingsController.to.updateVideoDisplayScalingQuality(quality);
    videoDisplayScalingQuality.value = quality;
  }

  Future<void> updateVideoResize({
    VideoResizeCondition? condition,
    int? width,
    int? height,
    VideoResizer? resizer,
  }) async {
    final backend = SettingsController.to.settings.playbackBackend;
    final nextCondition = condition ?? videoResizeCondition.value;
    final nextWidth = width ?? videoResizeWidth.value;
    final nextHeight = height ?? videoResizeHeight.value;
    final nextResizer = resizer ?? videoResizer.value;
    try {
      if (backend == PlaybackBackendKind.mpv) {
        final graph = mpvVideoResizeFilterGraph(
          condition: nextCondition,
          width: nextWidth,
          height: nextHeight,
          resizer: nextResizer,
        );
        await _applyMpvFilter(
          name: 'reinplayer-resize',
          graph: graph ?? '',
          enabled: graph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoResize(
          condition: nextCondition,
          width: nextWidth,
          height: nextHeight,
        );
      }
      await SettingsController.to.updateVideoResize(
        condition: nextCondition,
        width: nextWidth,
        height: nextHeight,
        resizer: nextResizer,
      );
      videoResizeCondition.value = nextCondition;
      videoResizeWidth.value = nextWidth;
      videoResizeHeight.value = nextHeight;
      videoResizer.value = nextResizer;
      if (backend == PlaybackBackendKind.vlc &&
          NativePlaybackBackendController.to.hasOpenedMedia) {
        RpSnackbar.info(
          message: LocaleKeys.menuVideoResizeAppliesNextOpen.tr,
        );
      }
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video resizing: $error');
    }
  }

  Future<void> toggleDeinterlacing() async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend != PlaybackBackendKind.mpv &&
        backend != PlaybackBackendKind.gstreamer) {
      RpSnackbar.warning(
        message: LocaleKeys.videoDeinterlaceBackendRequired.tr,
      );
      return;
    }
    await updateVideoTransform(deinterlace: !deinterlaceEnabled.value);
  }

  Future<void> updateMpvVideoPanScan({
    required double zoom,
    required double panX,
    required double panY,
  }) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(message: 'Pan & Scan currently requires mpv.');
      return;
    }
    if (!zoom.isFinite ||
        zoom < Settings.minVideoPanScanZoom ||
        zoom > Settings.maxVideoPanScanZoom ||
        !panX.isFinite ||
        panX < Settings.minVideoPanScanOffset ||
        panX > Settings.maxVideoPanScanOffset ||
        !panY.isFinite ||
        panY < Settings.minVideoPanScanOffset ||
        panY > Settings.maxVideoPanScanOffset) {
      RpSnackbar.error(
        message: 'Pan & Scan values are outside the supported range.',
      );
      return;
    }

    try {
      final player = VideoPlayer.getInstance;
      await player.setProperty('video-zoom', zoom.toStringAsFixed(2));
      await player.setProperty('video-pan-x', panX.toStringAsFixed(2));
      await player.setProperty('video-pan-y', panY.toStringAsFixed(2));
      await SettingsController.to.updateVideoPanScan(
        zoom: zoom,
        panX: panX,
        panY: panY,
      );
      videoPanScanZoom.value = zoom;
      videoPanScanX.value = panX;
      videoPanScanY.value = panY;
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply Pan & Scan: $error');
    }
  }

  static String? mpvVideoResizeFilterGraph({
    required VideoResizeCondition condition,
    required int width,
    required int height,
    required VideoResizer resizer,
  }) {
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
    if (condition == VideoResizeCondition.never) return null;

    final scaleWidth = switch (condition) {
      VideoResizeCondition.never => '',
      VideoResizeCondition.smallerThanTarget =>
        "'if(and(lt(iw,$width),lt(ih,$height)),$width,iw)'",
      VideoResizeCondition.largerThanTarget => "'if(gt(iw,$width),$width,iw)'",
      VideoResizeCondition.always => '$width',
    };
    final scaleHeight = switch (condition) {
      VideoResizeCondition.never => '',
      VideoResizeCondition.smallerThanTarget =>
        "'if(and(lt(iw,$width),lt(ih,$height)),$height,ih)'",
      VideoResizeCondition.largerThanTarget =>
        "'if(gt(ih,$height),$height,ih)'",
      VideoResizeCondition.always => '$height',
    };
    final flags = switch (resizer) {
      VideoResizer.backendDefault => null,
      VideoResizer.fastBilinear => 'fast_bilinear',
      VideoResizer.bilinear => 'bilinear',
      VideoResizer.bicubic => 'bicubic',
      VideoResizer.gauss => 'gauss',
      VideoResizer.lanczos => 'lanczos',
      VideoResizer.spline => 'spline',
    };
    return 'lavfi=[scale=w=$scaleWidth:h=$scaleHeight:'
        'force_original_aspect_ratio=decrease:force_divisible_by=2'
        '${flags == null ? '' : ':flags=$flags'}]';
  }

  static FilterQuality displayFilterQuality(
    VideoDisplayScalingQuality quality, {
    required bool nativeTexture,
  }) =>
      switch (quality) {
        VideoDisplayScalingQuality.backendDefault =>
          nativeTexture ? FilterQuality.medium : FilterQuality.low,
        VideoDisplayScalingQuality.nearest => FilterQuality.none,
        VideoDisplayScalingQuality.low => FilterQuality.low,
        VideoDisplayScalingQuality.medium => FilterQuality.medium,
        VideoDisplayScalingQuality.high => FilterQuality.high,
      };

  Future<void> updateGamma(double value) async {
    try {
      await NativePlaybackBackendController.to.setVideoEffects(
        gamma: value,
        sigma: effectSigma.value,
      );
      gamma.value = value;
      await SettingsController.to.updateVideoEffects(
        gamma: value,
        sigma: effectSigma.value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply gamma correction: $error');
    }
  }

  Future<void> updateEffectSigma(double value) async {
    try {
      await NativePlaybackBackendController.to.setVideoEffects(
        gamma: gamma.value,
        sigma: value,
      );
      effectSigma.value = value;
      await SettingsController.to.updateVideoEffects(
        gamma: gamma.value,
        sigma: value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video effect: $error');
    }
  }

  Future<void> updateVideoStereoMode({
    VideoStereoLayout? layout,
    VideoStereoEye? eye,
    MpvStereoOutput? output,
    bool? swapEyes,
  }) async {
    final nextLayout = layout ?? stereoLayout.value;
    final nextEye = eye ?? stereoEye.value;
    final nextSwapEyes = swapEyes ?? stereoSwapEyes.value;
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      final nextOutput = output ?? mpvStereoOutput.value;
      if (backend == PlaybackBackendKind.mpv) {
        final graph = mpvStereoFilterGraph(
          layout: nextLayout,
          eye: nextEye,
          output: nextOutput,
          swapEyes: nextSwapEyes,
          stereoIn: VideoPlayer.getInstance.player.state.videoParams.stereoIn,
        );
        await _applyMpvFilter(
          name: 'reinplayer-stereo',
          graph: graph ?? '',
          enabled: graph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoStereoMode(
          layout: nextLayout,
          eye: nextEye,
        );
      }
      stereoLayout.value = nextLayout;
      stereoEye.value = nextEye;
      mpvStereoOutput.value = nextOutput;
      stereoSwapEyes.value = nextSwapEyes;
      await SettingsController.to.updateVideoStereoMode(
        layout: nextLayout,
        eye: nextEye,
        mpvOutput: nextOutput,
        swapEyes: nextSwapEyes,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply stereo video mode: $error');
    }
  }

  static String? mpvStereoFilterGraph({
    required VideoStereoLayout layout,
    required VideoStereoEye eye,
    required MpvStereoOutput output,
    bool swapEyes = false,
    String? stereoIn,
  }) {
    if (layout == VideoStereoLayout.disabled) return null;
    final normalizedStereoIn = stereoIn?.toLowerCase().trim();
    var input = switch (layout) {
      VideoStereoLayout.disabled => '',
      VideoStereoLayout.sideBySide => switch (normalizedStereoIn) {
          'sbs2l' => 'sbs2l',
          'sbs2r' => 'sbs2r',
          _ => 'sbs2l',
        },
      VideoStereoLayout.topBottom => switch (normalizedStereoIn) {
          'ab2l' => 'ab2l',
          'ab2r' => 'ab2r',
          'tb2l' => 'tb2l',
          'tb2r' => 'tb2r',
          _ => 'tb2l',
        },
    };
    if (swapEyes) {
      input = switch (input) {
        'sbs2l' => 'sbs2r',
        'sbs2r' => 'sbs2l',
        'ab2l' => 'ab2r',
        'ab2r' => 'ab2l',
        'tb2l' => 'tb2r',
        'tb2r' => 'tb2l',
        _ => input,
      };
    }
    final outputFormat = switch (output) {
      MpvStereoOutput.mono => eye == VideoStereoEye.left ? 'ml' : 'mr',
      MpvStereoOutput.sideBySide => 'sbsl',
      MpvStereoOutput.topBottom => 'abl',
      MpvStereoOutput.redCyanAnaglyph => 'arcd',
      MpvStereoOutput.redCyanGray => 'arcg',
      MpvStereoOutput.redCyanHalfColor => 'arch',
      MpvStereoOutput.redCyanColor => 'arcc',
      MpvStereoOutput.greenMagentaGray => 'agmg',
      MpvStereoOutput.greenMagentaHalfColor => 'agmh',
      MpvStereoOutput.greenMagentaColor => 'agmc',
      MpvStereoOutput.greenMagentaDubois => 'agmd',
      MpvStereoOutput.yellowBlueGray => 'aybg',
      MpvStereoOutput.yellowBlueHalfColor => 'aybh',
      MpvStereoOutput.yellowBlueColor => 'aybc',
      MpvStereoOutput.yellowBlueDubois => 'aybd',
      MpvStereoOutput.redGreenGray => 'argg',
      MpvStereoOutput.rowInterleaved => 'irl',
      MpvStereoOutput.columnInterleaved => 'icl',
      MpvStereoOutput.checkerboard => 'chl',
    };
    return 'lavfi=[stereo3d=in=$input:out=$outputFormat]';
  }

  Future<void> updateVideo360({
    bool? enabled,
    Video360Projection? projection,
    int? yaw,
    int? pitch,
  }) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: '360-degree projection currently requires the mpv backend.',
      );
      return;
    }
    final nextEnabled = enabled ?? video360Enabled.value;
    final nextProjection = projection ?? video360Projection.value;
    final nextYaw = _wrap360Yaw(yaw ?? video360Yaw.value);
    final nextPitch = (pitch ?? video360Pitch.value).clamp(-90, 90).toInt();
    try {
      await _applyVideo360Filter(
        enabled: nextEnabled,
        projection: nextProjection,
        yaw: nextYaw,
        pitch: nextPitch,
      );
      video360Enabled.value = nextEnabled;
      video360Projection.value = nextProjection;
      video360Yaw.value = nextYaw;
      video360Pitch.value = nextPitch;
      await SettingsController.to.updateVideo360(
        enabled: nextEnabled,
        projection: nextProjection,
        yaw: nextYaw,
        pitch: nextPitch,
      );
    } catch (error) {
      RpSnackbar.error(
          message: 'Could not apply 360-degree projection: $error');
    }
  }

  static Video360Projection? detectVideo360Projection({
    required int? width,
    required int? height,
  }) {
    if (width == null || height == null || width < 2560 || height < 650) {
      return null;
    }
    final aspect = width / height;
    if (width >= 4096 && (aspect - 6).abs() <= 0.1) {
      return Video360Projection.cubeMap6x1;
    }
    if ((aspect - 2).abs() <= 0.03) {
      return Video360Projection.equirectangular;
    }
    if ((aspect - 1.5).abs() <= 0.03) {
      return Video360Projection.cubeMap3x2;
    }
    return null;
  }

  static VideoStereoLayout? detectVideoStereoLayout({String? stereoIn}) =>
      switch (stereoIn?.toLowerCase().trim()) {
        'sbs2l' || 'sbs2r' => VideoStereoLayout.sideBySide,
        'ab2l' || 'ab2r' => VideoStereoLayout.topBottom,
        _ => null,
      };

  Future<void> detectVideoStereoLayoutFromMetadata() async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.videoStereoMetadataMpvOnly.tr,
      );
      return;
    }
    final stereoIn = VideoPlayer.getInstance.player.state.videoParams.stereoIn;
    final layout = detectVideoStereoLayout(stereoIn: stereoIn);
    if (layout == null) {
      RpSnackbar.error(
        message: LocaleKeys.videoStereoMetadataUnavailable.tr,
      );
      return;
    }
    await updateVideoStereoMode(layout: layout);
  }

  Future<void> setVideo360AutoDetect(bool enabled) async {
    video360AutoDetect.value = enabled;
    await SettingsController.to.updateVideo360AutoDetect(enabled);
    if (enabled) {
      _startVideoParamsListener();
      final params = VideoPlayer.getInstance.player.state.videoParams;
      _applyDetectedVideo360(params.w, params.h);
    } else if (!mpvVideoEffectStack.contains(MpvVideoEffect.frameDoubler) &&
        !videoHdrToneMappingAutoDetect.value &&
        !mpvYcgcoConversionEnabled.value) {
      await _videoParamsSubscription?.cancel();
      _videoParamsSubscription = null;
    }
  }

  void _startVideoParamsListener() {
    if (_videoParamsSubscription != null) return;
    _videoParamsSubscription =
        VideoPlayer.getInstance.player.stream.videoParams.listen((params) {
      if (video360AutoDetect.value) {
        _applyDetectedVideo360(params.w, params.h);
      }
      if (mpvVideoEffectStack.contains(MpvVideoEffect.frameDoubler)) {
        unawaited(_applyMpvVideoEffectStack());
      }
      if (videoHdrToneMappingAutoDetect.value) {
        unawaited(_refreshMpvHdrToneMapping());
      }
      if (mpvYcgcoConversionEnabled.value) {
        unawaited(_refreshMpvYcgcoConversion());
      }
    });
  }

  void _applyDetectedVideo360(int? width, int? height) {
    if (!video360AutoDetect.value || width == null || height == null) return;
    final detected = detectVideo360Projection(width: width, height: height);
    if (detected == null) {
      if (video360Enabled.value) {
        unawaited(updateVideo360(enabled: false));
      }
      return;
    }
    if (!video360Enabled.value || video360Projection.value != detected) {
      unawaited(updateVideo360(enabled: true, projection: detected));
    }
  }

  static int _wrap360Yaw(int yaw) => (yaw + 180 + 360) % 360 - 180;

  static ({int yaw, int pitch}) adjustedVideo360Angles({
    required int yaw,
    required int pitch,
    required int yawDelta,
    required int pitchDelta,
  }) =>
      (
        yaw: _wrap360Yaw(yaw + yawDelta),
        pitch: (pitch + pitchDelta).clamp(-90, 90).toInt(),
      );

  void updateVideo360FromPointer({
    required double deltaX,
    required double deltaY,
  }) {
    if (!video360Enabled.value ||
        SettingsController.to.settings.playbackBackend !=
            PlaybackBackendKind.mpv) {
      return;
    }

    _video360YawRemainder += deltaX * 0.25;
    _video360PitchRemainder -= deltaY * 0.25;
    final yawDelta = _video360YawRemainder.truncate();
    final pitchDelta = _video360PitchRemainder.truncate();
    _video360YawRemainder -= yawDelta;
    _video360PitchRemainder -= pitchDelta;
    if (yawDelta == 0 && pitchDelta == 0) return;

    final angles = adjustedVideo360Angles(
      yaw: video360Yaw.value,
      pitch: video360Pitch.value,
      yawDelta: yawDelta,
      pitchDelta: pitchDelta,
    );
    video360Yaw.value = angles.yaw;
    video360Pitch.value = angles.pitch;
    _video360DragChanged = true;
    _video360DragTimer ??= Timer.periodic(
      const Duration(milliseconds: 40),
      (_) => _queueVideo360Filter(),
    );
  }

  void _queueVideo360Filter() {
    final yaw = video360Yaw.value;
    final pitch = video360Pitch.value;
    _video360FilterQueue = _video360FilterQueue
        .then(
      (_) => _applyVideo360Filter(
        enabled: true,
        projection: video360Projection.value,
        yaw: yaw,
        pitch: pitch,
      ),
    )
        .catchError((Object error) {
      RpSnackbar.error(message: 'Could not update 360-degree view: $error');
    });
  }

  Future<void> finishVideo360PointerPan() async {
    _video360DragTimer?.cancel();
    _video360DragTimer = null;
    if (!_video360DragChanged) return;
    _video360DragChanged = false;
    _video360YawRemainder = 0;
    _video360PitchRemainder = 0;
    try {
      await _video360FilterQueue;
      await _applyVideo360Filter(
        enabled: video360Enabled.value,
        projection: video360Projection.value,
        yaw: video360Yaw.value,
        pitch: video360Pitch.value,
      );
      final stereoGraph = mpvStereoFilterGraph(
        layout: stereoLayout.value,
        eye: stereoEye.value,
        output: mpvStereoOutput.value,
        swapEyes: stereoSwapEyes.value,
        stereoIn: VideoPlayer.getInstance.player.state.videoParams.stereoIn,
      );
      await _applyMpvFilter(
        name: 'reinplayer-stereo',
        graph: stereoGraph ?? '',
        enabled: stereoGraph != null,
      );
      await SettingsController.to.updateVideo360(
        enabled: video360Enabled.value,
        projection: video360Projection.value,
        yaw: video360Yaw.value,
        pitch: video360Pitch.value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not save 360-degree view: $error');
    }
  }

  static String video360FilterGraph({
    required Video360Projection projection,
    required int yaw,
    required int pitch,
  }) {
    final inputProjection = switch (projection) {
      Video360Projection.equirectangular => 'equirect',
      Video360Projection.cubeMap3x2 => 'c3x2',
      Video360Projection.cubeMap6x1 => 'c6x1',
      Video360Projection.equiAngularCubeMap => 'eac',
      Video360Projection.dualFisheye => 'dfisheye',
    };
    return 'lavfi=[v360=input=$inputProjection:output=flat:yaw=$yaw:'
        'pitch=$pitch:h_fov=90:v_fov=90]';
  }

  static const hdrToneMappingFilterGraph =
      'lavfi=[zscale=transfer=linear:npl=100,format=gbrpf32le,'
      'tonemap=tonemap=hable:desat=0,'
      'zscale=transfer=bt709:matrix=bt709:primaries=bt709:range=limited,'
      'format=yuv420p]';

  static String hdrToneMappingFilterGraphForNits(int luminanceNits) {
    if (luminanceNits < Settings.minVideoSdrLuminanceNits ||
        luminanceNits > Settings.maxVideoSdrLuminanceNits) {
      throw RangeError.range(
        luminanceNits,
        Settings.minVideoSdrLuminanceNits,
        Settings.maxVideoSdrLuminanceNits,
        'luminanceNits',
      );
    }
    return hdrToneMappingFilterGraph.replaceFirst(
        'npl=100', 'npl=$luminanceNits');
  }

  static const hdr10PlusToneMappingFilterGraph =
      'lavfi=[libplacebo=colorspace=bt709:range=limited:'
      'color_primaries=bt709:color_trc=bt709:'
      'tonemapping=st2094-40:peak_detect=1]';

  static String? mpvYcgcoFilterGraph({
    required String? colorMatrix,
    required String? primaries,
    required String? transfer,
    required String? colorLevels,
  }) {
    final normalizedPrimaries = switch (primaries?.toLowerCase().trim()) {
      'bt.709' || 'bt709' => 'bt709',
      'bt.2020' || 'bt2020' => 'bt2020',
      'bt.470bg' || 'bt.601-625' => 'bt470bg',
      'bt.470m' => 'bt470m',
      'smpte-170m' || 'bt.601-525' => 'smpte170m',
      'smpte-240m' => 'smpte240m',
      _ => null,
    };
    final normalizedTransfer = switch (transfer?.toLowerCase().trim()) {
      'bt.709' || 'bt709' || 'bt.1886' => 'bt709',
      'bt.2020-10' => 'bt2020-10',
      'bt.2020-12' => 'bt2020-12',
      'smpte-2084' || 'pq' => 'smpte2084',
      'arib-std-b67' || 'hlg' => 'arib-std-b67',
      'gamma2.2' || 'gamma22' => 'gamma22',
      'gamma2.8' || 'gamma28' => 'gamma28',
      'smpte-170m' => 'smpte170m',
      'smpte-240m' => 'smpte240m',
      _ => null,
    };
    final normalizedLevels = switch (colorLevels?.toLowerCase().trim()) {
      'tv' || 'limited' => 'tv',
      'pc' || 'full' => 'pc',
      _ => null,
    };
    final normalizedMatrix = switch (colorMatrix?.toLowerCase().trim()) {
      'bt.709' || 'bt709' => 'bt709',
      'bt.2020-ncl' || 'bt2020nc' => 'bt2020nc',
      'bt.470bg' => 'bt470bg',
      'smpte-170m' => 'smpte170m',
      'smpte-240m' => 'smpte240m',
      'ycgco' => 'ycgco',
      'bt.601' when normalizedPrimaries == 'bt470bg' => 'bt470bg',
      'bt.601' when normalizedPrimaries == 'smpte170m' => 'smpte170m',
      _ => null,
    };
    if (normalizedMatrix == null ||
        normalizedPrimaries == null ||
        normalizedTransfer == null ||
        normalizedLevels == null) {
      return null;
    }
    return 'lavfi=[colorspace=iall=$normalizedMatrix:'
        'iprimaries=$normalizedPrimaries:itrc=$normalizedTransfer:'
        'irange=$normalizedLevels:space=ycgco:'
        'primaries=$normalizedPrimaries:trc=$normalizedTransfer:'
        'range=$normalizedLevels]';
  }

  Future<void> _applyMpvYcgcoConversion() async {
    if (VideoPlayer.getInstance.player.state.playlist.medias.isEmpty) return;
    final params = VideoPlayer.getInstance.player.state.videoParams;
    final graph = mpvYcgcoFilterGraph(
      colorMatrix: params.colormatrix,
      primaries: params.primaries,
      transfer: params.gamma,
      colorLevels: params.colorlevels,
    );
    if (graph == null) {
      throw StateError(LocaleKeys.menuMpvYcgcoMetadataUnavailable.tr);
    }
    await _applyMpvFilter(
      name: 'reinplayer-ycgco',
      graph: graph,
      enabled: true,
    );
  }

  Future<void> _refreshMpvYcgcoConversion() async {
    try {
      await _applyMpvYcgcoConversion();
    } catch (error) {
      try {
        await _applyMpvFilter(
          name: 'reinplayer-ycgco',
          graph: '',
          enabled: false,
        );
      } catch (cleanupError) {
        RpSnackbar.error(
          message: '${LocaleKeys.menuMpvYcgcoFailed.tr}: $error '
              '(${LocaleKeys.menuMpvYcgcoFailed.tr}: $cleanupError)',
        );
        return;
      }
      RpSnackbar.error(
        message: '${LocaleKeys.menuMpvYcgcoFailed.tr}: $error',
      );
    }
  }

  Future<void> updateMpvYcgcoConversion(bool enabled) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(message: LocaleKeys.menuMpvVideoProcessingMpvOnly.tr);
      return;
    }
    try {
      if (enabled) {
        await _applyMpvYcgcoConversion();
        _startVideoParamsListener();
      } else {
        await _applyMpvFilter(
          name: 'reinplayer-ycgco',
          graph: '',
          enabled: false,
        );
      }
      mpvYcgcoConversionEnabled.value = enabled;
      await SettingsController.to.updateMpvVideoProcessing(
        hdrToneMappingEnabled: videoHdrToneMappingEnabled.value,
        hdrToneMappingAutoDetectEnabled: videoHdrToneMappingAutoDetect.value,
        hdr10PlusToneMappingEnabled: mpvHdr10PlusToneMappingEnabled.value,
        ycgcoConversionEnabled: mpvYcgcoConversionEnabled.value,
        effect: mpvVideoEffect.value,
        effectStack: mpvVideoEffectStack.toList(),
        effectStrengthPercent: mpvVideoEffectStrengthPercent.value,
        sdrLuminanceNits: videoSdrLuminanceNits.value,
      );
      if (!enabled &&
          !video360AutoDetect.value &&
          !videoHdrToneMappingAutoDetect.value &&
          !mpvYcgcoConversionEnabled.value &&
          !mpvVideoEffectStack.contains(MpvVideoEffect.frameDoubler)) {
        await _videoParamsSubscription?.cancel();
        _videoParamsSubscription = null;
      }
    } catch (error) {
      RpSnackbar.error(
        message: '${LocaleKeys.menuMpvYcgcoFailed.tr}: $error',
      );
    }
  }

  static List<MpvVideoEffect> normalizeMpvVideoEffectStack(
    Iterable<MpvVideoEffect> effects,
  ) {
    final normalized = <MpvVideoEffect>[];
    for (final effect in effects) {
      if (effect != MpvVideoEffect.none && !normalized.contains(effect)) {
        normalized.add(effect);
      }
    }
    return normalized;
  }

  static double? parseMpvSourceFrameRate(String value) {
    final frameRate = double.tryParse(value);
    if (frameRate == null ||
        !frameRate.isFinite ||
        frameRate <= 0 ||
        frameRate > 60) {
      return null;
    }
    return frameRate;
  }

  static String? mpvVideoEffectFilterGraph(
    MpvVideoEffect effect, {
    double? sourceFrameRate,
  }) {
    return mpvVideoEffectStackFilterGraph(
      effect == MpvVideoEffect.none ? const [] : [effect],
      sourceFrameRate: sourceFrameRate,
    );
  }

  static String? mpvVideoEffectStackFilterGraph(
    Iterable<MpvVideoEffect> effects, {
    double? sourceFrameRate,
    int strengthPercent = Settings.defaultMpvVideoEffectStrengthPercent,
  }) {
    if (strengthPercent < Settings.minMpvVideoEffectStrengthPercent ||
        strengthPercent > Settings.maxMpvVideoEffectStrengthPercent) {
      throw RangeError.range(
        strengthPercent,
        Settings.minMpvVideoEffectStrengthPercent,
        Settings.maxMpvVideoEffectStrengthPercent,
        'strengthPercent',
      );
    }
    final strength = strengthPercent / 100;
    final filters = <String>[];
    for (final effect in normalizeMpvVideoEffectStack(effects)) {
      final filter = switch (effect) {
        MpvVideoEffect.none => null,
        MpvVideoEffect.grayscale => 'hue=s=0',
        MpvVideoEffect.invert => 'negate',
        MpvVideoEffect.sharpen => strength == 0
            ? null
            : 'unsharp=5:5:${_formatVideoFilterValue(0.8 * strength)}:'
                '5:5:0',
        MpvVideoEffect.contrastAdaptiveSharpen => strength == 0
            ? null
            : 'cas=${_formatVideoFilterValue(
                (0.8 * strength).clamp(0, 1).toDouble(),
              )}',
        MpvVideoEffect.denoise => strength == 0
            ? null
            : 'hqdn3d=${_formatVideoFilterValue(2 * strength)}:'
                '${_formatVideoFilterValue(1.5 * strength)}:'
                '${_formatVideoFilterValue(3 * strength)}:'
                '${_formatVideoFilterValue(3 * strength)}',
        MpvVideoEffect.deblock => strength == 0
            ? null
            : 'deblock=filter=${strengthPercent < 100 ? 'weak' : 'strong'}:'
                'block=8'
                '${strength == 1 ? '' : ':alpha=${_formatVideoFilterValue(0.098 * strength)}'
                    ':beta=${_formatVideoFilterValue(0.05 * strength)}'
                    ':gamma=${_formatVideoFilterValue(0.05 * strength)}'
                    ':delta=${_formatVideoFilterValue(0.05 * strength)}'}',
        MpvVideoEffect.deband => strength == 0
            ? null
            : 'deband=1thr=${_formatVideoFilterValue(0.02 * strength)}:'
                '2thr=${_formatVideoFilterValue(0.02 * strength)}:'
                '3thr=${_formatVideoFilterValue(0.02 * strength)}:'
                'range=16:blur=1',
        MpvVideoEffect.soften => strength == 0
            ? null
            : 'gblur=sigma=${_formatVideoFilterValue(1.5 * strength)}',
        MpvVideoEffect.autoLevels =>
          'normalize=blackpt=black:whitept=white:smoothing=10',
        MpvVideoEffect.frameDoubler => _mpvFrameDoublerFilter(sourceFrameRate),
      };
      if (filter != null) filters.add(filter);
    }
    return filters.isEmpty ? null : 'lavfi=[${filters.join(',')}]';
  }

  static String _formatVideoFilterValue(double value) {
    return value
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  static String _mpvFrameDoublerFilter(double? sourceFrameRate) {
    if (sourceFrameRate == null ||
        !sourceFrameRate.isFinite ||
        sourceFrameRate <= 0 ||
        sourceFrameRate > 60) {
      throw ArgumentError(
        'Frame doubling requires a valid source frame rate up to 60 fps.',
      );
    }
    final outputFrameRate = (sourceFrameRate * 2)
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return 'minterpolate=fps=$outputFrameRate:mi_mode=mci';
  }

  static String? mpvVideoGeometryFilterGraph({
    required VideoTransform transform,
    required VideoCropAspect cropAspect,
    required int cropLeft,
    required int cropRight,
    required int cropTop,
    required int cropBottom,
    int bottomMarginPercent = 0,
    bool subtitleOnlyBottomMargin = false,
    required bool deinterlaceEnabled,
  }) {
    final filters = <String>[
      switch (transform) {
        VideoTransform.identity => '',
        VideoTransform.rotate90 => 'transpose=clock',
        VideoTransform.rotate180 => 'hflip,vflip',
        VideoTransform.rotate270 => 'transpose=cclock',
        VideoTransform.flipHorizontal => 'hflip',
        VideoTransform.flipVertical => 'vflip',
        VideoTransform.transpose => 'transpose=clock_flip',
        VideoTransform.transverse => 'transpose=cclock_flip',
      },
    ];
    final aspect = switch (cropAspect) {
      VideoCropAspect.original => null,
      VideoCropAspect.ratio4x3 => '4/3',
      VideoCropAspect.ratio16x9 => '16/9',
      VideoCropAspect.ratio21x9 => '21/9',
      VideoCropAspect.ratio16x10 => '16/10',
      VideoCropAspect.ratio185x100 => '37/20',
      VideoCropAspect.ratio235x100 => '47/20',
      VideoCropAspect.square => '1',
    };
    final effectiveBottomMarginPercent =
        subtitleOnlyBottomMargin ? 0 : bottomMarginPercent;
    if (cropLeft > 0 ||
        cropRight > 0 ||
        cropTop > 0 ||
        cropBottom > 0 ||
        effectiveBottomMarginPercent > 0) {
      final cropHeight = effectiveBottomMarginPercent == 0
          ? "max(2,ih-$cropTop-$cropBottom)"
          : "max(2,ih-$cropTop-$cropBottom-"
              "ih*$effectiveBottomMarginPercent/100)";
      filters.add(
        "crop=w='max(2,iw-$cropLeft-$cropRight)':"
        "h='$cropHeight':"
        "x='min($cropLeft,iw-2)':y='min($cropTop,ih-2)'",
      );
    }
    if (aspect != null) {
      filters.add(
        "crop=w='min(iw,ih*$aspect)':h='min(ih,iw/($aspect))'",
      );
    }
    if (deinterlaceEnabled) filters.add('bwdif=mode=send_frame');
    filters.removeWhere((filter) => filter.isEmpty);
    return filters.isEmpty ? null : 'lavfi=[${filters.join(',')}]';
  }

  Future<void> _applyVideo360Filter({
    required bool enabled,
    required Video360Projection projection,
    required int yaw,
    required int pitch,
  }) async {
    final filterGraph = video360FilterGraph(
      projection: projection,
      yaw: yaw,
      pitch: pitch,
    );
    await _applyMpvFilter(
      name: 'reinplayer360',
      graph: filterGraph,
      enabled: enabled,
    );
  }

  Future<void> _applyMpvFilter({
    required String name,
    required String graph,
    required bool enabled,
    String filterType = 'vf',
  }) async {
    final videoPlayer = VideoPlayer.getInstance;
    final appliedGraph = _appliedMpvFilters[name];
    if (!enabled) {
      if (appliedGraph != null) {
        await videoPlayer.command([filterType, 'remove', '@$name']);
        _appliedMpvFilters.remove(name);
      }
      return;
    }
    if (videoPlayer.player.state.playlist.medias.isEmpty) return;
    if (appliedGraph == graph) return;
    if (appliedGraph != null) {
      await videoPlayer.command([filterType, 'remove', '@$name']);
      _appliedMpvFilters.remove(name);
    }
    await videoPlayer.command([filterType, 'add', '@$name:$graph']);
    _appliedMpvFilters[name] = graph;
  }

  static String mpvCustomFilterGraph(String filter) {
    final trimmed = filter.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('lavfi=[')) return trimmed;
    return 'lavfi=[$trimmed]';
  }

  Future<void> applyMpvCustomVideoFilter(
    String filter, {
    bool enabled = true,
  }) =>
      _applyMpvFilter(
        name: 'reinplayer-custom-video',
        graph: mpvCustomFilterGraph(filter),
        enabled: enabled && filter.trim().isNotEmpty,
        filterType: 'vf',
      );

  Future<void> applyMpvCustomAudioFilter(
    String filter, {
    bool enabled = true,
  }) =>
      _applyMpvFilter(
        name: 'reinplayer-custom-audio',
        graph: mpvCustomFilterGraph(filter),
        enabled: enabled && filter.trim().isNotEmpty,
        filterType: 'af',
      );

  Future<void> applyMpvAudioFilter({
    required String graph,
    required bool enabled,
  }) =>
      _applyMpvFilter(
        name: 'reinplayer-audio-equalizer',
        graph: graph,
        enabled: enabled,
        filterType: 'af',
      );

  Future<void> applyMpvAudioProcessingFilter({
    required String graph,
    required bool enabled,
  }) =>
      _applyMpvFilter(
        name: 'reinplayer-audio-processing',
        graph: graph,
        enabled: enabled,
        filterType: 'af',
      );

  static String? mpvAudioProcessingFilterGraph({
    required AudioChannelMode channelMode,
    required int leftBalancePercent,
    required int rightBalancePercent,
    required AudioOutputLayout outputLayout,
    required AudioSampleRateMode sampleRateMode,
    required bool voiceRemovalEnabled,
    required bool voiceEmphasisEnabled,
    required int pitchPercent,
  }) {
    if (leftBalancePercent < Settings.minAudioBalancePercent ||
        leftBalancePercent > Settings.maxAudioBalancePercent ||
        rightBalancePercent < Settings.minAudioBalancePercent ||
        rightBalancePercent > Settings.maxAudioBalancePercent) {
      throw RangeError('Audio balance must remain between 0 and 200 percent.');
    }
    if (pitchPercent < Settings.minAudioPitchPercent ||
        pitchPercent > Settings.maxAudioPitchPercent) {
      throw RangeError('Audio pitch must remain between 50 and 200 percent.');
    }
    final filters = <String>[];
    switch (channelMode) {
      case AudioChannelMode.left:
        filters.add('pan=stereo|c0=c0|c1=c0');
      case AudioChannelMode.right:
        filters.add('pan=stereo|c0=c1|c1=c1');
      case AudioChannelMode.swap:
        filters.add('pan=stereo|c0=c1|c1=c0');
      case AudioChannelMode.both:
        if (leftBalancePercent != 100 || rightBalancePercent != 100) {
          final left = (leftBalancePercent / 100).toStringAsFixed(2);
          final right = (rightBalancePercent / 100).toStringAsFixed(2);
          filters.add('pan=stereo|c0=$left*c0|c1=$right*c1');
        }
    }
    if (voiceRemovalEnabled) {
      filters.add('pan=stereo|c0=0.5*c0-0.5*c1|c1=0.5*c1-0.5*c0');
    }
    if (voiceEmphasisEnabled) {
      filters.add('highpass=f=300,lowpass=f=3000,volume=1.25');
    }
    final channelLayout = switch (outputLayout) {
      AudioOutputLayout.sameAsInput => null,
      AudioOutputLayout.mono => 'mono',
      AudioOutputLayout.stereo => 'stereo',
      AudioOutputLayout.quad => 'quad',
      AudioOutputLayout.surround5_1 => '5.1',
      AudioOutputLayout.surround7_1 => '7.1',
    };
    final sampleRate = switch (sampleRateMode) {
      AudioSampleRateMode.sameAsInput => null,
      AudioSampleRateMode.hz32000 => 32000,
      AudioSampleRateMode.hz44100 => 44100,
      AudioSampleRateMode.hz48000 => 48000,
      AudioSampleRateMode.hz96000 => 96000,
    };
    if (channelLayout != null || sampleRate != null) {
      final options = <String>[];
      if (channelLayout != null) options.add('channel_layouts=$channelLayout');
      if (sampleRate != null) options.add('sample_rates=$sampleRate');
      filters.add('aformat=${options.join(':')}');
    }
    if (pitchPercent != 100) {
      final factor = (pitchPercent / 100).toStringAsFixed(2);
      filters.add('rubberband=pitch=$factor:tempo=1');
    }
    return filters.isEmpty ? null : 'lavfi=[${filters.join(',')}]';
  }

  static String vapourSynthFilterGraph(String scriptPath) {
    final escapedPath = scriptPath
        .replaceAll(r'\', r'\\')
        .replaceAll(']', r'\]')
        .replaceAll(':', r'\:')
        .replaceAll(',', r'\,');
    return 'vapoursynth=file=[$escapedPath]';
  }

  Future<void> setMpvVapourSynthScript(String? scriptPath) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.menuMpvVapourSynthMpvOnly.tr,
      );
      return;
    }

    final normalizedPath = scriptPath ?? '';
    if (normalizedPath.isNotEmpty) {
      final script = File(normalizedPath);
      if (!normalizedPath.toLowerCase().endsWith('.vpy') ||
          !await script.exists()) {
        RpSnackbar.error(
          message: LocaleKeys.menuMpvVapourSynthInvalidScript.tr,
        );
        return;
      }
    }

    try {
      await _applyMpvFilter(
        name: 'reinplayer-vapoursynth',
        graph: normalizedPath.isEmpty
            ? ''
            : vapourSynthFilterGraph(normalizedPath),
        enabled: normalizedPath.isNotEmpty,
      );
      await SettingsController.to
          .updateMpvVapourSynthScriptPath(normalizedPath);
      mpvVapourSynthScriptPath.value = normalizedPath;
    } catch (error) {
      RpSnackbar.error(
        message: '${LocaleKeys.menuMpvVapourSynthUnavailable.tr}: $error',
      );
    }
  }

  Future<void> setMpvIccProfile(String? profilePath) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.menuMpvIccProfileMpvOnly.tr,
      );
      return;
    }

    final normalizedPath = profilePath ?? '';
    if (normalizedPath.isNotEmpty && !await File(normalizedPath).exists()) {
      RpSnackbar.error(message: LocaleKeys.menuMpvIccProfileMissing.tr);
      return;
    }

    try {
      await VideoPlayer.getInstance.setProperty(
        'icc-profile',
        normalizedPath,
      );
      await SettingsController.to.updateMpvIccProfilePath(normalizedPath);
      mpvIccProfilePath.value = normalizedPath;
    } catch (error) {
      RpSnackbar.error(
        message: '${LocaleKeys.menuMpvIccProfileFailed.tr}: $error',
      );
    }
  }

  Future<double> _mpvSourceFrameRate() async {
    final value = await VideoPlayer.getInstance.getProperty('container-fps');
    final frameRate = parseMpvSourceFrameRate(value);
    if (frameRate == null) {
      throw StateError(LocaleKeys.menuMpvFrameDoublerFpsUnavailable.tr);
    }
    return frameRate;
  }

  Future<void> _applyMpvVideoEffectStack() async {
    final player = VideoPlayer.getInstance;
    if (player.player.state.playlist.medias.isEmpty) return;
    try {
      final effects = mpvVideoEffectStack.toList();
      final sourceFrameRate = effects.contains(MpvVideoEffect.frameDoubler)
          ? await _mpvSourceFrameRate()
          : null;
      final graph = mpvVideoEffectStackFilterGraph(
        effects,
        sourceFrameRate: sourceFrameRate,
        strengthPercent: mpvVideoEffectStrengthPercent.value,
      );
      await _applyMpvFilter(
        name: 'reinplayer-effect',
        graph: graph ?? '',
        enabled: graph != null,
      );
    } catch (error) {
      try {
        await _applyMpvFilter(
          name: 'reinplayer-effect',
          graph: '',
          enabled: false,
        );
      } catch (removeError) {
        RpSnackbar.error(
          message: 'Could not apply mpv video effects: $error; '
              'could not clear the previous effect stack: $removeError',
        );
        return;
      }
      RpSnackbar.error(message: 'Could not apply mpv video effects: $error');
    }
  }

  static bool isHdrVideoSignal({
    String? transfer,
    double? signalPeak,
  }) {
    final normalizedTransfer = transfer?.toLowerCase().trim();
    return normalizedTransfer == 'pq' ||
        normalizedTransfer == 'hlg' ||
        (signalPeak != null && signalPeak.isFinite && signalPeak > 1.0);
  }

  Future<void> _applyMpvHdrToneMapping({
    bool? manualEnabled,
    bool? autoDetectEnabled,
    int? luminanceNits,
  }) async {
    final params = VideoPlayer.getInstance.player.state.videoParams;
    final toneMappingEnabled =
        manualEnabled ?? videoHdrToneMappingEnabled.value;
    final autoDetect = autoDetectEnabled ?? videoHdrToneMappingAutoDetect.value;
    final detectedHdr = autoDetect &&
        isHdrVideoSignal(
          transfer: params.gamma,
          signalPeak: params.sigPeak,
        );
    await _applyMpvFilter(
      name: 'reinplayer-hdr',
      graph: hdrToneMappingFilterGraphForNits(
        luminanceNits ?? videoSdrLuminanceNits.value,
      ),
      enabled: toneMappingEnabled || detectedHdr,
    );
  }

  Future<void> _refreshMpvHdrToneMapping() async {
    try {
      await _applyMpvHdrToneMapping();
    } catch (error) {
      RpSnackbar.error(message: 'Could not auto-detect HDR: $error');
    }
  }

  Future<void> updateMpvHdr10PlusToneMapping(bool enabled) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.menuMpvVideoProcessingMpvOnly.tr,
      );
      return;
    }
    final previousManual = videoHdrToneMappingEnabled.value;
    final previousAuto = videoHdrToneMappingAutoDetect.value;
    try {
      if (enabled) {
        await _applyMpvHdrToneMapping(
          manualEnabled: false,
          autoDetectEnabled: false,
        );
        try {
          await _applyMpvFilter(
            name: 'reinplayer-hdr10plus',
            graph: hdr10PlusToneMappingFilterGraph,
            enabled: true,
          );
        } catch (error) {
          await _applyMpvHdrToneMapping(
            manualEnabled: previousManual,
            autoDetectEnabled: previousAuto,
          );
          rethrow;
        }
        videoHdrToneMappingEnabled.value = false;
        videoHdrToneMappingAutoDetect.value = false;
        if (!video360AutoDetect.value &&
            !mpvYcgcoConversionEnabled.value &&
            !mpvVideoEffectStack.contains(MpvVideoEffect.frameDoubler)) {
          await _videoParamsSubscription?.cancel();
          _videoParamsSubscription = null;
        }
      } else {
        await _applyMpvFilter(
          name: 'reinplayer-hdr10plus',
          graph: hdr10PlusToneMappingFilterGraph,
          enabled: false,
        );
      }
      mpvHdr10PlusToneMappingEnabled.value = enabled;
      await SettingsController.to.updateMpvVideoProcessing(
        hdrToneMappingEnabled: videoHdrToneMappingEnabled.value,
        hdrToneMappingAutoDetectEnabled: videoHdrToneMappingAutoDetect.value,
        hdr10PlusToneMappingEnabled: mpvHdr10PlusToneMappingEnabled.value,
        ycgcoConversionEnabled: mpvYcgcoConversionEnabled.value,
        effect: mpvVideoEffect.value,
        effectStack: mpvVideoEffectStack.toList(),
        effectStrengthPercent: mpvVideoEffectStrengthPercent.value,
        sdrLuminanceNits: videoSdrLuminanceNits.value,
      );
    } catch (error) {
      RpSnackbar.error(
        message: '${LocaleKeys.menuMpvHdr10PlusToneMappingFailed.tr}: $error',
      );
    }
  }

  Future<void> updateMpvVideoProcessing({
    bool? hdrToneMappingEnabled,
    bool? hdrToneMappingAutoDetectEnabled,
    MpvVideoEffect? effect,
    List<MpvVideoEffect>? effectStack,
    int? effectStrengthPercent,
    int? sdrLuminanceNits,
  }) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.error(
        message: LocaleKeys.menuMpvVideoProcessingMpvOnly.tr,
      );
      return;
    }
    final nextHdr = hdrToneMappingEnabled ?? videoHdrToneMappingEnabled.value;
    final nextHdrAutoDetect =
        hdrToneMappingAutoDetectEnabled ?? videoHdrToneMappingAutoDetect.value;
    final nextEffectStrength =
        effectStrengthPercent ?? mpvVideoEffectStrengthPercent.value;
    if (nextEffectStrength < Settings.minMpvVideoEffectStrengthPercent ||
        nextEffectStrength > Settings.maxMpvVideoEffectStrengthPercent) {
      RpSnackbar.error(
        message: LocaleKeys.menuVideoEffectStrengthInvalid.tr,
      );
      return;
    }
    final nextSdrLuminance = sdrLuminanceNits ?? videoSdrLuminanceNits.value;
    if (nextSdrLuminance < Settings.minVideoSdrLuminanceNits ||
        nextSdrLuminance > Settings.maxVideoSdrLuminanceNits) {
      RpSnackbar.error(message: LocaleKeys.menuSdrLuminanceInvalid.tr);
      return;
    }
    final nextEffectStack = normalizeMpvVideoEffectStack(
      effectStack ??
          (effect == null
              ? mpvVideoEffectStack
              : effect == MpvVideoEffect.none
                  ? const []
                  : [effect]),
    );
    final nextEffect =
        nextEffectStack.isEmpty ? MpvVideoEffect.none : nextEffectStack.first;
    try {
      if (hdrToneMappingEnabled != null ||
          hdrToneMappingAutoDetectEnabled != null ||
          sdrLuminanceNits != null) {
        final enableCpuToneMapping = (hdrToneMappingEnabled != null ||
                hdrToneMappingAutoDetectEnabled != null) &&
            (nextHdr || nextHdrAutoDetect);
        final hadHdr10Plus = mpvHdr10PlusToneMappingEnabled.value;
        if (enableCpuToneMapping && hadHdr10Plus) {
          await _applyMpvFilter(
            name: 'reinplayer-hdr10plus',
            graph: hdr10PlusToneMappingFilterGraph,
            enabled: false,
          );
        }
        try {
          await _applyMpvHdrToneMapping(
            manualEnabled: nextHdr,
            autoDetectEnabled: nextHdrAutoDetect,
            luminanceNits: nextSdrLuminance,
          );
        } catch (error) {
          if (enableCpuToneMapping && hadHdr10Plus) {
            await _applyMpvFilter(
              name: 'reinplayer-hdr10plus',
              graph: hdr10PlusToneMappingFilterGraph,
              enabled: true,
            );
          }
          rethrow;
        }
        videoHdrToneMappingEnabled.value = nextHdr;
        videoHdrToneMappingAutoDetect.value = nextHdrAutoDetect;
        if (enableCpuToneMapping && hadHdr10Plus) {
          mpvHdr10PlusToneMappingEnabled.value = false;
        }
        videoSdrLuminanceNits.value = nextSdrLuminance;
        if (nextHdrAutoDetect) {
          _startVideoParamsListener();
        } else if (!video360AutoDetect.value &&
            !mpvYcgcoConversionEnabled.value &&
            !mpvVideoEffectStack.contains(MpvVideoEffect.frameDoubler)) {
          await _videoParamsSubscription?.cancel();
          _videoParamsSubscription = null;
        }
      }
      if (effect != null || effectStack != null) {
        mpvVideoEffect.value = nextEffect;
        mpvVideoEffectStack.assignAll(nextEffectStack);
      }
      if (effect != null ||
          effectStack != null ||
          effectStrengthPercent != null) {
        mpvVideoEffectStrengthPercent.value = nextEffectStrength;
        if (nextEffectStack.contains(MpvVideoEffect.frameDoubler)) {
          _startVideoParamsListener();
        } else if (!video360AutoDetect.value &&
            !videoHdrToneMappingAutoDetect.value &&
            !mpvYcgcoConversionEnabled.value) {
          await _videoParamsSubscription?.cancel();
          _videoParamsSubscription = null;
        }
        await _applyMpvVideoEffectStack();
      }
      await SettingsController.to.updateMpvVideoProcessing(
        hdrToneMappingEnabled: videoHdrToneMappingEnabled.value,
        hdrToneMappingAutoDetectEnabled: videoHdrToneMappingAutoDetect.value,
        hdr10PlusToneMappingEnabled: mpvHdr10PlusToneMappingEnabled.value,
        ycgcoConversionEnabled: mpvYcgcoConversionEnabled.value,
        effect: mpvVideoEffect.value,
        effectStack: mpvVideoEffectStack.toList(),
        effectStrengthPercent: mpvVideoEffectStrengthPercent.value,
        sdrLuminanceNits: videoSdrLuminanceNits.value,
      );
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply mpv video processing: $error');
    }
  }

  Future<void> reset() async {
    updateValues(brightness: 0, contrast: 0, saturation: 0, hue: 0);
    _applyTimer?.cancel();
    await save();
  }

  Future<void> applyToActiveBackend() async {
    try {
      final appliedBrightness =
          colorControlsEnabled.value ? brightness.value : 0.0;
      final appliedContrast = colorControlsEnabled.value ? contrast.value : 0.0;
      final appliedSaturation =
          colorControlsEnabled.value ? saturation.value : 0.0;
      final appliedHue = colorControlsEnabled.value ? hue.value : 0.0;

      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        final player = VideoPlayer.getInstance;
        if (mpvVideoEffectStack.contains(MpvVideoEffect.frameDoubler)) {
          _startVideoParamsListener();
        }
        if (videoHdrToneMappingAutoDetect.value) {
          _startVideoParamsListener();
        }
        if (mpvYcgcoConversionEnabled.value) {
          _startVideoParamsListener();
        }
        await player.setProperty(
          'brightness',
          appliedBrightness.round().toString(),
        );
        await player.setProperty(
          'contrast',
          appliedContrast.round().toString(),
        );
        await player.setProperty(
          'saturation',
          appliedSaturation.round().toString(),
        );
        await player.setProperty('hue', appliedHue.round().toString());
        final audioSettings = SettingsController.to.settings;
        await player.setProperty(
          'audio-delay',
          (audioSettings.audioSyncMs / 1000).toStringAsFixed(3),
        );
        final audioProcessingGraph = mpvAudioProcessingFilterGraph(
          channelMode: audioSettings.audioChannelMode,
          leftBalancePercent: audioSettings.audioLeftBalancePercent,
          rightBalancePercent: audioSettings.audioRightBalancePercent,
          outputLayout: audioSettings.audioOutputLayout,
          sampleRateMode: audioSettings.audioSampleRateMode,
          voiceRemovalEnabled: audioSettings.audioVoiceRemovalEnabled,
          voiceEmphasisEnabled: audioSettings.audioVoiceEmphasisEnabled,
          pitchPercent: audioSettings.audioPitchPercent,
        );
        await applyMpvAudioProcessingFilter(
          graph: audioProcessingGraph ?? '',
          enabled: audioProcessingGraph != null,
        );
        await applyMpvCustomVideoFilter(
          audioSettings.mpvCustomVideoFilter,
          enabled: audioSettings.mpvCustomVideoFilterEnabled,
        );
        await applyMpvCustomAudioFilter(
          audioSettings.mpvCustomAudioFilter,
          enabled: audioSettings.mpvCustomAudioFilterEnabled,
        );
        if (mpvIccProfilePath.value.isNotEmpty) {
          if (await File(mpvIccProfilePath.value).exists()) {
            await player.setProperty('icc-profile', mpvIccProfilePath.value);
          } else {
            RpSnackbar.error(
              message: LocaleKeys.menuMpvIccProfileMissing.tr,
            );
          }
        }
        await player.setProperty(
          'video-zoom',
          videoPanScanZoom.value.toStringAsFixed(2),
        );
        await player.setProperty(
          'video-pan-x',
          videoPanScanX.value.toStringAsFixed(2),
        );
        await player.setProperty(
          'video-pan-y',
          videoPanScanY.value.toStringAsFixed(2),
        );
        await _applyVideo360Filter(
          enabled: video360Enabled.value,
          projection: video360Projection.value,
          yaw: video360Yaw.value,
          pitch: video360Pitch.value,
        );
        final geometryGraph = mpvVideoGeometryFilterGraph(
          transform: videoTransform.value,
          cropAspect: videoCropAspect.value,
          cropLeft: videoCropLeft.value,
          cropRight: videoCropRight.value,
          cropTop: videoCropTop.value,
          cropBottom: videoCropBottom.value,
          bottomMarginPercent: videoBottomMarginPercent.value,
          subtitleOnlyBottomMargin: videoBottomMarginSubtitleOnly.value,
          deinterlaceEnabled: deinterlaceEnabled.value,
        );
        await _applyMpvFilter(
          name: 'reinplayer-geometry',
          graph: geometryGraph ?? '',
          enabled: geometryGraph != null,
        );
        final vapourSynthPath =
            SettingsController.to.settings.mpvVapourSynthScriptPath;
        try {
          await _applyMpvFilter(
            name: 'reinplayer-vapoursynth',
            graph: vapourSynthPath.isEmpty
                ? ''
                : vapourSynthFilterGraph(vapourSynthPath),
            enabled: vapourSynthPath.isNotEmpty,
          );
        } catch (error) {
          RpSnackbar.error(
            message: '${LocaleKeys.menuMpvVapourSynthUnavailable.tr}: $error',
          );
        }
        if (mpvYcgcoConversionEnabled.value) {
          try {
            await _applyMpvYcgcoConversion();
          } catch (error) {
            RpSnackbar.error(
              message: '${LocaleKeys.menuMpvYcgcoFailed.tr}: $error',
            );
          }
        }
        await _applyMpvHdrToneMapping(
          luminanceNits: videoSdrLuminanceNits.value,
        );
        await _applyMpvFilter(
          name: 'reinplayer-hdr10plus',
          graph: hdr10PlusToneMappingFilterGraph,
          enabled: mpvHdr10PlusToneMappingEnabled.value,
        );
        await _applyMpvVideoEffectStack();
        final resizeGraph = mpvVideoResizeFilterGraph(
          condition: videoResizeCondition.value,
          width: videoResizeWidth.value,
          height: videoResizeHeight.value,
          resizer: videoResizer.value,
        );
        await _applyMpvFilter(
          name: 'reinplayer-resize',
          graph: resizeGraph ?? '',
          enabled: resizeGraph != null,
        );
      } else {
        await NativePlaybackBackendController.to.setVideoProperties(
          brightness: appliedBrightness,
          contrast: appliedContrast,
          saturation: appliedSaturation,
          hue: appliedHue,
        );
      }
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video adjustments: $error');
    }
  }

  @override
  void onClose() {
    _applyTimer?.cancel();
    _video360DragTimer?.cancel();
    unawaited(_videoParamsSubscription?.cancel());
    super.onClose();
  }
}
