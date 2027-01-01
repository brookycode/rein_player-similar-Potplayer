import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';

import 'package:material_ui/material_ui.dart';

import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/features/settings/models/window_size_configuration.dart';
import 'package:rein_player/features/playback/controller/frame_size_controller.dart';
import 'package:rein_player/features/settings/models/section_repeat_preferences.dart';
import 'package:rein_player/features/settings/models/playback_skip_interval.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/helpers/video_frame_sequence_filename.dart';
import 'package:rein_player/utils/helpers/subtitle_language_preferences.dart';
import 'package:rein_player/utils/localization/app_languages.dart';

import '../../../utils/constants/rp_keys.dart';

class SettingsController extends GetxController {
  static SettingsController get to => Get.find();

  final storage = RpLocalStorage();
  final hideMouseCursorDuringPlayback = false.obs;
  final appThemePreference = AppThemePreference.dark.obs;
  final Rx<Locale> appLocale = const Locale('en', 'US').obs;

  late Settings settings;

  @override
  void onInit() async {
    super.onInit();

    final storedSettings = storage.readData(RpKeysConstants.settingsKey);
    dynamic settingsJson = storedSettings ?? (Settings()).defaultSettings();
    settings = Settings.fromJson(settingsJson);
    final frameSize = settings.frameSizeConfiguration;
    settings.frameSizeConfiguration = frameSize.copyWith(
      transform: frameSize.rememberSizePosition
          ? frameSize.transform
          : FrameSizeTransform.defaultValue,
      margins: frameSize.rememberMargins
          ? frameSize.margins
          : FrameSizeMargins.defaultValue,
    );
    hideMouseCursorDuringPlayback.value =
        settings.hideMouseCursorDuringPlayback;
    appThemePreference.value = settings.appThemePreference;
    Get.locale = settings.language.locale;

    // Use the stored language when available, otherwise resolve the
    // closest supported device language for the initial launch.
    if (storedSettings == null ||
        storedSettings[RpKeysConstants.languageKey] == null) {
      settings.language = AppLanguage.fromDeviceLocale(Get.deviceLocale);
    }
    appLocale.value = settings.language.locale;
  }

  Future<void> updateLanguage(AppLanguage language) async {
    settings.language = language;
    appLocale.value = language.locale;
    Get.locale = language.locale;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    appLocale.value = language.locale;
    update();
  }

  Future<void> updateDoubleClickAction(DoubleClickAction action) async {
    settings.doubleClickAction = action;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateMouseActions({
    MouseClickAction? clickAction,
    MouseWheelAction? wheelAction,
  }) async {
    if (clickAction != null) settings.mouseClickAction = clickAction;
    if (wheelAction != null) settings.mouseWheelAction = wheelAction;
    await _saveSettings();
  }

  Future<void> updateTouchGesturePreferences({
    bool? enabled,
    bool? onlyDuringPlayback,
  }) async {
    if (enabled != null) settings.touchGesturesEnabled = enabled;
    if (onlyDuringPlayback != null) {
      settings.touchGesturesOnlyDuringPlayback = onlyDuringPlayback;
    }
    await _saveSettings();
  }

  Future<void> updatePlaylistLoadBehavior(PlaylistLoadBehavior behavior) async {
    settings.playlistLoadBehavior = behavior;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaylistEndBehavior(PlaylistEndBehavior behavior) async {
    settings.playlistEndBehavior = behavior;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaybackRepeatMode(PlaybackRepeatMode mode) async {
    settings.playbackRepeatMode = mode;
    await _saveSettings();
  }

  Future<void> updateShufflePlayback(bool enabled) async {
    settings.shufflePlayback = enabled;
    await _saveSettings();
  }

  Future<void> updateBookmarkThumbnailView(bool enabled) async {
    settings.bookmarkThumbnailView = enabled;
    await _saveSettings();
  }

  Future<void> updateShowBookmarkListInMenu(bool enabled) async {
    settings.showBookmarkListInMenu = enabled;
    await _saveSettings();
  }

  Future<void> updatePlaybackSpeed(double speed) async {
    if (!settings.keepPlaybackSpeedChanges) return;
    settings.playbackSpeed = speed;
    await _saveSettings();
  }

  Future<void> updatePlaybackPreferences({
    required PlaybackRepeatMode repeatMode,
    required bool shufflePlayback,
    required int skipIntroSeconds,
    required int skipOutroSeconds,
    required bool skipFeatureEnabled,
    required List<PlaybackSkipInterval> playbackSkipIntervals,
    required bool rememberVideoPlaybackPositions,
    required bool rememberAudioPlaybackPositions,
    required bool showBookmarkMarkers,
    required bool promptBeforeAddingBookmark,
    required bool deleteBookmarkAfterJump,
    required bool bookmarkThumbnailView,
    required bool autoLoadExternalAudio,
    required bool bookmarkPbfStorage,
    required AudioTimeStretchMode audioTimeStretchMode,
    required bool hideMouseCursorDuringPlayback,
    required bool seamlessPlayback,
    required int abQuickRepeatIntervalMs,
    required bool pauseWhenSeekingWithMouse,
    required bool showSeekThumbnailPreview,
    required bool showSeekTimeTooltip,
    required bool keepPlaybackSpeedChanges,
    required double playbackSpeed,
    required SectionRepeatPreferences subtitleSectionRepeatPreferences,
    required SectionRepeatPreferences markedSectionRepeatPreferences,
  }) async {
    if (skipIntroSeconds < 0 || skipIntroSeconds > 3600) {
      throw RangeError.range(skipIntroSeconds, 0, 3600, 'skipIntroSeconds');
    }
    if (skipOutroSeconds < 0 || skipOutroSeconds > 3600) {
      throw RangeError.range(skipOutroSeconds, 0, 3600, 'skipOutroSeconds');
    }
    _validateSectionRepeatPreferences(
      subtitleSectionRepeatPreferences,
      'subtitleSectionRepeatPreferences',
    );
    _validateSectionRepeatPreferences(
      markedSectionRepeatPreferences,
      'markedSectionRepeatPreferences',
    );
    if (playbackSkipIntervals.length > PlaybackSkipInterval.maxIntervals) {
      throw RangeError.range(
        playbackSkipIntervals.length,
        0,
        PlaybackSkipInterval.maxIntervals,
        'playbackSkipIntervals.length',
      );
    }
    final sortedIntervals = List<PlaybackSkipInterval>.of(playbackSkipIntervals)
      ..sort(
        (first, second) =>
            first.startMilliseconds.compareTo(second.startMilliseconds),
      );
    for (var index = 0; index < sortedIntervals.length; index++) {
      final interval = sortedIntervals[index];
      if (interval.startMilliseconds < 0 ||
          interval.endMilliseconds <= interval.startMilliseconds ||
          interval.endMilliseconds > PlaybackSkipInterval.maxTimeMilliseconds) {
        throw ArgumentError.value(interval, 'playbackSkipIntervals');
      }
      if (index > 0 &&
          interval.startMilliseconds <
              sortedIntervals[index - 1].endMilliseconds) {
        throw ArgumentError.value(
          interval,
          'playbackSkipIntervals',
          'Intervals must not overlap.',
        );
      }
    }
    settings.playbackRepeatMode = repeatMode;
    settings.shufflePlayback = shufflePlayback;
    settings.skipIntroSeconds = skipIntroSeconds;
    settings.skipOutroSeconds = skipOutroSeconds;
    settings.skipFeatureEnabled = skipFeatureEnabled;
    settings.playbackSkipIntervals = sortedIntervals;
    settings.rememberVideoPlaybackPositions = rememberVideoPlaybackPositions;
    settings.rememberAudioPlaybackPositions = rememberAudioPlaybackPositions;
    settings.showBookmarkMarkers = showBookmarkMarkers;
    settings.promptBeforeAddingBookmark = promptBeforeAddingBookmark;
    settings.deleteBookmarkAfterJump = deleteBookmarkAfterJump;
    settings.bookmarkThumbnailView = bookmarkThumbnailView;
    settings.autoLoadExternalAudio = autoLoadExternalAudio;
    settings.bookmarkPbfStorage = bookmarkPbfStorage;
    settings.audioTimeStretchMode = audioTimeStretchMode;
    settings.hideMouseCursorDuringPlayback = hideMouseCursorDuringPlayback;
    settings.seamlessPlayback = seamlessPlayback;
    if (abQuickRepeatIntervalMs < 100 || abQuickRepeatIntervalMs > 600000) {
      throw RangeError.range(
        abQuickRepeatIntervalMs,
        100,
        600000,
        'abQuickRepeatIntervalMs',
      );
    }
    settings.abQuickRepeatIntervalMs = abQuickRepeatIntervalMs;
    settings.subtitleSectionRepeatPreferences =
        subtitleSectionRepeatPreferences;
    settings.markedSectionRepeatPreferences = markedSectionRepeatPreferences;
    settings.pauseWhenSeekingWithMouse = pauseWhenSeekingWithMouse;
    settings.showSeekThumbnailPreview = showSeekThumbnailPreview;
    settings.showSeekTimeTooltip = showSeekTimeTooltip;
    settings.keepPlaybackSpeedChanges = keepPlaybackSpeedChanges;
    settings.playbackSpeed = playbackSpeed;
    this.hideMouseCursorDuringPlayback.value = hideMouseCursorDuringPlayback;
    await _saveSettings();
  }

  void _validateSectionRepeatPreferences(
    SectionRepeatPreferences preferences,
    String name,
  ) {
    if (preferences.loopCount < SectionRepeatPreferences.minLoopCount ||
        preferences.loopCount > SectionRepeatPreferences.maxLoopCount) {
      throw RangeError.range(
        preferences.loopCount,
        SectionRepeatPreferences.minLoopCount,
        SectionRepeatPreferences.maxLoopCount,
        '$name.loopCount',
      );
    }
    if (preferences.repeatDelayMs < SectionRepeatPreferences.minRepeatDelayMs ||
        preferences.repeatDelayMs > SectionRepeatPreferences.maxRepeatDelayMs) {
      throw RangeError.range(
        preferences.repeatDelayMs,
        SectionRepeatPreferences.minRepeatDelayMs,
        SectionRepeatPreferences.maxRepeatDelayMs,
        '$name.repeatDelayMs',
      );
    }
    for (final (label, shift) in [
      ('startShiftMs', preferences.startShiftMs),
      ('endShiftMs', preferences.endShiftMs),
    ]) {
      if (shift < SectionRepeatPreferences.minShiftMs ||
          shift > SectionRepeatPreferences.maxShiftMs) {
        throw RangeError.range(
          shift,
          SectionRepeatPreferences.minShiftMs,
          SectionRepeatPreferences.maxShiftMs,
          '$name.$label',
        );
      }
    }
  }

  Future<void> updatePlaybackBackend(PlaybackBackendKind backend) async {
    settings.playbackBackend = backend;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateAudioOutputDevice(
    PlaybackBackendKind backend,
    String deviceId,
  ) async {
    switch (backend) {
      case PlaybackBackendKind.mpv:
        settings.mpvAudioOutputDevice = deviceId;
      case PlaybackBackendKind.gstreamer:
        settings.gstreamerAudioOutputDevice = deviceId;
      case PlaybackBackendKind.vlc:
        settings.vlcAudioOutputDevice = deviceId;
    }
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateAudioEqualizer({
    required bool enabled,
    required String preset,
    required List<double> gains,
  }) async {
    if (gains.length != 10 ||
        gains.any((gain) => !gain.isFinite || gain < -20 || gain > 20)) {
      throw ArgumentError.value(
        gains,
        'gains',
        'Expected 10 gains from -20 to 20 dB.',
      );
    }
    settings.audioEqualizerEnabled = enabled;
    settings.audioEqualizerPreset = preset;
    settings.audioEqualizerGains = List<double>.unmodifiable(gains);
    await _saveSettings();
  }

  Future<void> updateAudioProcessing({
    AudioChannelMode? channelMode,
    int? syncMs,
    int? leftBalancePercent,
    int? rightBalancePercent,
    AudioOutputLayout? outputLayout,
    AudioSampleRateMode? sampleRateMode,
    bool? voiceRemovalEnabled,
    bool? voiceEmphasisEnabled,
    int? pitchPercent,
  }) async {
    if (syncMs != null &&
        (syncMs < Settings.minAudioSyncMs ||
            syncMs > Settings.maxAudioSyncMs)) {
      throw RangeError.range(
        syncMs,
        Settings.minAudioSyncMs,
        Settings.maxAudioSyncMs,
        'syncMs',
      );
    }
    for (final balance in [leftBalancePercent, rightBalancePercent]) {
      if (balance != null &&
          (balance < Settings.minAudioBalancePercent ||
              balance > Settings.maxAudioBalancePercent)) {
        throw RangeError.range(
          balance,
          Settings.minAudioBalancePercent,
          Settings.maxAudioBalancePercent,
          'balance',
        );
      }
    }
    if (pitchPercent != null &&
        (pitchPercent < Settings.minAudioPitchPercent ||
            pitchPercent > Settings.maxAudioPitchPercent)) {
      throw RangeError.range(
        pitchPercent,
        Settings.minAudioPitchPercent,
        Settings.maxAudioPitchPercent,
        'pitchPercent',
      );
    }
    if (channelMode != null) settings.audioChannelMode = channelMode;
    if (syncMs != null) settings.audioSyncMs = syncMs;
    if (leftBalancePercent != null) {
      settings.audioLeftBalancePercent = leftBalancePercent;
    }
    if (rightBalancePercent != null) {
      settings.audioRightBalancePercent = rightBalancePercent;
    }
    if (outputLayout != null) settings.audioOutputLayout = outputLayout;
    if (sampleRateMode != null) settings.audioSampleRateMode = sampleRateMode;
    if (voiceRemovalEnabled != null) {
      settings.audioVoiceRemovalEnabled = voiceRemovalEnabled;
    }
    if (voiceEmphasisEnabled != null) {
      settings.audioVoiceEmphasisEnabled = voiceEmphasisEnabled;
    }
    if (pitchPercent != null) settings.audioPitchPercent = pitchPercent;
    await _saveSettings();
  }

  Future<void> updateMpvCustomFilters({
    String? videoFilter,
    String? audioFilter,
    bool? videoFilterEnabled,
    bool? audioFilterEnabled,
  }) async {
    if (videoFilter != null) {
      if (videoFilter.length > Settings.maxMpvCustomFilterLength ||
          videoFilter.contains('\n') ||
          videoFilter.contains('\r')) {
        throw ArgumentError.value(
          videoFilter,
          'videoFilter',
          'Filter must be one line and at most 4096 characters.',
        );
      }
      settings.mpvCustomVideoFilter = videoFilter.trim();
    }
    if (videoFilterEnabled != null) {
      settings.mpvCustomVideoFilterEnabled = videoFilterEnabled;
    }
    if (audioFilter != null) {
      if (audioFilter.length > Settings.maxMpvCustomFilterLength ||
          audioFilter.contains('\n') ||
          audioFilter.contains('\r')) {
        throw ArgumentError.value(
          audioFilter,
          'audioFilter',
          'Filter must be one line and at most 4096 characters.',
        );
      }
      settings.mpvCustomAudioFilter = audioFilter.trim();
    }
    if (audioFilterEnabled != null) {
      settings.mpvCustomAudioFilterEnabled = audioFilterEnabled;
    }
    await _saveSettings();
  }

  Future<void> updateMpvHardwareDecodingEnabled(bool enabled) async {
    settings.mpvHardwareDecodingEnabled = enabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateGStreamerVideoSink(GStreamerVideoSink sink) async {
    settings.gstreamerVideoSink = sink;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateGStreamerVideoShader(
    GStreamerVideoShader shader, {
    String customShaderPath = '',
  }) async {
    settings.gstreamerVideoShader = shader;
    settings.gstreamerVideoShaderPath = customShaderPath;
    if (shader != GStreamerVideoShader.stack) {
      settings.gstreamerVideoShaderStackPaths = [];
    }
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateGStreamerVideoShaderStack(List<String> paths) async {
    if (paths.isEmpty ||
        paths.length > 16 ||
        paths.any((path) => path.isEmpty) ||
        paths.toSet().length != paths.length) {
      throw ArgumentError.value(
        paths,
        'paths',
        'A shader stack must contain 1 to 16 unique file paths.',
      );
    }
    settings.gstreamerVideoShader = GStreamerVideoShader.stack;
    settings.gstreamerVideoShaderStackPaths = List.of(paths);
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateGStreamerVideoPostResizeShaderStack(
    List<String> paths,
  ) async {
    if (paths.length > 16 ||
        paths.any((path) => path.isEmpty) ||
        paths.toSet().length != paths.length) {
      throw ArgumentError.value(
        paths,
        'paths',
        'A post-resize shader stack must contain 0 to 16 unique file paths.',
      );
    }
    settings.gstreamerVideoPostResizeShaderStackPaths = List.of(paths);
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoTransform({
    required VideoTransform transform,
    required VideoCropAspect cropAspect,
    required int cropLeft,
    required int cropRight,
    required int cropTop,
    required int cropBottom,
    required int bottomMarginPercent,
    required bool subtitleOnlyBottomMargin,
    required bool deinterlaceEnabled,
  }) async {
    settings.videoTransform = transform;
    settings.videoCropAspect = cropAspect;
    settings.videoCropLeft = cropLeft;
    settings.videoCropRight = cropRight;
    settings.videoCropTop = cropTop;
    settings.videoCropBottom = cropBottom;
    settings.videoBottomMarginPercent = bottomMarginPercent;
    settings.videoBottomMarginSubtitleOnly = subtitleOnlyBottomMargin;
    settings.videoDeinterlaceEnabled = deinterlaceEnabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoDisplayScalingQuality(
    VideoDisplayScalingQuality quality,
  ) async {
    settings.videoDisplayScalingQuality = quality;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoResize({
    required VideoResizeCondition condition,
    required int width,
    required int height,
    required VideoResizer resizer,
  }) async {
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
    settings.videoResizeCondition = condition;
    settings.videoResizeWidth = width;
    settings.videoResizeHeight = height;
    settings.videoResizer = resizer;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoPanScan({
    required double zoom,
    required double panX,
    required double panY,
  }) async {
    if (!zoom.isFinite ||
        zoom < Settings.minVideoPanScanZoom ||
        zoom > Settings.maxVideoPanScanZoom ||
        !panX.isFinite ||
        panX < Settings.minVideoPanScanOffset ||
        panX > Settings.maxVideoPanScanOffset ||
        !panY.isFinite ||
        panY < Settings.minVideoPanScanOffset ||
        panY > Settings.maxVideoPanScanOffset) {
      throw RangeError('Pan & Scan values are outside the supported range.');
    }
    settings.videoPanScanZoom = zoom;
    settings.videoPanScanX = panX;
    settings.videoPanScanY = panY;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateFrameSizeConfiguration(
    FrameSizeConfiguration configuration,
  ) async {
    settings.frameSizeConfiguration = FrameSizeConfiguration.fromJson(
      configuration.toJson(),
    );
    await _saveSettings();
  }

  Future<void> updateAspectRatioConfiguration(
    AspectRatioConfiguration configuration,
  ) async {
    settings.aspectRatioConfiguration = AspectRatioConfiguration.fromJson(
      configuration.toJson(),
    );
    await _saveSettings();
  }

  Future<void> updateWindowSizeConfiguration(
    WindowSizeConfiguration configuration,
  ) async {
    settings.windowSizeConfiguration = WindowSizeConfiguration.fromJson(
      configuration.toJson(),
    );
    await _saveSettings();
  }

  Future<void> updateFfmpegVideoRecordingCodec(
    FfmpegVideoRecordingCodec codec,
  ) async {
    settings.ffmpegVideoRecordingCodec = codec;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateFfmpegRecordingSegmentDuration(
    FfmpegRecordingSegmentDuration duration,
  ) async {
    settings.ffmpegRecordingSegmentDuration = duration;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateFfmpegAudioOnlyRecording(bool enabled) async {
    settings.ffmpegAudioOnlyRecording = enabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoEffects({
    required double gamma,
    required double sigma,
  }) async {
    settings.videoGamma = gamma;
    settings.videoEffectSigma = sigma;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoStereoMode({
    required VideoStereoLayout layout,
    required VideoStereoEye eye,
    MpvStereoOutput? mpvOutput,
    bool? swapEyes,
  }) async {
    settings.videoStereoLayout = layout;
    settings.videoStereoEye = eye;
    if (mpvOutput != null) settings.mpvStereoOutput = mpvOutput;
    if (swapEyes != null) settings.videoStereoSwapEyes = swapEyes;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideo360AutoDetect(bool enabled) async {
    settings.video360AutoDetect = enabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideo360({
    required bool enabled,
    required Video360Projection projection,
    required int yaw,
    required int pitch,
  }) async {
    settings.video360Enabled = enabled;
    settings.video360Projection = projection;
    settings.video360Yaw = yaw;
    settings.video360Pitch = pitch;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateMpvVideoProcessing({
    required bool hdrToneMappingEnabled,
    required bool hdrToneMappingAutoDetectEnabled,
    required bool hdr10PlusToneMappingEnabled,
    required bool ycgcoConversionEnabled,
    required MpvVideoEffect effect,
    required List<MpvVideoEffect> effectStack,
    required int effectStrengthPercent,
    required int sdrLuminanceNits,
  }) async {
    settings.videoHdrToneMappingEnabled = hdrToneMappingEnabled;
    settings.videoHdrToneMappingAutoDetect = hdrToneMappingAutoDetectEnabled;
    settings.mpvHdr10PlusToneMappingEnabled = hdr10PlusToneMappingEnabled;
    settings.mpvYcgcoConversionEnabled = ycgcoConversionEnabled;
    settings.mpvVideoEffect = effect;
    settings.mpvVideoEffectStack = List.of(effectStack);
    settings.mpvVideoEffectStrengthPercent = effectStrengthPercent;
    settings.videoSdrLuminanceNits = sdrLuminanceNits;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateMpvVapourSynthScriptPath(String path) async {
    settings.mpvVapourSynthScriptPath = path;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateMpvIccProfilePath(String path) async {
    settings.mpvIccProfilePath = path;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateSubtitleLoadingPreferences({
    required SubtitleAutoLoadMode autoLoadMode,
    required String preferredLanguages,
    required String codepage,
    required List<String> searchPaths,
    required bool autoReload,
  }) async {
    settings.subtitleAutoLoadMode = autoLoadMode;
    settings.subtitlePreferredLanguages = preferredLanguages;
    settings.subtitleCodepage = codepage;
    settings.subtitleSearchPaths = List.of(searchPaths);
    settings.subtitleAutoReload = autoReload;
    await _saveSettings();
  }

  Future<void> updateDiscPreferredAudioLanguages(String languages) async {
    settings.discPreferredAudioLanguages = normalizeSubtitlePreferredLanguages(
      languages,
    );
    await _saveSettings();
  }

  Future<void> updateDiscPreferences({
    required String preferredAudioLanguages,
    required bool subtitlesEnabled,
    required DiscResumeBehavior resumeBehavior,
    required int bluRayMinimumTitleLengthSeconds,
    required bool selectMainBluRayPlaylist,
    required bool promptForBluRayPlaylist,
  }) async {
    if (bluRayMinimumTitleLengthSeconds <
            Settings.minDiscBluRayMinimumTitleLengthSeconds ||
        bluRayMinimumTitleLengthSeconds >
            Settings.maxDiscBluRayMinimumTitleLengthSeconds) {
      throw RangeError.range(
        bluRayMinimumTitleLengthSeconds,
        Settings.minDiscBluRayMinimumTitleLengthSeconds,
        Settings.maxDiscBluRayMinimumTitleLengthSeconds,
        'bluRayMinimumTitleLengthSeconds',
      );
    }
    settings.discPreferredAudioLanguages = normalizeSubtitlePreferredLanguages(
      preferredAudioLanguages,
    );
    settings.discSubtitlesEnabled = subtitlesEnabled;
    settings.discResumeBehavior = resumeBehavior;
    settings.discBluRayMinimumTitleLengthSeconds =
        bluRayMinimumTitleLengthSeconds;
    settings.discSelectMainBluRayPlaylist = selectMainBluRayPlaylist;
    settings.discPromptForBluRayPlaylist = promptForBluRayPlaylist;
    await _saveSettings();
  }

  Future<void> updateOpenFileFilter(OpenFileFilter filter) async {
    settings.openFileFilter = filter;
    await _saveSettings();
  }

  Future<void> updatePlayerIdleLogo({
    String? path,
    SkinLogoPosition? position,
  }) async {
    if (path != null) settings.playerIdleLogoPath = path;
    if (position != null) settings.playerIdleLogoPosition = position;
    await _saveSettings();
  }

  Future<void> updateStayOnTopMode(StayOnTopMode mode) async {
    settings.stayOnTopMode = mode;
    await _saveSettings();
  }

  Future<bool> applyPresetSettingsSnapshot(
    Map<String, dynamic> snapshot,
  ) async {
    final nextSettingsJson = settings.toJson()..addAll(snapshot);
    final nextSettings = Settings.fromJson(nextSettingsJson);
    if (jsonEncode(nextSettings.toJson()) == jsonEncode(settings.toJson())) {
      return false;
    }

    await storage.saveData(RpKeysConstants.settingsKey, nextSettings.toJson());
    settings = nextSettings;
    if (Get.isRegistered<FrameSizeController>()) {
      FrameSizeController.to.syncFromSettings();
    }
    hideMouseCursorDuringPlayback.value =
        nextSettings.hideMouseCursorDuringPlayback;
    update();
    return true;
  }

  Future<void> updateDefaultOpenAction(DefaultOpenAction action) async {
    settings.defaultOpenAction = action;
    await _saveSettings();
  }

  Future<void> updateLastOpenedLocalMediaPath(String mediaPath) async {
    settings.lastOpenedLocalMediaPath = mediaPath;
    await _saveSettings();
  }

  Future<void> updateWindowPlaybackPreferences({
    bool? playLastLocalMediaAtStartup,
    bool? pauseOnWindowMinimize,
    bool? pauseOnWindowFocusLost,
    bool? restoreLastWindowState,
    bool? checkUpdatesAtStartup,
    bool? systemMediaControlsEnabled,
    bool? trayIconEnabled,
    bool? globalMediaShortcutsEnabled,
  }) async {
    if (playLastLocalMediaAtStartup != null) {
      settings.playLastLocalMediaAtStartup = playLastLocalMediaAtStartup;
    }
    if (pauseOnWindowMinimize != null) {
      settings.pauseOnWindowMinimize = pauseOnWindowMinimize;
    }
    if (pauseOnWindowFocusLost != null) {
      settings.pauseOnWindowFocusLost = pauseOnWindowFocusLost;
    }
    if (restoreLastWindowState != null) {
      settings.restoreLastWindowState = restoreLastWindowState;
    }
    if (checkUpdatesAtStartup != null) {
      settings.checkUpdatesAtStartup = checkUpdatesAtStartup;
    }
    if (systemMediaControlsEnabled != null) {
      settings.systemMediaControlsEnabled = systemMediaControlsEnabled;
    }
    if (trayIconEnabled != null) {
      settings.trayIconEnabled = trayIconEnabled;
    }
    if (globalMediaShortcutsEnabled != null) {
      settings.globalMediaShortcutsEnabled = globalMediaShortcutsEnabled;
    }
    await _saveSettings();
  }

  Future<void> updateLastWindowState({
    double? width,
    double? height,
    required bool maximized,
  }) async {
    if ((width != null && (!width.isFinite || width < 320 || width > 16384)) ||
        (height != null &&
            (!height.isFinite || height < 240 || height > 16384))) {
      throw ArgumentError('Window dimensions are outside the supported range.');
    }
    if (width != null) settings.lastWindowWidth = width;
    if (height != null) settings.lastWindowHeight = height;
    settings.lastWindowMaximized = maximized;
    await _saveSettings();
  }

  Future<void> updatePreventScreenSaverDuringPlayback(bool enabled) async {
    settings.preventScreenSaverDuringPlayback = enabled;
    await _saveSettings();
  }

  Future<void> updateAppThemePreference(AppThemePreference preference) async {
    settings.appThemePreference = preference;
    appThemePreference.value = preference;
    await _saveSettings();
  }

  Future<void> updateNavigatorHomeDirectory(String directoryPath) async {
    await updateNavigatorPreferences(
      homeDirectory: directoryPath,
      sidebarWidth: settings.navigatorSidebarWidth,
      opacityPercent: settings.navigatorOpacityPercent,
      fontScalePercent: settings.navigatorFontScalePercent,
      showDesktop: settings.navigatorShowDesktop,
      showDownloads: settings.navigatorShowDownloads,
      showVideos: settings.navigatorShowVideos,
      showMusic: settings.navigatorShowMusic,
      showPictures: settings.navigatorShowPictures,
      showDocuments: settings.navigatorShowDocuments,
      showSearch: settings.navigatorShowSearch,
      showMountedLocations: settings.navigatorShowMountedLocations,
      showAlbumSection: settings.navigatorShowAlbumSection,
      showUrlSection: settings.navigatorShowUrlSection,
      showMenuSection: settings.navigatorShowMenuSection,
      showSubtitleSection: settings.navigatorShowSubtitleSection,
      showRemoteSection: settings.navigatorShowRemoteSection,
      showBookmarkSection: settings.navigatorShowBookmarkSection,
      showCurrentFileSection: settings.navigatorShowCurrentFileSection,
      showChapterSection: settings.navigatorShowChapterSection,
      imagePreviewOnHover: settings.navigatorImagePreviewOnHover,
      autoSkipMatchingChapters: settings.navigatorAutoSkipMatchingChapters,
      chapterSkipKeywords: settings.navigatorChapterSkipKeywords,
      tileView: settings.navigatorTileView,
      detailsView: settings.navigatorDetailsView,
      thumbnailView: settings.navigatorThumbnailView,
      windowSizePreset: settings.navigatorWindowSizePreset,
      customSizePercent: settings.navigatorCustomSizePercent,
      backgroundColor: settings.navigatorBackgroundColor,
      sidebarColor: settings.navigatorSidebarColor,
      textColor: settings.navigatorTextColor,
      secondaryTextColor: settings.navigatorSecondaryTextColor,
      fontFamily: settings.navigatorFontFamily,
    );
  }

  Future<void> updateNavigatorPreferences({
    required String homeDirectory,
    required int sidebarWidth,
    required int opacityPercent,
    required int fontScalePercent,
    required bool showDesktop,
    required bool showDownloads,
    required bool showVideos,
    required bool showMusic,
    required bool showPictures,
    required bool showDocuments,
    required bool showSearch,
    required bool showMountedLocations,
    required bool showAlbumSection,
    required bool showUrlSection,
    required bool showMenuSection,
    required bool showSubtitleSection,
    required bool showRemoteSection,
    required bool showBookmarkSection,
    required bool showCurrentFileSection,
    required bool showChapterSection,
    required bool imagePreviewOnHover,
    required bool autoSkipMatchingChapters,
    required String chapterSkipKeywords,
    required bool tileView,
    required bool detailsView,
    required bool thumbnailView,
    required NavigatorWindowSizePreset windowSizePreset,
    required int customSizePercent,
    required int backgroundColor,
    required int sidebarColor,
    required int textColor,
    required int secondaryTextColor,
    required String fontFamily,
  }) async {
    if (sidebarWidth < Settings.minNavigatorSidebarWidth ||
        sidebarWidth > Settings.maxNavigatorSidebarWidth) {
      throw RangeError.range(
        sidebarWidth,
        Settings.minNavigatorSidebarWidth,
        Settings.maxNavigatorSidebarWidth,
        'sidebarWidth',
      );
    }
    if (opacityPercent < Settings.minNavigatorOpacityPercent ||
        opacityPercent > Settings.maxNavigatorOpacityPercent) {
      throw RangeError.range(
        opacityPercent,
        Settings.minNavigatorOpacityPercent,
        Settings.maxNavigatorOpacityPercent,
        'opacityPercent',
      );
    }
    if (fontScalePercent < Settings.minNavigatorFontScalePercent ||
        fontScalePercent > Settings.maxNavigatorFontScalePercent) {
      throw RangeError.range(
        fontScalePercent,
        Settings.minNavigatorFontScalePercent,
        Settings.maxNavigatorFontScalePercent,
        'fontScalePercent',
      );
    }
    if (customSizePercent < Settings.minNavigatorCustomSizePercent ||
        customSizePercent > Settings.maxNavigatorCustomSizePercent) {
      throw RangeError.range(
        customSizePercent,
        Settings.minNavigatorCustomSizePercent,
        Settings.maxNavigatorCustomSizePercent,
        'customSizePercent',
      );
    }
    final trimmedFontFamily = fontFamily.trim();
    if (trimmedFontFamily.length > Settings.maxNavigatorFontFamilyLength) {
      throw RangeError.range(
        trimmedFontFamily.length,
        0,
        Settings.maxNavigatorFontFamilyLength,
        'fontFamily.length',
      );
    }
    final trimmedChapterSkipKeywords = chapterSkipKeywords.trim();
    if (trimmedChapterSkipKeywords.length >
        Settings.maxNavigatorChapterSkipKeywordsLength) {
      throw RangeError.range(
        trimmedChapterSkipKeywords.length,
        0,
        Settings.maxNavigatorChapterSkipKeywordsLength,
        'chapterSkipKeywords.length',
      );
    }

    final trimmedPath = homeDirectory.trim();
    var validatedHomeDirectory = '';
    if (trimmedPath.isNotEmpty) {
      final directory = Directory(trimmedPath);
      if (!await directory.exists()) {
        throw ArgumentError.value(
          homeDirectory,
          'homeDirectory',
          'The navigator home folder does not exist.',
        );
      }
      validatedHomeDirectory = directory.absolute.path;
    }

    settings.navigatorHomeDirectory = validatedHomeDirectory;
    settings.navigatorSidebarWidth = sidebarWidth;
    settings.navigatorOpacityPercent = opacityPercent;
    settings.navigatorFontScalePercent = fontScalePercent;
    settings.navigatorShowDesktop = showDesktop;
    settings.navigatorShowDownloads = showDownloads;
    settings.navigatorShowVideos = showVideos;
    settings.navigatorShowMusic = showMusic;
    settings.navigatorShowPictures = showPictures;
    settings.navigatorShowDocuments = showDocuments;
    settings.navigatorShowSearch = showSearch;
    settings.navigatorShowMountedLocations = showMountedLocations;
    settings.navigatorShowAlbumSection = showAlbumSection;
    settings.navigatorShowUrlSection = showUrlSection;
    settings.navigatorShowMenuSection = showMenuSection;
    settings.navigatorShowSubtitleSection = showSubtitleSection;
    settings.navigatorShowRemoteSection = showRemoteSection;
    settings.navigatorShowBookmarkSection = showBookmarkSection;
    settings.navigatorShowCurrentFileSection = showCurrentFileSection;
    settings.navigatorShowChapterSection = showChapterSection;
    settings.navigatorImagePreviewOnHover = imagePreviewOnHover;
    settings.navigatorAutoSkipMatchingChapters = autoSkipMatchingChapters;
    settings.navigatorChapterSkipKeywords = trimmedChapterSkipKeywords;
    settings.navigatorTileView = tileView;
    settings.navigatorDetailsView = detailsView;
    settings.navigatorThumbnailView = thumbnailView;
    settings.navigatorWindowSizePreset = windowSizePreset;
    settings.navigatorCustomSizePercent = customSizePercent;
    settings.navigatorBackgroundColor = backgroundColor;
    settings.navigatorSidebarColor = sidebarColor;
    settings.navigatorTextColor = textColor;
    settings.navigatorSecondaryTextColor = secondaryTextColor;
    settings.navigatorFontFamily = trimmedFontFamily;
    await _saveSettings();
  }

  Future<void> updateUrlHistoryOptions({
    required bool rememberHistory,
    required bool autoPasteFromClipboard,
    required bool storeOnlyEnteredUrls,
  }) async {
    settings.rememberUrlHistory = rememberHistory;
    settings.autoPasteUrlFromClipboard = autoPasteFromClipboard;
    settings.storeOnlyEnteredUrls = storeOnlyEnteredUrls;
    await _saveSettings();
  }

  bool shouldRecordUrlHistory({required bool enteredByUser}) =>
      enteredByUser || !settings.storeOnlyEnteredUrls;

  Future<void> addUrlToHistory(String url) async {
    if (!settings.rememberUrlHistory) return;
    settings.urlHistory
      ..remove(url)
      ..insert(0, url);
    if (settings.urlHistory.length > 20) {
      settings.urlHistory.removeRange(20, settings.urlHistory.length);
    }
    await _saveSettings();
  }

  Future<void> removeUrlFromHistory(String url) async {
    if (!settings.urlHistory.remove(url)) return;
    await _saveSettings();
  }

  Future<void> clearUrlHistory() async {
    settings.urlHistory.clear();
    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoProcessing({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
    bool? colorControlsEnabled,
  }) async {
    settings.videoBrightness = brightness;
    settings.videoContrast = contrast;
    settings.videoSaturation = saturation;
    settings.videoHue = hue;
    if (colorControlsEnabled != null) {
      settings.videoColorControlsEnabled = colorControlsEnabled;
    }
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateCaptureSettings({
    required int area1X,
    required int area1Y,
    required int area1Width,
    required int area1Height,
    required int area2X,
    required int area2Y,
    required int area2Width,
    required int area2Height,
    required String outputDirectory,
    required bool pipEnabled,
    required int pipPrimaryArea,
    required int pipSizePercent,
    required int pipHorizontalPosition,
    required int pipVerticalPosition,
    int? liveScreenCaptureFrameRate,
    bool? liveScreenCaptureSmoothingEnabled,
    bool? liveScreenCaptureIncludeCursor,
    bool? liveScreenCaptureSplitEnabled,
  }) async {
    if (liveScreenCaptureFrameRate != null &&
        !Settings.liveScreenCaptureFrameRates.contains(
          liveScreenCaptureFrameRate,
        )) {
      throw ArgumentError.value(
        liveScreenCaptureFrameRate,
        'liveScreenCaptureFrameRate',
        'Unsupported live screen capture frame rate.',
      );
    }
    settings.captureArea1X = area1X;
    settings.captureArea1Y = area1Y;
    settings.captureArea1Width = area1Width;
    settings.captureArea1Height = area1Height;
    settings.captureArea2X = area2X;
    settings.captureArea2Y = area2Y;
    settings.captureArea2Width = area2Width;
    settings.captureArea2Height = area2Height;
    settings.captureOutputDirectory = outputDirectory;
    settings.capturePipEnabled = pipEnabled;
    settings.capturePipPrimaryArea = pipPrimaryArea;
    settings.capturePipSizePercent = pipSizePercent;
    settings.capturePipHorizontalPosition = pipHorizontalPosition;
    settings.capturePipVerticalPosition = pipVerticalPosition;
    if (liveScreenCaptureFrameRate != null) {
      settings.liveScreenCaptureFrameRate = liveScreenCaptureFrameRate;
    }
    if (liveScreenCaptureSmoothingEnabled != null) {
      settings.liveScreenCaptureSmoothingEnabled =
          liveScreenCaptureSmoothingEnabled;
    }
    if (liveScreenCaptureIncludeCursor != null) {
      settings.liveScreenCaptureIncludeCursor = liveScreenCaptureIncludeCursor;
    }
    if (liveScreenCaptureSplitEnabled != null) {
      settings.liveScreenCaptureSplitEnabled = liveScreenCaptureSplitEnabled;
    }
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateCapturePipPrimaryArea(int areaNumber) async {
    settings.capturePipPrimaryArea = areaNumber;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoFrameSequenceSettings({
    required int count,
    required int intervalMs,
    VideoFrameSequenceIntervalMode? intervalMode,
    int? intervalFrames,
    String? filenameTemplate,
  }) async {
    if (count < Settings.minVideoFrameSequenceCount ||
        count > Settings.maxVideoFrameSequenceCount) {
      throw RangeError.range(
        count,
        Settings.minVideoFrameSequenceCount,
        Settings.maxVideoFrameSequenceCount,
        'count',
      );
    }
    if (intervalMs < Settings.minVideoFrameSequenceIntervalMs ||
        intervalMs > Settings.maxVideoFrameSequenceIntervalMs) {
      throw RangeError.range(
        intervalMs,
        Settings.minVideoFrameSequenceIntervalMs,
        Settings.maxVideoFrameSequenceIntervalMs,
        'intervalMs',
      );
    }
    final nextIntervalFrames =
        intervalFrames ?? settings.videoFrameSequenceIntervalFrames;
    if (nextIntervalFrames < Settings.minVideoFrameSequenceIntervalFrames ||
        nextIntervalFrames > Settings.maxVideoFrameSequenceIntervalFrames) {
      throw RangeError.range(
        nextIntervalFrames,
        Settings.minVideoFrameSequenceIntervalFrames,
        Settings.maxVideoFrameSequenceIntervalFrames,
        'intervalFrames',
      );
    }
    final nextFilenameTemplate =
        filenameTemplate ?? settings.videoFrameSequenceFilenameTemplate;
    final templateError = videoFrameSequenceFilenameTemplateError(
      nextFilenameTemplate,
    );
    if (templateError != null) {
      throw ArgumentError.value(
        nextFilenameTemplate,
        'filenameTemplate',
        templateError,
      );
    }
    settings.videoFrameSequenceCount = count;
    settings.videoFrameSequenceIntervalMs = intervalMs;
    settings.videoFrameSequenceIntervalMode =
        intervalMode ?? settings.videoFrameSequenceIntervalMode;
    settings.videoFrameSequenceIntervalFrames = nextIntervalFrames;
    settings.videoFrameSequenceFilenameTemplate = nextFilenameTemplate;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoThumbnailSheetSettings({
    required int width,
    required int columns,
    required int margin,
    required bool showTimestamps,
    required bool showMediaName,
    required int labelFontSize,
    required bool boldLabels,
    required bool showPlayerMark,
  }) async {
    if (width < Settings.minVideoThumbnailSheetWidth ||
        width > Settings.maxVideoThumbnailSheetWidth) {
      throw RangeError.range(
        width,
        Settings.minVideoThumbnailSheetWidth,
        Settings.maxVideoThumbnailSheetWidth,
        'width',
      );
    }
    if (columns < Settings.minVideoThumbnailSheetColumns ||
        columns > Settings.maxVideoThumbnailSheetColumns) {
      throw RangeError.range(
        columns,
        Settings.minVideoThumbnailSheetColumns,
        Settings.maxVideoThumbnailSheetColumns,
        'columns',
      );
    }
    if (margin < Settings.minVideoThumbnailSheetMargin ||
        margin > Settings.maxVideoThumbnailSheetMargin) {
      throw RangeError.range(
        margin,
        Settings.minVideoThumbnailSheetMargin,
        Settings.maxVideoThumbnailSheetMargin,
        'margin',
      );
    }
    if (labelFontSize < Settings.minVideoThumbnailSheetFontSize ||
        labelFontSize > Settings.maxVideoThumbnailSheetFontSize) {
      throw RangeError.range(
        labelFontSize,
        Settings.minVideoThumbnailSheetFontSize,
        Settings.maxVideoThumbnailSheetFontSize,
        'labelFontSize',
      );
    }
    if (width - (columns + 1) * margin <
        columns * Settings.minVideoThumbnailFrameWidth) {
      throw ArgumentError(
        'The selected width, columns and margin leave frames too narrow.',
      );
    }
    settings.videoThumbnailSheetWidth = width;
    settings.videoThumbnailSheetColumns = columns;
    settings.videoThumbnailSheetMargin = margin;
    settings.videoThumbnailSheetShowTimestamps = showTimestamps;
    settings.videoThumbnailSheetShowMediaName = showMediaName;
    settings.videoThumbnailSheetLabelFontSize = labelFontSize;
    settings.videoThumbnailSheetBoldLabels = boldLabels;
    settings.videoThumbnailSheetShowPlayerMark = showPlayerMark;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoFrameImageFormat(VideoFrameImageFormat format) async {
    settings.videoFrameImageFormat = format;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }
}
