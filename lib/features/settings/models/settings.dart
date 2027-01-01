import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/helpers/video_frame_sequence_filename.dart';
import 'package:rein_player/utils/localization/app_languages.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/section_repeat_preferences.dart';
import 'package:rein_player/features/settings/models/playback_skip_interval.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/features/settings/models/window_size_configuration.dart';

class Settings {
  static const minDiscBluRayMinimumTitleLengthSeconds = 0;
  static const maxDiscBluRayMinimumTitleLengthSeconds = 3600;
  static const defaultDiscBluRayMinimumTitleLengthSeconds = 0;
  static const minVideoFrameSequenceCount = 1;
  static const maxVideoFrameSequenceCount = 30;
  static const defaultVideoFrameSequenceCount = 5;
  static const minVideoFrameSequenceIntervalMs = 100;
  static const maxVideoFrameSequenceIntervalMs = 5000;
  static const defaultVideoFrameSequenceIntervalMs = 700;
  static const minVideoFrameSequenceIntervalFrames = 1;
  static const maxVideoFrameSequenceIntervalFrames = 300;
  static const defaultVideoFrameSequenceIntervalFrames = 30;
  static const defaultVideoThumbnailSheetWidth = 1472;
  static const minVideoThumbnailSheetWidth = 320;
  static const maxVideoThumbnailSheetWidth = 4096;
  static const defaultVideoThumbnailSheetColumns = 3;
  static const minVideoThumbnailSheetColumns = 1;
  static const maxVideoThumbnailSheetColumns = 6;
  static const defaultVideoThumbnailSheetMargin = 8;
  static const minVideoThumbnailSheetMargin = 0;
  static const maxVideoThumbnailSheetMargin = 64;
  static const minVideoThumbnailFrameWidth = 80;
  static const minVideoThumbnailSheetFontSize = 8;
  static const maxVideoThumbnailSheetFontSize = 32;
  static const defaultVideoThumbnailSheetFontSize = 14;
  static const minVideoResizeDimension = 16;
  static const maxVideoResizeDimension = 8192;
  static const defaultVideoResizeWidth = 1280;
  static const defaultVideoResizeHeight = 720;
  static const minMpvVideoEffectStrengthPercent = 0;
  static const maxMpvVideoEffectStrengthPercent = 200;
  static const defaultMpvVideoEffectStrengthPercent = 100;
  static const minVideoSdrLuminanceNits = 50;
  static const maxVideoSdrLuminanceNits = 300;
  static const defaultVideoSdrLuminanceNits = 100;
  static const minAudioSyncMs = -5000;
  static const maxAudioSyncMs = 5000;
  static const defaultAudioSyncMs = 0;
  static const minAudioBalancePercent = 0;
  static const maxAudioBalancePercent = 200;
  static const defaultAudioBalancePercent = 100;
  static const minAudioPitchPercent = 50;
  static const maxAudioPitchPercent = 200;
  static const defaultAudioPitchPercent = 100;
  static const maxMpvCustomFilterLength = 4096;
  static const maxPlayerIdleLogoFileBytes = 16 * 1024 * 1024;
  static const minVideoPanScanZoom = 0.0;
  static const maxVideoPanScanZoom = 1.0;
  static const defaultVideoPanScanZoom = 0.0;
  static const minVideoPanScanOffset = -1.0;
  static const maxVideoPanScanOffset = 1.0;
  static const defaultVideoPanScanOffset = 0.0;
  static const minNavigatorSidebarWidth = 120;
  static const maxNavigatorSidebarWidth = 440;
  static const defaultNavigatorSidebarWidth = 235;
  static const minNavigatorOpacityPercent = 10;
  static const maxNavigatorOpacityPercent = 100;
  static const defaultNavigatorOpacityPercent = 100;
  static const minNavigatorFontScalePercent = 75;
  static const maxNavigatorFontScalePercent = 150;
  static const defaultNavigatorFontScalePercent = 100;
  static const minNavigatorCustomSizePercent = 40;
  static const maxNavigatorCustomSizePercent = 100;
  static const defaultNavigatorCustomSizePercent = 80;
  static const defaultNavigatorBackgroundColor = 0xFF1D1D1D;
  static const defaultNavigatorSidebarColor = defaultNavigatorBackgroundColor;
  static const defaultNavigatorTextColor = 0xFFFFFFFF;
  static const defaultNavigatorSecondaryTextColor = 0xFFB0B0B0;
  static const defaultNavigatorChapterSkipKeywords =
      'intro, opening, recap, outro, credits';
  static const maxNavigatorFontFamilyLength = 100;
  static const maxNavigatorChapterSkipKeywordsLength = 512;
  static const defaultLiveScreenCaptureFrameRate = 30;
  static const liveScreenCaptureFrameRates = [
    1,
    5,
    10,
    15,
    20,
    24,
    25,
    29,
    30,
    35,
    40,
    45,
    50,
    55,
    60,
  ];

  bool isSubtitleEnabled;
  SubtitleAutoLoadMode subtitleAutoLoadMode;
  String subtitlePreferredLanguages;
  String subtitleCodepage;
  String discPreferredAudioLanguages;
  bool discSubtitlesEnabled;
  DiscResumeBehavior discResumeBehavior;
  int discBluRayMinimumTitleLengthSeconds;
  bool discSelectMainBluRayPlaylist;
  bool discPromptForBluRayPlaylist;
  List<String> subtitleSearchPaths;
  bool subtitleAutoReload;
  PlaylistType playlistType;
  DoubleClickAction doubleClickAction;
  MouseClickAction mouseClickAction;
  MouseWheelAction mouseWheelAction;
  bool touchGesturesEnabled;
  bool touchGesturesOnlyDuringPlayback;
  PlaylistLoadBehavior playlistLoadBehavior;
  PlaylistEndBehavior playlistEndBehavior;
  PlaybackRepeatMode playbackRepeatMode;
  double playbackSpeed;
  bool keepPlaybackSpeedChanges;
  bool shufflePlayback;
  int skipIntroSeconds;
  int skipOutroSeconds;
  bool skipFeatureEnabled;
  List<PlaybackSkipInterval> playbackSkipIntervals;
  bool rememberVideoPlaybackPositions;
  bool rememberAudioPlaybackPositions;
  bool showBookmarkMarkers;
  bool showBookmarkListInMenu;
  bool promptBeforeAddingBookmark;
  bool deleteBookmarkAfterJump;
  bool bookmarkThumbnailView;
  bool autoLoadExternalAudio;
  bool bookmarkPbfStorage;
  AudioTimeStretchMode audioTimeStretchMode;
  bool hideMouseCursorDuringPlayback;
  String playerIdleLogoPath;
  SkinLogoPosition playerIdleLogoPosition;
  StayOnTopMode stayOnTopMode;
  bool seamlessPlayback;
  int abQuickRepeatIntervalMs;
  SectionRepeatPreferences subtitleSectionRepeatPreferences;
  SectionRepeatPreferences markedSectionRepeatPreferences;
  bool pauseWhenSeekingWithMouse;
  bool showSeekThumbnailPreview;
  bool showSeekTimeTooltip;
  PlaybackBackendKind playbackBackend;
  String mpvAudioOutputDevice;
  String gstreamerAudioOutputDevice;
  String vlcAudioOutputDevice;
  bool audioEqualizerEnabled;
  String audioEqualizerPreset;
  List<double> audioEqualizerGains;
  AudioChannelMode audioChannelMode;
  int audioSyncMs;
  int audioLeftBalancePercent;
  int audioRightBalancePercent;
  AudioOutputLayout audioOutputLayout;
  AudioSampleRateMode audioSampleRateMode;
  bool audioVoiceRemovalEnabled;
  bool audioVoiceEmphasisEnabled;
  int audioPitchPercent;
  String mpvCustomVideoFilter;
  String mpvCustomAudioFilter;
  bool mpvCustomVideoFilterEnabled;
  bool mpvCustomAudioFilterEnabled;
  bool mpvHardwareDecodingEnabled;
  GStreamerVideoSink gstreamerVideoSink;
  GStreamerVideoShader gstreamerVideoShader;
  String gstreamerVideoShaderPath;
  List<String> gstreamerVideoShaderStackPaths;
  List<String> gstreamerVideoPostResizeShaderStackPaths;
  VideoTransform videoTransform;
  VideoCropAspect videoCropAspect;
  int videoCropLeft;
  int videoCropRight;
  int videoCropTop;
  int videoCropBottom;
  int videoBottomMarginPercent;
  bool videoBottomMarginSubtitleOnly;
  VideoDisplayScalingQuality videoDisplayScalingQuality;
  VideoResizeCondition videoResizeCondition;
  int videoResizeWidth;
  int videoResizeHeight;
  VideoResizer videoResizer;
  double videoPanScanZoom;
  double videoPanScanX;
  double videoPanScanY;
  FrameSizeConfiguration frameSizeConfiguration;
  AspectRatioConfiguration aspectRatioConfiguration;
  WindowSizeConfiguration windowSizeConfiguration;
  FfmpegVideoRecordingCodec ffmpegVideoRecordingCodec;
  FfmpegRecordingSegmentDuration ffmpegRecordingSegmentDuration;
  bool ffmpegAudioOnlyRecording;
  bool videoDeinterlaceEnabled;
  double videoGamma;
  double videoEffectSigma;
  VideoStereoLayout videoStereoLayout;
  VideoStereoEye videoStereoEye;
  MpvStereoOutput mpvStereoOutput;
  bool videoStereoSwapEyes;
  bool video360Enabled;
  bool video360AutoDetect;
  Video360Projection video360Projection;
  int video360Yaw;
  int video360Pitch;
  bool videoHdrToneMappingEnabled;
  bool videoHdrToneMappingAutoDetect;
  bool mpvHdr10PlusToneMappingEnabled;
  bool mpvYcgcoConversionEnabled;
  int videoSdrLuminanceNits;
  MpvVideoEffect mpvVideoEffect;
  List<MpvVideoEffect> mpvVideoEffectStack;
  int mpvVideoEffectStrengthPercent;
  String mpvVapourSynthScriptPath;
  String mpvIccProfilePath;
  double videoBrightness;
  double videoContrast;
  double videoSaturation;
  double videoHue;
  bool videoColorControlsEnabled;
  int captureArea1X;
  int captureArea1Y;
  int captureArea1Width;
  int captureArea1Height;
  int captureArea2X;
  int captureArea2Y;
  int captureArea2Width;
  int captureArea2Height;
  String captureOutputDirectory;
  bool capturePipEnabled;
  int capturePipPrimaryArea;
  int capturePipSizePercent;
  int capturePipHorizontalPosition;
  int capturePipVerticalPosition;
  int liveScreenCaptureFrameRate;
  bool liveScreenCaptureSmoothingEnabled;
  bool liveScreenCaptureIncludeCursor;
  bool liveScreenCaptureSplitEnabled;
  int videoFrameSequenceCount;
  int videoFrameSequenceIntervalMs;
  VideoFrameSequenceIntervalMode videoFrameSequenceIntervalMode;
  int videoFrameSequenceIntervalFrames;
  String videoFrameSequenceFilenameTemplate;
  VideoFrameImageFormat videoFrameImageFormat;
  int videoThumbnailSheetWidth;
  int videoThumbnailSheetColumns;
  int videoThumbnailSheetMargin;
  bool videoThumbnailSheetShowTimestamps;
  bool videoThumbnailSheetShowMediaName;
  int videoThumbnailSheetLabelFontSize;
  bool videoThumbnailSheetBoldLabels;
  bool videoThumbnailSheetShowPlayerMark;
  AppLanguage language;
  OpenFileFilter openFileFilter;
  DefaultOpenAction defaultOpenAction;
  List<String> urlHistory;
  bool rememberUrlHistory;
  bool autoPasteUrlFromClipboard;
  bool storeOnlyEnteredUrls;
  String lastOpenedLocalMediaPath;
  bool playLastLocalMediaAtStartup;
  bool pauseOnWindowMinimize;
  bool pauseOnWindowFocusLost;
  bool restoreLastWindowState;
  double lastWindowWidth;
  double lastWindowHeight;
  bool lastWindowMaximized;
  bool checkUpdatesAtStartup;
  bool preventScreenSaverDuringPlayback;
  bool systemMediaControlsEnabled;
  bool trayIconEnabled;
  bool globalMediaShortcutsEnabled;
  AppThemePreference appThemePreference;
  String navigatorHomeDirectory;
  int navigatorSidebarWidth;
  int navigatorOpacityPercent;
  int navigatorFontScalePercent;
  bool navigatorShowDesktop;
  bool navigatorShowDownloads;
  bool navigatorShowVideos;
  bool navigatorShowMusic;
  bool navigatorShowPictures;
  bool navigatorShowDocuments;
  bool navigatorShowSearch;
  bool navigatorShowMountedLocations;
  bool navigatorShowAlbumSection;
  bool navigatorShowUrlSection;
  bool navigatorShowMenuSection;
  bool navigatorShowSubtitleSection;
  bool navigatorShowRemoteSection;
  bool navigatorShowBookmarkSection;
  bool navigatorShowCurrentFileSection;
  bool navigatorShowChapterSection;
  bool navigatorImagePreviewOnHover;
  bool navigatorAutoSkipMatchingChapters;
  String navigatorChapterSkipKeywords;
  bool navigatorTileView;
  bool navigatorDetailsView;
  bool navigatorThumbnailView;
  NavigatorWindowSizePreset navigatorWindowSizePreset;
  int navigatorCustomSizePercent;
  int navigatorBackgroundColor;
  int navigatorSidebarColor;
  int navigatorTextColor;
  int navigatorSecondaryTextColor;
  String navigatorFontFamily;

  Settings({
    this.isSubtitleEnabled = true,
    this.subtitleAutoLoadMode = SubtitleAutoLoadMode.fuzzy,
    this.subtitlePreferredLanguages = '',
    this.subtitleCodepage = 'auto',
    this.discPreferredAudioLanguages = '',
    this.discSubtitlesEnabled = true,
    this.discResumeBehavior = DiscResumeBehavior.resumeAutomatically,
    this.discBluRayMinimumTitleLengthSeconds =
        defaultDiscBluRayMinimumTitleLengthSeconds,
    this.discSelectMainBluRayPlaylist = false,
    this.discPromptForBluRayPlaylist = false,
    this.subtitleSearchPaths = const [],
    this.subtitleAutoReload = false,
    this.playlistType = PlaylistType.defaultPlaylistType,
    this.doubleClickAction = DoubleClickAction.toggleWindowSize,
    this.mouseClickAction = MouseClickAction.switchToPlayer,
    this.mouseWheelAction = MouseWheelAction.volume,
    this.touchGesturesEnabled = false,
    this.touchGesturesOnlyDuringPlayback = true,
    this.playlistLoadBehavior = PlaylistLoadBehavior.clearAndReplace,
    this.playlistEndBehavior = PlaylistEndBehavior.showHomeScreen,
    this.playbackRepeatMode = PlaybackRepeatMode.off,
    this.playbackSpeed = 1.0,
    this.keepPlaybackSpeedChanges = false,
    this.shufflePlayback = false,
    this.skipIntroSeconds = 0,
    this.skipOutroSeconds = 0,
    this.skipFeatureEnabled = true,
    this.playbackSkipIntervals = const [],
    this.rememberVideoPlaybackPositions = true,
    this.rememberAudioPlaybackPositions = false,
    this.showBookmarkMarkers = false,
    this.showBookmarkListInMenu = true,
    this.promptBeforeAddingBookmark = false,
    this.deleteBookmarkAfterJump = false,
    this.bookmarkThumbnailView = false,
    this.autoLoadExternalAudio = false,
    this.bookmarkPbfStorage = false,
    this.audioTimeStretchMode = AudioTimeStretchMode.preservePitch,
    this.hideMouseCursorDuringPlayback = false,
    this.playerIdleLogoPath = '',
    this.playerIdleLogoPosition = SkinLogoPosition.center,
    this.stayOnTopMode = StayOnTopMode.never,
    this.seamlessPlayback = false,
    this.abQuickRepeatIntervalMs = 5000,
    this.subtitleSectionRepeatPreferences = const SectionRepeatPreferences(),
    this.markedSectionRepeatPreferences = const SectionRepeatPreferences(),
    this.pauseWhenSeekingWithMouse = false,
    this.showSeekThumbnailPreview = true,
    this.showSeekTimeTooltip = true,
    this.playbackBackend = PlaybackBackendKind.mpv,
    this.mpvAudioOutputDevice = 'auto',
    this.gstreamerAudioOutputDevice = '',
    this.vlcAudioOutputDevice = '',
    this.audioEqualizerEnabled = false,
    this.audioEqualizerPreset = 'default',
    this.audioEqualizerGains = const [
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
      0,
    ],
    this.audioChannelMode = AudioChannelMode.both,
    this.audioSyncMs = defaultAudioSyncMs,
    this.audioLeftBalancePercent = defaultAudioBalancePercent,
    this.audioRightBalancePercent = defaultAudioBalancePercent,
    this.audioOutputLayout = AudioOutputLayout.sameAsInput,
    this.audioSampleRateMode = AudioSampleRateMode.sameAsInput,
    this.audioVoiceRemovalEnabled = false,
    this.audioVoiceEmphasisEnabled = false,
    this.audioPitchPercent = defaultAudioPitchPercent,
    this.mpvCustomVideoFilter = '',
    this.mpvCustomAudioFilter = '',
    this.mpvCustomVideoFilterEnabled = true,
    this.mpvCustomAudioFilterEnabled = true,
    this.mpvHardwareDecodingEnabled = false,
    this.gstreamerVideoSink = GStreamerVideoSink.flutterTexture,
    this.gstreamerVideoShader = GStreamerVideoShader.off,
    this.gstreamerVideoShaderPath = '',
    this.gstreamerVideoShaderStackPaths = const [],
    this.gstreamerVideoPostResizeShaderStackPaths = const [],
    this.videoTransform = VideoTransform.identity,
    this.videoCropAspect = VideoCropAspect.original,
    this.videoCropLeft = 0,
    this.videoCropRight = 0,
    this.videoCropTop = 0,
    this.videoCropBottom = 0,
    this.videoBottomMarginPercent = 0,
    this.videoBottomMarginSubtitleOnly = false,
    this.videoDisplayScalingQuality = VideoDisplayScalingQuality.backendDefault,
    this.videoResizeCondition = VideoResizeCondition.never,
    this.videoResizeWidth = defaultVideoResizeWidth,
    this.videoResizeHeight = defaultVideoResizeHeight,
    this.videoResizer = VideoResizer.backendDefault,
    this.videoPanScanZoom = defaultVideoPanScanZoom,
    this.videoPanScanX = defaultVideoPanScanOffset,
    this.videoPanScanY = defaultVideoPanScanOffset,
    this.frameSizeConfiguration = FrameSizeConfiguration.defaultValue,
    this.aspectRatioConfiguration = AspectRatioConfiguration.defaultValue,
    this.windowSizeConfiguration = WindowSizeConfiguration.defaultValue,
    this.ffmpegVideoRecordingCodec = FfmpegVideoRecordingCodec.streamCopy,
    this.ffmpegRecordingSegmentDuration = FfmpegRecordingSegmentDuration.off,
    this.ffmpegAudioOnlyRecording = false,
    this.videoDeinterlaceEnabled = false,
    this.videoGamma = 1,
    this.videoEffectSigma = 0,
    this.videoStereoLayout = VideoStereoLayout.disabled,
    this.videoStereoEye = VideoStereoEye.left,
    this.mpvStereoOutput = MpvStereoOutput.mono,
    this.videoStereoSwapEyes = false,
    this.video360Enabled = false,
    this.video360AutoDetect = false,
    this.video360Projection = Video360Projection.equirectangular,
    this.video360Yaw = 0,
    this.video360Pitch = 0,
    this.videoHdrToneMappingEnabled = false,
    this.videoHdrToneMappingAutoDetect = false,
    this.mpvHdr10PlusToneMappingEnabled = false,
    this.mpvYcgcoConversionEnabled = false,
    this.videoSdrLuminanceNits = defaultVideoSdrLuminanceNits,
    this.mpvVideoEffect = MpvVideoEffect.none,
    this.mpvVideoEffectStack = const [],
    this.mpvVideoEffectStrengthPercent = defaultMpvVideoEffectStrengthPercent,
    this.mpvVapourSynthScriptPath = '',
    this.mpvIccProfilePath = '',
    this.videoBrightness = 0,
    this.videoContrast = 0,
    this.videoSaturation = 0,
    this.videoHue = 0,
    this.videoColorControlsEnabled = true,
    this.captureArea1X = 0,
    this.captureArea1Y = 0,
    this.captureArea1Width = 0,
    this.captureArea1Height = 0,
    this.captureArea2X = 0,
    this.captureArea2Y = 0,
    this.captureArea2Width = 0,
    this.captureArea2Height = 0,
    this.captureOutputDirectory = '',
    this.capturePipEnabled = false,
    this.capturePipPrimaryArea = 1,
    this.capturePipSizePercent = 50,
    this.capturePipHorizontalPosition = 50,
    this.capturePipVerticalPosition = 50,
    this.liveScreenCaptureFrameRate = defaultLiveScreenCaptureFrameRate,
    this.liveScreenCaptureSmoothingEnabled = false,
    this.liveScreenCaptureIncludeCursor = true,
    this.liveScreenCaptureSplitEnabled = false,
    this.videoFrameSequenceCount = defaultVideoFrameSequenceCount,
    this.videoFrameSequenceIntervalMs = defaultVideoFrameSequenceIntervalMs,
    this.videoFrameSequenceIntervalMode =
        VideoFrameSequenceIntervalMode.milliseconds,
    this.videoFrameSequenceIntervalFrames =
        defaultVideoFrameSequenceIntervalFrames,
    this.videoFrameSequenceFilenameTemplate = '',
    this.videoFrameImageFormat = VideoFrameImageFormat.png,
    this.videoThumbnailSheetWidth = defaultVideoThumbnailSheetWidth,
    this.videoThumbnailSheetColumns = defaultVideoThumbnailSheetColumns,
    this.videoThumbnailSheetMargin = defaultVideoThumbnailSheetMargin,
    this.videoThumbnailSheetShowTimestamps = true,
    this.videoThumbnailSheetShowMediaName = false,
    this.videoThumbnailSheetLabelFontSize = defaultVideoThumbnailSheetFontSize,
    this.videoThumbnailSheetBoldLabels = false,
    this.videoThumbnailSheetShowPlayerMark = false,
    this.language = AppLanguage.english,
    this.openFileFilter = OpenFileFilter.supported,
    this.defaultOpenAction = DefaultOpenAction.files,
    this.urlHistory = const [],
    this.rememberUrlHistory = true,
    this.autoPasteUrlFromClipboard = false,
    this.storeOnlyEnteredUrls = false,
    this.lastOpenedLocalMediaPath = '',
    this.playLastLocalMediaAtStartup = false,
    this.pauseOnWindowMinimize = false,
    this.pauseOnWindowFocusLost = false,
    this.restoreLastWindowState = false,
    this.lastWindowWidth = 1280,
    this.lastWindowHeight = 720,
    this.lastWindowMaximized = false,
    this.checkUpdatesAtStartup = true,
    this.preventScreenSaverDuringPlayback = false,
    this.systemMediaControlsEnabled = false,
    this.trayIconEnabled = false,
    this.globalMediaShortcutsEnabled = false,
    this.appThemePreference = AppThemePreference.dark,
    this.navigatorHomeDirectory = '',
    this.navigatorSidebarWidth = defaultNavigatorSidebarWidth,
    this.navigatorOpacityPercent = defaultNavigatorOpacityPercent,
    this.navigatorFontScalePercent = defaultNavigatorFontScalePercent,
    this.navigatorShowDesktop = true,
    this.navigatorShowDownloads = true,
    this.navigatorShowVideos = true,
    this.navigatorShowMusic = true,
    this.navigatorShowPictures = true,
    this.navigatorShowDocuments = true,
    this.navigatorShowSearch = true,
    this.navigatorShowMountedLocations = true,
    this.navigatorShowAlbumSection = true,
    this.navigatorShowUrlSection = true,
    this.navigatorShowMenuSection = true,
    this.navigatorShowSubtitleSection = true,
    this.navigatorShowRemoteSection = true,
    this.navigatorShowBookmarkSection = true,
    this.navigatorShowCurrentFileSection = true,
    this.navigatorShowChapterSection = true,
    this.navigatorImagePreviewOnHover = false,
    this.navigatorAutoSkipMatchingChapters = false,
    this.navigatorChapterSkipKeywords = defaultNavigatorChapterSkipKeywords,
    this.navigatorTileView = false,
    this.navigatorDetailsView = false,
    this.navigatorThumbnailView = false,
    this.navigatorWindowSizePreset = NavigatorWindowSizePreset.automatic,
    this.navigatorCustomSizePercent = defaultNavigatorCustomSizePercent,
    this.navigatorBackgroundColor = defaultNavigatorBackgroundColor,
    this.navigatorSidebarColor = defaultNavigatorSidebarColor,
    this.navigatorTextColor = defaultNavigatorTextColor,
    this.navigatorSecondaryTextColor = defaultNavigatorSecondaryTextColor,
    this.navigatorFontFamily = '',
  });

  static int _readLiveScreenCaptureFrameRate(Object? value) {
    if (value is! num ||
        !value.isFinite ||
        value % 1 != 0 ||
        !liveScreenCaptureFrameRates.contains(value.toInt())) {
      return defaultLiveScreenCaptureFrameRate;
    }
    return value.toInt();
  }

  factory Settings.fromJson(Map<String, dynamic> json) {
    PlaylistType savedPlaylistType = PlaylistType.values.byName(
        json[RpKeysConstants.playlistTypeStorageKey] ??
            PlaylistType.defaultPlaylistType.name);

    DoubleClickAction savedDoubleClickAction = DoubleClickAction.values.byName(
        json[RpKeysConstants.doubleClickActionKey] ??
            DoubleClickAction.toggleWindowSize.name);

    PlaylistLoadBehavior savedPlaylistLoadBehavior = PlaylistLoadBehavior.values
        .byName(json[RpKeysConstants.playlistLoadBehaviorKey] ??
            PlaylistLoadBehavior.clearAndReplace.name);

    PlaylistEndBehavior savedPlaylistEndBehavior = PlaylistEndBehavior.values
        .byName(json[RpKeysConstants.playlistEndBehaviorKey] ??
            PlaylistEndBehavior.showHomeScreen.name);

    final playbackRepeatMode = _enumSetting(
      PlaybackRepeatMode.values,
      json[RpKeysConstants.playbackRepeatModeKey],
      PlaybackRepeatMode.off,
    );

    PlaybackBackendKind savedPlaybackBackend = PlaybackBackendKind.values
        .byName(json[RpKeysConstants.playbackBackendKey] ??
            PlaybackBackendKind.mpv.name);
    final savedMpvVideoEffect = _enumSetting(
      MpvVideoEffect.values,
      json[RpKeysConstants.mpvVideoEffectKey],
      MpvVideoEffect.none,
    );
    final thumbnailWidth = _boundedIntegerSetting(
      json[RpKeysConstants.videoThumbnailSheetWidthKey],
      min: minVideoThumbnailSheetWidth,
      max: maxVideoThumbnailSheetWidth,
      fallback: defaultVideoThumbnailSheetWidth,
    );
    final thumbnailColumns = _boundedIntegerSetting(
      json[RpKeysConstants.videoThumbnailSheetColumnsKey],
      min: minVideoThumbnailSheetColumns,
      max: maxVideoThumbnailSheetColumns,
      fallback: defaultVideoThumbnailSheetColumns,
    );
    final thumbnailMargin = _boundedIntegerSetting(
      json[RpKeysConstants.videoThumbnailSheetMarginKey],
      min: minVideoThumbnailSheetMargin,
      max: maxVideoThumbnailSheetMargin,
      fallback: defaultVideoThumbnailSheetMargin,
    );
    final thumbnailLayoutIsValid =
        thumbnailWidth - (thumbnailColumns + 1) * thumbnailMargin >=
            thumbnailColumns * minVideoThumbnailFrameWidth;
    final savedSequenceFilenameTemplate =
        json[RpKeysConstants.videoFrameSequenceFilenameTemplateKey];

    return Settings(
      isSubtitleEnabled:
          json[RpKeysConstants.subtitleEnabledStorageKey] as bool? ?? false,
      subtitleAutoLoadMode: _enumSetting(
        SubtitleAutoLoadMode.values,
        json[RpKeysConstants.subtitleAutoLoadModeKey],
        SubtitleAutoLoadMode.fuzzy,
      ),
      subtitlePreferredLanguages:
          json[RpKeysConstants.subtitlePreferredLanguagesKey] as String? ?? '',
      subtitleCodepage:
          json[RpKeysConstants.subtitleCodepageKey] as String? ?? 'auto',
      discPreferredAudioLanguages:
          json[RpKeysConstants.discPreferredAudioLanguagesKey] as String? ?? '',
      discSubtitlesEnabled:
          json[RpKeysConstants.discSubtitlesEnabledKey] as bool? ??
              json[RpKeysConstants.subtitleEnabledStorageKey] as bool? ??
              false,
      discResumeBehavior: _enumSetting(
        DiscResumeBehavior.values,
        json[RpKeysConstants.discResumeBehaviorKey],
        DiscResumeBehavior.resumeAutomatically,
      ),
      discBluRayMinimumTitleLengthSeconds: _boundedIntegerSetting(
        json[RpKeysConstants.discBluRayMinimumTitleLengthSecondsKey],
        min: minDiscBluRayMinimumTitleLengthSeconds,
        max: maxDiscBluRayMinimumTitleLengthSeconds,
        fallback: defaultDiscBluRayMinimumTitleLengthSeconds,
      ),
      discSelectMainBluRayPlaylist:
          json[RpKeysConstants.discSelectMainBluRayPlaylistKey] as bool? ??
              false,
      discPromptForBluRayPlaylist:
          json[RpKeysConstants.discPromptForBluRayPlaylistKey] as bool? ??
              false,
      subtitleSearchPaths:
          (json[RpKeysConstants.subtitleSearchPathsKey] as List<dynamic>?)
                  ?.whereType<String>()
                  .toList() ??
              const [],
      subtitleAutoReload:
          json[RpKeysConstants.subtitleAutoReloadKey] as bool? ?? false,
      playlistType: savedPlaylistType,
      doubleClickAction: savedDoubleClickAction,
      mouseClickAction: _enumSetting(
        MouseClickAction.values,
        json[RpKeysConstants.mouseClickActionKey],
        MouseClickAction.switchToPlayer,
      ),
      mouseWheelAction: _enumSetting(
        MouseWheelAction.values,
        json[RpKeysConstants.mouseWheelActionKey],
        MouseWheelAction.volume,
      ),
      touchGesturesEnabled:
          json[RpKeysConstants.touchGesturesEnabledKey] as bool? ?? false,
      touchGesturesOnlyDuringPlayback:
          json[RpKeysConstants.touchGesturesOnlyDuringPlaybackKey] as bool? ??
              true,
      playlistLoadBehavior: savedPlaylistLoadBehavior,
      playlistEndBehavior: savedPlaylistEndBehavior,
      playbackRepeatMode: playbackRepeatMode,
      playbackSpeed: _boundedDoubleSetting(
        json[RpKeysConstants.playbackSpeedKey],
        min: 0.25,
        max: 2.0,
        fallback: 1.0,
      ),
      keepPlaybackSpeedChanges:
          json[RpKeysConstants.keepPlaybackSpeedChangesKey] as bool? ?? false,
      shufflePlayback:
          json[RpKeysConstants.shufflePlaybackKey] as bool? ?? false,
      skipIntroSeconds: _nonNegativeSeconds(
        json[RpKeysConstants.skipIntroSecondsKey],
      ),
      skipOutroSeconds: _nonNegativeSeconds(
        json[RpKeysConstants.skipOutroSecondsKey],
      ),
      skipFeatureEnabled:
          json[RpKeysConstants.skipFeatureEnabledKey] as bool? ?? true,
      playbackSkipIntervals: _decodePlaybackSkipIntervals(
        json[RpKeysConstants.playbackSkipIntervalsKey],
      ),
      rememberVideoPlaybackPositions:
          json[RpKeysConstants.rememberVideoPlaybackPositionsKey] as bool? ??
              true,
      rememberAudioPlaybackPositions:
          json[RpKeysConstants.rememberAudioPlaybackPositionsKey] as bool? ??
              false,
      showBookmarkMarkers:
          json[RpKeysConstants.showBookmarkMarkersKey] as bool? ?? false,
      showBookmarkListInMenu:
          json[RpKeysConstants.showBookmarkListInMenuKey] as bool? ?? true,
      promptBeforeAddingBookmark:
          json[RpKeysConstants.promptBeforeAddingBookmarkKey] as bool? ?? false,
      deleteBookmarkAfterJump:
          json[RpKeysConstants.deleteBookmarkAfterJumpKey] as bool? ?? false,
      bookmarkThumbnailView:
          json[RpKeysConstants.bookmarkThumbnailViewKey] as bool? ?? false,
      autoLoadExternalAudio:
          json[RpKeysConstants.autoLoadExternalAudioKey] as bool? ?? false,
      bookmarkPbfStorage:
          json[RpKeysConstants.bookmarkPbfStorageKey] as bool? ?? false,
      audioTimeStretchMode: _enumSetting(
        AudioTimeStretchMode.values,
        json[RpKeysConstants.audioTimeStretchModeKey],
        AudioTimeStretchMode.preservePitch,
      ),
      hideMouseCursorDuringPlayback:
          json[RpKeysConstants.hideMouseCursorDuringPlaybackKey] as bool? ??
              false,
      playerIdleLogoPath:
          json[RpKeysConstants.playerIdleLogoPathKey] as String? ?? '',
      playerIdleLogoPosition: _enumSetting(
        SkinLogoPosition.values,
        json[RpKeysConstants.playerIdleLogoPositionKey],
        SkinLogoPosition.center,
      ),
      stayOnTopMode: _enumSetting(
        StayOnTopMode.values,
        json[RpKeysConstants.stayOnTopModeKey],
        StayOnTopMode.never,
      ),
      seamlessPlayback:
          json[RpKeysConstants.seamlessPlaybackKey] as bool? ?? false,
      abQuickRepeatIntervalMs: _boundedIntegerSetting(
        json[RpKeysConstants.abQuickRepeatIntervalMsKey],
        min: 100,
        max: 600000,
        fallback: 5000,
      ),
      subtitleSectionRepeatPreferences: SectionRepeatPreferences.fromJson(
        json[RpKeysConstants.subtitleSectionRepeatPreferencesKey],
      ),
      markedSectionRepeatPreferences: SectionRepeatPreferences.fromJson(
        json[RpKeysConstants.markedSectionRepeatPreferencesKey],
      ),
      pauseWhenSeekingWithMouse:
          json[RpKeysConstants.pauseWhenSeekingWithMouseKey] as bool? ?? false,
      showSeekThumbnailPreview:
          json[RpKeysConstants.showSeekThumbnailPreviewKey] as bool? ?? true,
      showSeekTimeTooltip:
          json[RpKeysConstants.showSeekTimeTooltipKey] as bool? ?? true,
      playbackBackend: savedPlaybackBackend,
      mpvAudioOutputDevice:
          json[RpKeysConstants.mpvAudioOutputDeviceKey] is String
              ? json[RpKeysConstants.mpvAudioOutputDeviceKey] as String
              : 'auto',
      gstreamerAudioOutputDevice:
          json[RpKeysConstants.gstreamerAudioOutputDeviceKey] is String
              ? json[RpKeysConstants.gstreamerAudioOutputDeviceKey] as String
              : '',
      vlcAudioOutputDevice:
          json[RpKeysConstants.vlcAudioOutputDeviceKey] is String
              ? json[RpKeysConstants.vlcAudioOutputDeviceKey] as String
              : '',
      audioEqualizerEnabled:
          json[RpKeysConstants.audioEqualizerEnabledKey] as bool? ?? false,
      audioEqualizerPreset:
          json[RpKeysConstants.audioEqualizerPresetKey] is String
              ? json[RpKeysConstants.audioEqualizerPresetKey] as String
              : 'default',
      audioEqualizerGains: _audioEqualizerGains(
        json[RpKeysConstants.audioEqualizerGainsKey],
      ),
      audioChannelMode: _enumSetting(
        AudioChannelMode.values,
        json[RpKeysConstants.audioChannelModeKey],
        AudioChannelMode.both,
      ),
      audioSyncMs: _boundedIntegerSetting(
        json[RpKeysConstants.audioSyncMsKey],
        min: minAudioSyncMs,
        max: maxAudioSyncMs,
        fallback: defaultAudioSyncMs,
      ),
      audioLeftBalancePercent: _boundedIntegerSetting(
        json[RpKeysConstants.audioLeftBalanceKey],
        min: minAudioBalancePercent,
        max: maxAudioBalancePercent,
        fallback: defaultAudioBalancePercent,
      ),
      audioRightBalancePercent: _boundedIntegerSetting(
        json[RpKeysConstants.audioRightBalanceKey],
        min: minAudioBalancePercent,
        max: maxAudioBalancePercent,
        fallback: defaultAudioBalancePercent,
      ),
      audioOutputLayout: _enumSetting(
        AudioOutputLayout.values,
        json[RpKeysConstants.audioOutputLayoutKey],
        AudioOutputLayout.sameAsInput,
      ),
      audioSampleRateMode: _enumSetting(
        AudioSampleRateMode.values,
        json[RpKeysConstants.audioSampleRateModeKey],
        AudioSampleRateMode.sameAsInput,
      ),
      audioVoiceRemovalEnabled:
          json[RpKeysConstants.audioVoiceRemovalEnabledKey] as bool? ?? false,
      audioVoiceEmphasisEnabled:
          json[RpKeysConstants.audioVoiceEmphasisEnabledKey] as bool? ?? false,
      audioPitchPercent: _boundedIntegerSetting(
        json[RpKeysConstants.audioPitchPercentKey],
        min: minAudioPitchPercent,
        max: maxAudioPitchPercent,
        fallback: defaultAudioPitchPercent,
      ),
      mpvCustomVideoFilter: _customFilterSetting(
        json[RpKeysConstants.mpvCustomVideoFilterKey],
      ),
      mpvCustomAudioFilter: _customFilterSetting(
        json[RpKeysConstants.mpvCustomAudioFilterKey],
      ),
      mpvCustomVideoFilterEnabled:
          json[RpKeysConstants.mpvCustomVideoFilterEnabledKey] as bool? ?? true,
      mpvCustomAudioFilterEnabled:
          json[RpKeysConstants.mpvCustomAudioFilterEnabledKey] as bool? ?? true,
      mpvHardwareDecodingEnabled:
          json[RpKeysConstants.mpvHardwareDecodingEnabledKey] as bool? ?? false,
      gstreamerVideoSink: _enumSetting(
        GStreamerVideoSink.values,
        json[RpKeysConstants.gstreamerVideoSinkKey],
        GStreamerVideoSink.flutterTexture,
      ),
      gstreamerVideoShader: _enumSetting(
        GStreamerVideoShader.values,
        json[RpKeysConstants.gstreamerVideoShaderKey],
        GStreamerVideoShader.off,
      ),
      gstreamerVideoShaderPath:
          json[RpKeysConstants.gstreamerVideoShaderPathKey] as String? ?? '',
      gstreamerVideoShaderStackPaths: _stringListSetting(
        json[RpKeysConstants.gstreamerVideoShaderStackPathsKey],
        maxLength: 16,
      ),
      gstreamerVideoPostResizeShaderStackPaths: _stringListSetting(
        json[RpKeysConstants.gstreamerVideoPostResizeShaderStackPathsKey],
        maxLength: 16,
      ),
      videoTransform: _enumSetting(
        VideoTransform.values,
        json[RpKeysConstants.videoTransformKey],
        VideoTransform.identity,
      ),
      videoCropAspect: _enumSetting(
        VideoCropAspect.values,
        json[RpKeysConstants.videoCropAspectKey],
        VideoCropAspect.original,
      ),
      videoCropLeft: _videoCropMargin(
        json[RpKeysConstants.videoCropLeftKey],
      ),
      videoCropRight: _videoCropMargin(
        json[RpKeysConstants.videoCropRightKey],
      ),
      videoCropTop: _videoCropMargin(
        json[RpKeysConstants.videoCropTopKey],
      ),
      videoCropBottom: _videoCropMargin(
        json[RpKeysConstants.videoCropBottomKey],
      ),
      videoBottomMarginPercent: _videoBottomMarginPercent(
        json[RpKeysConstants.videoBottomMarginPercentKey],
      ),
      videoBottomMarginSubtitleOnly:
          json[RpKeysConstants.videoBottomMarginSubtitleOnlyKey] as bool? ??
              false,
      videoDisplayScalingQuality: _enumSetting(
        VideoDisplayScalingQuality.values,
        json[RpKeysConstants.videoDisplayScalingQualityKey],
        VideoDisplayScalingQuality.backendDefault,
      ),
      videoResizeCondition: _enumSetting(
        VideoResizeCondition.values,
        json[RpKeysConstants.videoResizeConditionKey],
        VideoResizeCondition.never,
      ),
      videoResizeWidth: _boundedIntegerSetting(
        json[RpKeysConstants.videoResizeWidthKey],
        min: minVideoResizeDimension,
        max: maxVideoResizeDimension,
        fallback: defaultVideoResizeWidth,
      ),
      videoResizeHeight: _boundedIntegerSetting(
        json[RpKeysConstants.videoResizeHeightKey],
        min: minVideoResizeDimension,
        max: maxVideoResizeDimension,
        fallback: defaultVideoResizeHeight,
      ),
      videoResizer: _enumSetting(
        VideoResizer.values,
        json[RpKeysConstants.videoResizerKey],
        VideoResizer.backendDefault,
      ),
      videoPanScanZoom: _boundedDoubleSetting(
        json[RpKeysConstants.videoPanScanZoomKey],
        min: minVideoPanScanZoom,
        max: maxVideoPanScanZoom,
        fallback: defaultVideoPanScanZoom,
      ),
      videoPanScanX: _boundedDoubleSetting(
        json[RpKeysConstants.videoPanScanXKey],
        min: minVideoPanScanOffset,
        max: maxVideoPanScanOffset,
        fallback: defaultVideoPanScanOffset,
      ),
      videoPanScanY: _boundedDoubleSetting(
        json[RpKeysConstants.videoPanScanYKey],
        min: minVideoPanScanOffset,
        max: maxVideoPanScanOffset,
        fallback: defaultVideoPanScanOffset,
      ),
      frameSizeConfiguration: FrameSizeConfiguration.fromJson(
        json[RpKeysConstants.frameSizeConfigurationKey],
      ),
      aspectRatioConfiguration: AspectRatioConfiguration.fromJson(
        json[RpKeysConstants.aspectRatioConfigurationKey],
      ),
      windowSizeConfiguration: WindowSizeConfiguration.fromJson(
        json[RpKeysConstants.windowSizeConfigurationKey],
      ),
      ffmpegVideoRecordingCodec: _enumSetting(
        FfmpegVideoRecordingCodec.values,
        json[RpKeysConstants.ffmpegVideoRecordingCodecKey],
        FfmpegVideoRecordingCodec.streamCopy,
      ),
      ffmpegRecordingSegmentDuration: _enumSetting(
        FfmpegRecordingSegmentDuration.values,
        json[RpKeysConstants.ffmpegRecordingSegmentDurationKey],
        FfmpegRecordingSegmentDuration.off,
      ),
      ffmpegAudioOnlyRecording:
          json[RpKeysConstants.ffmpegAudioOnlyRecordingKey] as bool? ?? false,
      videoDeinterlaceEnabled:
          json[RpKeysConstants.videoDeinterlaceEnabledKey] as bool? ?? false,
      videoGamma: _videoGammaSetting(json[RpKeysConstants.videoGammaKey]),
      videoEffectSigma:
          _videoEffectSigmaSetting(json[RpKeysConstants.videoEffectSigmaKey]),
      videoStereoLayout: _enumSetting(
        VideoStereoLayout.values,
        json[RpKeysConstants.videoStereoLayoutKey],
        VideoStereoLayout.disabled,
      ),
      videoStereoEye: _enumSetting(
        VideoStereoEye.values,
        json[RpKeysConstants.videoStereoEyeKey],
        VideoStereoEye.left,
      ),
      mpvStereoOutput: _enumSetting(
        MpvStereoOutput.values,
        json[RpKeysConstants.mpvStereoOutputKey],
        MpvStereoOutput.mono,
      ),
      videoStereoSwapEyes:
          json[RpKeysConstants.videoStereoSwapEyesKey] as bool? ?? false,
      video360Enabled: json[RpKeysConstants.video360EnabledKey] is bool
          ? json[RpKeysConstants.video360EnabledKey] as bool
          : false,
      video360AutoDetect: json[RpKeysConstants.video360AutoDetectKey] is bool
          ? json[RpKeysConstants.video360AutoDetectKey] as bool
          : false,
      video360Projection: _enumSetting(
        Video360Projection.values,
        json[RpKeysConstants.video360ProjectionKey],
        Video360Projection.equirectangular,
      ),
      video360Yaw: _video360Angle(json[RpKeysConstants.video360YawKey], 180),
      video360Pitch: _video360Angle(json[RpKeysConstants.video360PitchKey], 90),
      videoHdrToneMappingEnabled:
          json[RpKeysConstants.videoHdrToneMappingEnabledKey] is bool
              ? json[RpKeysConstants.videoHdrToneMappingEnabledKey] as bool
              : false,
      videoHdrToneMappingAutoDetect:
          json[RpKeysConstants.videoHdrToneMappingAutoDetectKey] is bool
              ? json[RpKeysConstants.videoHdrToneMappingAutoDetectKey] as bool
              : false,
      mpvHdr10PlusToneMappingEnabled:
          json[RpKeysConstants.mpvHdr10PlusToneMappingEnabledKey] is bool
              ? json[RpKeysConstants.mpvHdr10PlusToneMappingEnabledKey] as bool
              : false,
      mpvYcgcoConversionEnabled:
          json[RpKeysConstants.mpvYcgcoConversionEnabledKey] is bool
              ? json[RpKeysConstants.mpvYcgcoConversionEnabledKey] as bool
              : false,
      videoSdrLuminanceNits: _boundedIntegerSetting(
        json[RpKeysConstants.videoSdrLuminanceNitsKey],
        min: minVideoSdrLuminanceNits,
        max: maxVideoSdrLuminanceNits,
        fallback: defaultVideoSdrLuminanceNits,
      ),
      mpvVideoEffect: savedMpvVideoEffect,
      mpvVideoEffectStack: _videoEffectStackSetting(
        json[RpKeysConstants.mpvVideoEffectStackKey],
        savedMpvVideoEffect,
      ),
      mpvVideoEffectStrengthPercent: _boundedIntegerSetting(
        json[RpKeysConstants.mpvVideoEffectStrengthPercentKey],
        min: minMpvVideoEffectStrengthPercent,
        max: maxMpvVideoEffectStrengthPercent,
        fallback: defaultMpvVideoEffectStrengthPercent,
      ),
      mpvVapourSynthScriptPath:
          json[RpKeysConstants.mpvVapourSynthScriptPathKey] as String? ?? '',
      mpvIccProfilePath:
          json[RpKeysConstants.mpvIccProfilePathKey] as String? ?? '',
      videoBrightness:
          (json[RpKeysConstants.videoBrightnessKey] as num?)?.toDouble() ?? 0,
      videoContrast:
          (json[RpKeysConstants.videoContrastKey] as num?)?.toDouble() ?? 0,
      videoSaturation:
          (json[RpKeysConstants.videoSaturationKey] as num?)?.toDouble() ?? 0,
      videoHue: (json[RpKeysConstants.videoHueKey] as num?)?.toDouble() ?? 0,
      videoColorControlsEnabled:
          json[RpKeysConstants.videoColorControlsEnabledKey] as bool? ?? true,
      captureArea1X:
          (json[RpKeysConstants.captureArea1XKey] as num?)?.toInt() ?? 0,
      captureArea1Y:
          (json[RpKeysConstants.captureArea1YKey] as num?)?.toInt() ?? 0,
      captureArea1Width:
          (json[RpKeysConstants.captureArea1WidthKey] as num?)?.toInt() ?? 0,
      captureArea1Height:
          (json[RpKeysConstants.captureArea1HeightKey] as num?)?.toInt() ?? 0,
      captureArea2X:
          (json[RpKeysConstants.captureArea2XKey] as num?)?.toInt() ?? 0,
      captureArea2Y:
          (json[RpKeysConstants.captureArea2YKey] as num?)?.toInt() ?? 0,
      captureArea2Width:
          (json[RpKeysConstants.captureArea2WidthKey] as num?)?.toInt() ?? 0,
      captureArea2Height:
          (json[RpKeysConstants.captureArea2HeightKey] as num?)?.toInt() ?? 0,
      captureOutputDirectory:
          json[RpKeysConstants.captureOutputDirectoryKey] as String? ?? '',
      capturePipEnabled:
          json[RpKeysConstants.capturePipEnabledKey] as bool? ?? false,
      capturePipPrimaryArea:
          (json[RpKeysConstants.capturePipPrimaryAreaKey] as num?)?.toInt() ??
              1,
      capturePipSizePercent:
          (json[RpKeysConstants.capturePipSizePercentKey] as num?)?.toInt() ??
              50,
      capturePipHorizontalPosition:
          (json[RpKeysConstants.capturePipHorizontalPositionKey] as num?)
                  ?.toInt() ??
              50,
      capturePipVerticalPosition:
          (json[RpKeysConstants.capturePipVerticalPositionKey] as num?)
                  ?.toInt() ??
              50,
      liveScreenCaptureFrameRate: _readLiveScreenCaptureFrameRate(
        json[RpKeysConstants.liveScreenCaptureFrameRateKey],
      ),
      liveScreenCaptureSmoothingEnabled:
          json[RpKeysConstants.liveScreenCaptureSmoothingEnabledKey] as bool? ??
              false,
      liveScreenCaptureIncludeCursor:
          json[RpKeysConstants.liveScreenCaptureIncludeCursorKey] as bool? ??
              true,
      liveScreenCaptureSplitEnabled:
          json[RpKeysConstants.liveScreenCaptureSplitEnabledKey] as bool? ??
              false,
      videoFrameSequenceCount: _boundedIntegerSetting(
        json[RpKeysConstants.videoFrameSequenceCountKey],
        min: minVideoFrameSequenceCount,
        max: maxVideoFrameSequenceCount,
        fallback: defaultVideoFrameSequenceCount,
      ),
      videoFrameSequenceIntervalMs: _boundedIntegerSetting(
        json[RpKeysConstants.videoFrameSequenceIntervalMsKey],
        min: minVideoFrameSequenceIntervalMs,
        max: maxVideoFrameSequenceIntervalMs,
        fallback: defaultVideoFrameSequenceIntervalMs,
      ),
      videoFrameSequenceIntervalMode: _enumSetting(
        VideoFrameSequenceIntervalMode.values,
        json[RpKeysConstants.videoFrameSequenceIntervalModeKey],
        VideoFrameSequenceIntervalMode.milliseconds,
      ),
      videoFrameSequenceIntervalFrames: _boundedIntegerSetting(
        json[RpKeysConstants.videoFrameSequenceIntervalFramesKey],
        min: minVideoFrameSequenceIntervalFrames,
        max: maxVideoFrameSequenceIntervalFrames,
        fallback: defaultVideoFrameSequenceIntervalFrames,
      ),
      videoFrameSequenceFilenameTemplate:
          savedSequenceFilenameTemplate is String &&
                  videoFrameSequenceFilenameTemplateError(
                        savedSequenceFilenameTemplate,
                      ) ==
                      null
              ? savedSequenceFilenameTemplate
              : '',
      videoFrameImageFormat: _enumSetting(
        VideoFrameImageFormat.values,
        json[RpKeysConstants.videoFrameImageFormatKey],
        VideoFrameImageFormat.png,
      ),
      videoThumbnailSheetWidth: thumbnailLayoutIsValid
          ? thumbnailWidth
          : defaultVideoThumbnailSheetWidth,
      videoThumbnailSheetColumns: thumbnailLayoutIsValid
          ? thumbnailColumns
          : defaultVideoThumbnailSheetColumns,
      videoThumbnailSheetMargin: thumbnailLayoutIsValid
          ? thumbnailMargin
          : defaultVideoThumbnailSheetMargin,
      videoThumbnailSheetShowTimestamps:
          json[RpKeysConstants.videoThumbnailSheetShowTimestampsKey] is bool
              ? json[RpKeysConstants.videoThumbnailSheetShowTimestampsKey]
                  as bool
              : true,
      videoThumbnailSheetShowMediaName:
          json[RpKeysConstants.videoThumbnailSheetShowMediaNameKey] is bool
              ? json[RpKeysConstants.videoThumbnailSheetShowMediaNameKey]
                  as bool
              : false,
      videoThumbnailSheetLabelFontSize: _boundedIntegerSetting(
        json[RpKeysConstants.videoThumbnailSheetLabelFontSizeKey],
        min: minVideoThumbnailSheetFontSize,
        max: maxVideoThumbnailSheetFontSize,
        fallback: defaultVideoThumbnailSheetFontSize,
      ),
      videoThumbnailSheetBoldLabels:
          json[RpKeysConstants.videoThumbnailSheetBoldLabelsKey] is bool
              ? json[RpKeysConstants.videoThumbnailSheetBoldLabelsKey] as bool
              : false,
      videoThumbnailSheetShowPlayerMark:
          json[RpKeysConstants.videoThumbnailSheetShowPlayerMarkKey] is bool
              ? json[RpKeysConstants.videoThumbnailSheetShowPlayerMarkKey]
                  as bool
              : false,
      language:
          AppLanguage.fromCode(json[RpKeysConstants.languageKey] as String?),
      openFileFilter: _enumSetting(
        OpenFileFilter.values,
        json[RpKeysConstants.openFileFilterKey],
        OpenFileFilter.supported,
      ),
      defaultOpenAction: _enumSetting(
        DefaultOpenAction.values,
        json[RpKeysConstants.defaultOpenActionKey],
        DefaultOpenAction.files,
      ),
      urlHistory: (json[RpKeysConstants.urlHistoryKey] as List<dynamic>?)
              ?.whereType<String>()
              .toList() ??
          const [],
      rememberUrlHistory:
          json[RpKeysConstants.rememberUrlHistoryKey] as bool? ?? true,
      autoPasteUrlFromClipboard:
          json[RpKeysConstants.autoPasteUrlFromClipboardKey] as bool? ?? false,
      storeOnlyEnteredUrls:
          json[RpKeysConstants.storeOnlyEnteredUrlsKey] as bool? ?? false,
      lastOpenedLocalMediaPath:
          json[RpKeysConstants.lastOpenedLocalMediaPathKey] as String? ?? '',
      playLastLocalMediaAtStartup:
          json[RpKeysConstants.playLastLocalMediaAtStartupKey] as bool? ??
              false,
      pauseOnWindowMinimize:
          json[RpKeysConstants.pauseOnWindowMinimizeKey] as bool? ?? false,
      pauseOnWindowFocusLost:
          json[RpKeysConstants.pauseOnWindowFocusLostKey] as bool? ?? false,
      restoreLastWindowState:
          json[RpKeysConstants.restoreLastWindowStateKey] as bool? ?? false,
      lastWindowWidth: _finiteDoubleSetting(
        json[RpKeysConstants.lastWindowWidthKey],
        fallback: 1280,
        minimum: 320,
        maximum: 16384,
      ),
      lastWindowHeight: _finiteDoubleSetting(
        json[RpKeysConstants.lastWindowHeightKey],
        fallback: 720,
        minimum: 240,
        maximum: 16384,
      ),
      lastWindowMaximized:
          json[RpKeysConstants.lastWindowMaximizedKey] as bool? ?? false,
      checkUpdatesAtStartup:
          json[RpKeysConstants.checkUpdatesAtStartupKey] as bool? ?? true,
      preventScreenSaverDuringPlayback:
          json[RpKeysConstants.preventScreenSaverDuringPlaybackKey] as bool? ??
              false,
      systemMediaControlsEnabled:
          json[RpKeysConstants.systemMediaControlsEnabledKey] as bool? ?? false,
      trayIconEnabled:
          json[RpKeysConstants.trayIconEnabledKey] as bool? ?? false,
      globalMediaShortcutsEnabled:
          json[RpKeysConstants.globalMediaShortcutsEnabledKey] as bool? ??
              false,
      appThemePreference: _enumSetting(
        AppThemePreference.values,
        json[RpKeysConstants.appThemePreferenceKey],
        AppThemePreference.dark,
      ),
      navigatorHomeDirectory:
          json[RpKeysConstants.navigatorHomeDirectoryKey] as String? ?? '',
      navigatorSidebarWidth: _boundedIntegerSetting(
        json[RpKeysConstants.navigatorSidebarWidthKey],
        min: minNavigatorSidebarWidth,
        max: maxNavigatorSidebarWidth,
        fallback: defaultNavigatorSidebarWidth,
      ),
      navigatorOpacityPercent: _boundedIntegerSetting(
        json[RpKeysConstants.navigatorOpacityPercentKey],
        min: minNavigatorOpacityPercent,
        max: maxNavigatorOpacityPercent,
        fallback: defaultNavigatorOpacityPercent,
      ),
      navigatorFontScalePercent: _boundedIntegerSetting(
        json[RpKeysConstants.navigatorFontScalePercentKey],
        min: minNavigatorFontScalePercent,
        max: maxNavigatorFontScalePercent,
        fallback: defaultNavigatorFontScalePercent,
      ),
      navigatorShowDesktop:
          json[RpKeysConstants.navigatorShowDesktopKey] as bool? ?? true,
      navigatorShowDownloads:
          json[RpKeysConstants.navigatorShowDownloadsKey] as bool? ?? true,
      navigatorShowVideos:
          json[RpKeysConstants.navigatorShowVideosKey] as bool? ?? true,
      navigatorShowMusic:
          json[RpKeysConstants.navigatorShowMusicKey] as bool? ?? true,
      navigatorShowPictures:
          json[RpKeysConstants.navigatorShowPicturesKey] as bool? ?? true,
      navigatorShowDocuments:
          json[RpKeysConstants.navigatorShowDocumentsKey] as bool? ?? true,
      navigatorShowSearch:
          json[RpKeysConstants.navigatorShowSearchKey] as bool? ?? true,
      navigatorShowMountedLocations:
          json[RpKeysConstants.navigatorShowMountedLocationsKey] as bool? ??
              true,
      navigatorShowAlbumSection:
          json[RpKeysConstants.navigatorShowAlbumSectionKey] as bool? ?? true,
      navigatorShowUrlSection:
          json[RpKeysConstants.navigatorShowUrlSectionKey] as bool? ?? true,
      navigatorShowMenuSection:
          json[RpKeysConstants.navigatorShowMenuSectionKey] as bool? ?? true,
      navigatorShowSubtitleSection:
          json[RpKeysConstants.navigatorShowSubtitleSectionKey] as bool? ??
              true,
      navigatorShowRemoteSection:
          json[RpKeysConstants.navigatorShowRemoteSectionKey] as bool? ?? true,
      navigatorShowBookmarkSection:
          json[RpKeysConstants.navigatorShowBookmarkSectionKey] as bool? ??
              true,
      navigatorShowCurrentFileSection:
          json[RpKeysConstants.navigatorShowCurrentFileSectionKey] as bool? ??
              true,
      navigatorShowChapterSection:
          json[RpKeysConstants.navigatorShowChapterSectionKey] as bool? ?? true,
      navigatorImagePreviewOnHover:
          json[RpKeysConstants.navigatorImagePreviewOnHoverKey] as bool? ??
              false,
      navigatorAutoSkipMatchingChapters:
          json[RpKeysConstants.navigatorAutoSkipMatchingChaptersKey] as bool? ??
              false,
      navigatorChapterSkipKeywords:
          json[RpKeysConstants.navigatorChapterSkipKeywordsKey] is String
              ? json[RpKeysConstants.navigatorChapterSkipKeywordsKey] as String
              : 'intro, opening, recap, outro, credits',
      navigatorTileView:
          json[RpKeysConstants.navigatorTileViewKey] as bool? ?? false,
      navigatorDetailsView:
          json[RpKeysConstants.navigatorDetailsViewKey] as bool? ?? false,
      navigatorThumbnailView:
          json[RpKeysConstants.navigatorThumbnailViewKey] as bool? ?? false,
      navigatorWindowSizePreset: _enumSetting(
        NavigatorWindowSizePreset.values,
        json[RpKeysConstants.navigatorWindowSizePresetKey],
        NavigatorWindowSizePreset.automatic,
      ),
      navigatorCustomSizePercent: _boundedIntegerSetting(
        json[RpKeysConstants.navigatorCustomSizePercentKey],
        min: minNavigatorCustomSizePercent,
        max: maxNavigatorCustomSizePercent,
        fallback: defaultNavigatorCustomSizePercent,
      ),
      navigatorBackgroundColor:
          json[RpKeysConstants.navigatorBackgroundColorKey] as int? ??
              defaultNavigatorBackgroundColor,
      navigatorSidebarColor:
          json[RpKeysConstants.navigatorSidebarColorKey] as int? ??
              defaultNavigatorSidebarColor,
      navigatorTextColor: json[RpKeysConstants.navigatorTextColorKey] as int? ??
          defaultNavigatorTextColor,
      navigatorSecondaryTextColor:
          json[RpKeysConstants.navigatorSecondaryTextColorKey] as int? ??
              defaultNavigatorSecondaryTextColor,
      navigatorFontFamily:
          json[RpKeysConstants.navigatorFontFamilyKey] is String
              ? json[RpKeysConstants.navigatorFontFamilyKey] as String
              : '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      RpKeysConstants.subtitleEnabledStorageKey: isSubtitleEnabled,
      RpKeysConstants.subtitleAutoLoadModeKey: subtitleAutoLoadMode.name,
      RpKeysConstants.subtitlePreferredLanguagesKey: subtitlePreferredLanguages,
      RpKeysConstants.subtitleCodepageKey: subtitleCodepage,
      RpKeysConstants.discPreferredAudioLanguagesKey:
          discPreferredAudioLanguages,
      RpKeysConstants.discSubtitlesEnabledKey: discSubtitlesEnabled,
      RpKeysConstants.discResumeBehaviorKey: discResumeBehavior.name,
      RpKeysConstants.discBluRayMinimumTitleLengthSecondsKey:
          discBluRayMinimumTitleLengthSeconds,
      RpKeysConstants.discSelectMainBluRayPlaylistKey:
          discSelectMainBluRayPlaylist,
      RpKeysConstants.discPromptForBluRayPlaylistKey:
          discPromptForBluRayPlaylist,
      RpKeysConstants.subtitleSearchPathsKey: subtitleSearchPaths,
      RpKeysConstants.subtitleAutoReloadKey: subtitleAutoReload,
      RpKeysConstants.playlistTypeStorageKey: playlistType.name,
      RpKeysConstants.doubleClickActionKey: doubleClickAction.name,
      RpKeysConstants.mouseClickActionKey: mouseClickAction.name,
      RpKeysConstants.mouseWheelActionKey: mouseWheelAction.name,
      RpKeysConstants.touchGesturesEnabledKey: touchGesturesEnabled,
      RpKeysConstants.touchGesturesOnlyDuringPlaybackKey:
          touchGesturesOnlyDuringPlayback,
      RpKeysConstants.playlistLoadBehaviorKey: playlistLoadBehavior.name,
      RpKeysConstants.playlistEndBehaviorKey: playlistEndBehavior.name,
      RpKeysConstants.playbackRepeatModeKey: playbackRepeatMode.name,
      RpKeysConstants.playbackSpeedKey: playbackSpeed,
      RpKeysConstants.keepPlaybackSpeedChangesKey: keepPlaybackSpeedChanges,
      RpKeysConstants.shufflePlaybackKey: shufflePlayback,
      RpKeysConstants.skipIntroSecondsKey: skipIntroSeconds,
      RpKeysConstants.skipOutroSecondsKey: skipOutroSeconds,
      RpKeysConstants.skipFeatureEnabledKey: skipFeatureEnabled,
      RpKeysConstants.playbackSkipIntervalsKey:
          playbackSkipIntervals.map((interval) => interval.toJson()).toList(),
      RpKeysConstants.rememberVideoPlaybackPositionsKey:
          rememberVideoPlaybackPositions,
      RpKeysConstants.rememberAudioPlaybackPositionsKey:
          rememberAudioPlaybackPositions,
      RpKeysConstants.showBookmarkMarkersKey: showBookmarkMarkers,
      RpKeysConstants.showBookmarkListInMenuKey: showBookmarkListInMenu,
      RpKeysConstants.promptBeforeAddingBookmarkKey: promptBeforeAddingBookmark,
      RpKeysConstants.deleteBookmarkAfterJumpKey: deleteBookmarkAfterJump,
      RpKeysConstants.bookmarkThumbnailViewKey: bookmarkThumbnailView,
      RpKeysConstants.autoLoadExternalAudioKey: autoLoadExternalAudio,
      RpKeysConstants.bookmarkPbfStorageKey: bookmarkPbfStorage,
      RpKeysConstants.audioTimeStretchModeKey: audioTimeStretchMode.name,
      RpKeysConstants.hideMouseCursorDuringPlaybackKey:
          hideMouseCursorDuringPlayback,
      RpKeysConstants.playerIdleLogoPathKey: playerIdleLogoPath,
      RpKeysConstants.playerIdleLogoPositionKey: playerIdleLogoPosition.name,
      RpKeysConstants.stayOnTopModeKey: stayOnTopMode.name,
      RpKeysConstants.seamlessPlaybackKey: seamlessPlayback,
      RpKeysConstants.abQuickRepeatIntervalMsKey: abQuickRepeatIntervalMs,
      RpKeysConstants.subtitleSectionRepeatPreferencesKey:
          subtitleSectionRepeatPreferences.toJson(),
      RpKeysConstants.markedSectionRepeatPreferencesKey:
          markedSectionRepeatPreferences.toJson(),
      RpKeysConstants.pauseWhenSeekingWithMouseKey: pauseWhenSeekingWithMouse,
      RpKeysConstants.showSeekThumbnailPreviewKey: showSeekThumbnailPreview,
      RpKeysConstants.showSeekTimeTooltipKey: showSeekTimeTooltip,
      RpKeysConstants.playbackBackendKey: playbackBackend.name,
      RpKeysConstants.mpvAudioOutputDeviceKey: mpvAudioOutputDevice,
      RpKeysConstants.gstreamerAudioOutputDeviceKey: gstreamerAudioOutputDevice,
      RpKeysConstants.vlcAudioOutputDeviceKey: vlcAudioOutputDevice,
      RpKeysConstants.audioEqualizerEnabledKey: audioEqualizerEnabled,
      RpKeysConstants.audioEqualizerPresetKey: audioEqualizerPreset,
      RpKeysConstants.audioEqualizerGainsKey: audioEqualizerGains,
      RpKeysConstants.audioChannelModeKey: audioChannelMode.name,
      RpKeysConstants.audioSyncMsKey: audioSyncMs,
      RpKeysConstants.audioLeftBalanceKey: audioLeftBalancePercent,
      RpKeysConstants.audioRightBalanceKey: audioRightBalancePercent,
      RpKeysConstants.audioOutputLayoutKey: audioOutputLayout.name,
      RpKeysConstants.audioSampleRateModeKey: audioSampleRateMode.name,
      RpKeysConstants.audioVoiceRemovalEnabledKey: audioVoiceRemovalEnabled,
      RpKeysConstants.audioVoiceEmphasisEnabledKey: audioVoiceEmphasisEnabled,
      RpKeysConstants.audioPitchPercentKey: audioPitchPercent,
      RpKeysConstants.mpvCustomVideoFilterKey: mpvCustomVideoFilter,
      RpKeysConstants.mpvCustomAudioFilterKey: mpvCustomAudioFilter,
      RpKeysConstants.mpvCustomVideoFilterEnabledKey:
          mpvCustomVideoFilterEnabled,
      RpKeysConstants.mpvCustomAudioFilterEnabledKey:
          mpvCustomAudioFilterEnabled,
      RpKeysConstants.mpvHardwareDecodingEnabledKey: mpvHardwareDecodingEnabled,
      RpKeysConstants.gstreamerVideoSinkKey: gstreamerVideoSink.name,
      RpKeysConstants.gstreamerVideoShaderKey: gstreamerVideoShader.name,
      RpKeysConstants.gstreamerVideoShaderPathKey: gstreamerVideoShaderPath,
      RpKeysConstants.gstreamerVideoShaderStackPathsKey:
          gstreamerVideoShaderStackPaths,
      RpKeysConstants.gstreamerVideoPostResizeShaderStackPathsKey:
          gstreamerVideoPostResizeShaderStackPaths,
      RpKeysConstants.videoTransformKey: videoTransform.name,
      RpKeysConstants.videoCropAspectKey: videoCropAspect.name,
      RpKeysConstants.videoCropLeftKey: videoCropLeft,
      RpKeysConstants.videoCropRightKey: videoCropRight,
      RpKeysConstants.videoCropTopKey: videoCropTop,
      RpKeysConstants.videoCropBottomKey: videoCropBottom,
      RpKeysConstants.videoBottomMarginPercentKey: videoBottomMarginPercent,
      RpKeysConstants.videoBottomMarginSubtitleOnlyKey:
          videoBottomMarginSubtitleOnly,
      RpKeysConstants.videoDisplayScalingQualityKey:
          videoDisplayScalingQuality.name,
      RpKeysConstants.videoResizeConditionKey: videoResizeCondition.name,
      RpKeysConstants.videoResizeWidthKey: videoResizeWidth,
      RpKeysConstants.videoResizeHeightKey: videoResizeHeight,
      RpKeysConstants.videoResizerKey: videoResizer.name,
      RpKeysConstants.videoPanScanZoomKey: videoPanScanZoom,
      RpKeysConstants.videoPanScanXKey: videoPanScanX,
      RpKeysConstants.videoPanScanYKey: videoPanScanY,
      RpKeysConstants.frameSizeConfigurationKey:
          frameSizeConfiguration.toJson(),
      RpKeysConstants.aspectRatioConfigurationKey:
          aspectRatioConfiguration.toJson(),
      RpKeysConstants.windowSizeConfigurationKey:
          windowSizeConfiguration.toJson(),
      RpKeysConstants.ffmpegVideoRecordingCodecKey:
          ffmpegVideoRecordingCodec.name,
      RpKeysConstants.ffmpegRecordingSegmentDurationKey:
          ffmpegRecordingSegmentDuration.name,
      RpKeysConstants.ffmpegAudioOnlyRecordingKey: ffmpegAudioOnlyRecording,
      RpKeysConstants.videoDeinterlaceEnabledKey: videoDeinterlaceEnabled,
      RpKeysConstants.videoGammaKey: videoGamma,
      RpKeysConstants.videoEffectSigmaKey: videoEffectSigma,
      RpKeysConstants.videoStereoLayoutKey: videoStereoLayout.name,
      RpKeysConstants.videoStereoEyeKey: videoStereoEye.name,
      RpKeysConstants.mpvStereoOutputKey: mpvStereoOutput.name,
      RpKeysConstants.videoStereoSwapEyesKey: videoStereoSwapEyes,
      RpKeysConstants.video360EnabledKey: video360Enabled,
      RpKeysConstants.video360AutoDetectKey: video360AutoDetect,
      RpKeysConstants.video360ProjectionKey: video360Projection.name,
      RpKeysConstants.video360YawKey: video360Yaw,
      RpKeysConstants.video360PitchKey: video360Pitch,
      RpKeysConstants.videoHdrToneMappingEnabledKey: videoHdrToneMappingEnabled,
      RpKeysConstants.videoHdrToneMappingAutoDetectKey:
          videoHdrToneMappingAutoDetect,
      RpKeysConstants.mpvHdr10PlusToneMappingEnabledKey:
          mpvHdr10PlusToneMappingEnabled,
      RpKeysConstants.mpvYcgcoConversionEnabledKey: mpvYcgcoConversionEnabled,
      RpKeysConstants.videoSdrLuminanceNitsKey: videoSdrLuminanceNits,
      RpKeysConstants.mpvVideoEffectKey: mpvVideoEffect.name,
      RpKeysConstants.mpvVideoEffectStackKey:
          effectiveMpvVideoEffectStack.map((effect) => effect.name).toList(),
      RpKeysConstants.mpvVideoEffectStrengthPercentKey:
          mpvVideoEffectStrengthPercent,
      RpKeysConstants.mpvVapourSynthScriptPathKey: mpvVapourSynthScriptPath,
      RpKeysConstants.mpvIccProfilePathKey: mpvIccProfilePath,
      RpKeysConstants.videoBrightnessKey: videoBrightness,
      RpKeysConstants.videoContrastKey: videoContrast,
      RpKeysConstants.videoSaturationKey: videoSaturation,
      RpKeysConstants.videoHueKey: videoHue,
      RpKeysConstants.videoColorControlsEnabledKey: videoColorControlsEnabled,
      RpKeysConstants.captureArea1XKey: captureArea1X,
      RpKeysConstants.captureArea1YKey: captureArea1Y,
      RpKeysConstants.captureArea1WidthKey: captureArea1Width,
      RpKeysConstants.captureArea1HeightKey: captureArea1Height,
      RpKeysConstants.captureArea2XKey: captureArea2X,
      RpKeysConstants.captureArea2YKey: captureArea2Y,
      RpKeysConstants.captureArea2WidthKey: captureArea2Width,
      RpKeysConstants.captureArea2HeightKey: captureArea2Height,
      RpKeysConstants.captureOutputDirectoryKey: captureOutputDirectory,
      RpKeysConstants.capturePipEnabledKey: capturePipEnabled,
      RpKeysConstants.capturePipPrimaryAreaKey: capturePipPrimaryArea,
      RpKeysConstants.capturePipSizePercentKey: capturePipSizePercent,
      RpKeysConstants.capturePipHorizontalPositionKey:
          capturePipHorizontalPosition,
      RpKeysConstants.capturePipVerticalPositionKey: capturePipVerticalPosition,
      RpKeysConstants.liveScreenCaptureFrameRateKey: liveScreenCaptureFrameRate,
      RpKeysConstants.liveScreenCaptureSmoothingEnabledKey:
          liveScreenCaptureSmoothingEnabled,
      RpKeysConstants.liveScreenCaptureIncludeCursorKey:
          liveScreenCaptureIncludeCursor,
      RpKeysConstants.liveScreenCaptureSplitEnabledKey:
          liveScreenCaptureSplitEnabled,
      RpKeysConstants.videoFrameSequenceCountKey: videoFrameSequenceCount,
      RpKeysConstants.videoFrameSequenceIntervalMsKey:
          videoFrameSequenceIntervalMs,
      RpKeysConstants.videoFrameSequenceIntervalModeKey:
          videoFrameSequenceIntervalMode.name,
      RpKeysConstants.videoFrameSequenceIntervalFramesKey:
          videoFrameSequenceIntervalFrames,
      RpKeysConstants.videoFrameSequenceFilenameTemplateKey:
          videoFrameSequenceFilenameTemplate,
      RpKeysConstants.videoFrameImageFormatKey: videoFrameImageFormat.name,
      RpKeysConstants.videoThumbnailSheetWidthKey: videoThumbnailSheetWidth,
      RpKeysConstants.videoThumbnailSheetColumnsKey: videoThumbnailSheetColumns,
      RpKeysConstants.videoThumbnailSheetMarginKey: videoThumbnailSheetMargin,
      RpKeysConstants.videoThumbnailSheetShowTimestampsKey:
          videoThumbnailSheetShowTimestamps,
      RpKeysConstants.videoThumbnailSheetShowMediaNameKey:
          videoThumbnailSheetShowMediaName,
      RpKeysConstants.videoThumbnailSheetLabelFontSizeKey:
          videoThumbnailSheetLabelFontSize,
      RpKeysConstants.videoThumbnailSheetBoldLabelsKey:
          videoThumbnailSheetBoldLabels,
      RpKeysConstants.videoThumbnailSheetShowPlayerMarkKey:
          videoThumbnailSheetShowPlayerMark,
      RpKeysConstants.languageKey: language.code,
      RpKeysConstants.openFileFilterKey: openFileFilter.name,
      RpKeysConstants.defaultOpenActionKey: defaultOpenAction.name,
      RpKeysConstants.urlHistoryKey: urlHistory,
      RpKeysConstants.rememberUrlHistoryKey: rememberUrlHistory,
      RpKeysConstants.autoPasteUrlFromClipboardKey: autoPasteUrlFromClipboard,
      RpKeysConstants.storeOnlyEnteredUrlsKey: storeOnlyEnteredUrls,
      RpKeysConstants.lastOpenedLocalMediaPathKey: lastOpenedLocalMediaPath,
      RpKeysConstants.playLastLocalMediaAtStartupKey:
          playLastLocalMediaAtStartup,
      RpKeysConstants.pauseOnWindowMinimizeKey: pauseOnWindowMinimize,
      RpKeysConstants.pauseOnWindowFocusLostKey: pauseOnWindowFocusLost,
      RpKeysConstants.restoreLastWindowStateKey: restoreLastWindowState,
      RpKeysConstants.lastWindowWidthKey: lastWindowWidth,
      RpKeysConstants.lastWindowHeightKey: lastWindowHeight,
      RpKeysConstants.lastWindowMaximizedKey: lastWindowMaximized,
      RpKeysConstants.checkUpdatesAtStartupKey: checkUpdatesAtStartup,
      RpKeysConstants.preventScreenSaverDuringPlaybackKey:
          preventScreenSaverDuringPlayback,
      RpKeysConstants.systemMediaControlsEnabledKey: systemMediaControlsEnabled,
      RpKeysConstants.trayIconEnabledKey: trayIconEnabled,
      RpKeysConstants.globalMediaShortcutsEnabledKey:
          globalMediaShortcutsEnabled,
      RpKeysConstants.appThemePreferenceKey: appThemePreference.name,
      RpKeysConstants.navigatorHomeDirectoryKey: navigatorHomeDirectory,
      RpKeysConstants.navigatorSidebarWidthKey: navigatorSidebarWidth,
      RpKeysConstants.navigatorOpacityPercentKey: navigatorOpacityPercent,
      RpKeysConstants.navigatorFontScalePercentKey: navigatorFontScalePercent,
      RpKeysConstants.navigatorShowDesktopKey: navigatorShowDesktop,
      RpKeysConstants.navigatorShowDownloadsKey: navigatorShowDownloads,
      RpKeysConstants.navigatorShowVideosKey: navigatorShowVideos,
      RpKeysConstants.navigatorShowMusicKey: navigatorShowMusic,
      RpKeysConstants.navigatorShowPicturesKey: navigatorShowPictures,
      RpKeysConstants.navigatorShowDocumentsKey: navigatorShowDocuments,
      RpKeysConstants.navigatorShowSearchKey: navigatorShowSearch,
      RpKeysConstants.navigatorShowMountedLocationsKey:
          navigatorShowMountedLocations,
      RpKeysConstants.navigatorShowAlbumSectionKey: navigatorShowAlbumSection,
      RpKeysConstants.navigatorShowUrlSectionKey: navigatorShowUrlSection,
      RpKeysConstants.navigatorShowMenuSectionKey: navigatorShowMenuSection,
      RpKeysConstants.navigatorShowSubtitleSectionKey:
          navigatorShowSubtitleSection,
      RpKeysConstants.navigatorShowRemoteSectionKey: navigatorShowRemoteSection,
      RpKeysConstants.navigatorShowBookmarkSectionKey:
          navigatorShowBookmarkSection,
      RpKeysConstants.navigatorShowCurrentFileSectionKey:
          navigatorShowCurrentFileSection,
      RpKeysConstants.navigatorShowChapterSectionKey:
          navigatorShowChapterSection,
      RpKeysConstants.navigatorImagePreviewOnHoverKey:
          navigatorImagePreviewOnHover,
      RpKeysConstants.navigatorAutoSkipMatchingChaptersKey:
          navigatorAutoSkipMatchingChapters,
      RpKeysConstants.navigatorChapterSkipKeywordsKey:
          navigatorChapterSkipKeywords,
      RpKeysConstants.navigatorTileViewKey: navigatorTileView,
      RpKeysConstants.navigatorDetailsViewKey: navigatorDetailsView,
      RpKeysConstants.navigatorThumbnailViewKey: navigatorThumbnailView,
      RpKeysConstants.navigatorWindowSizePresetKey:
          navigatorWindowSizePreset.name,
      RpKeysConstants.navigatorCustomSizePercentKey: navigatorCustomSizePercent,
      RpKeysConstants.navigatorBackgroundColorKey: navigatorBackgroundColor,
      RpKeysConstants.navigatorSidebarColorKey: navigatorSidebarColor,
      RpKeysConstants.navigatorTextColorKey: navigatorTextColor,
      RpKeysConstants.navigatorSecondaryTextColorKey:
          navigatorSecondaryTextColor,
      RpKeysConstants.navigatorFontFamilyKey: navigatorFontFamily,
    };
  }

  Map<String, dynamic> defaultSettings() {
    return toJson();
  }

  List<MpvVideoEffect> get effectiveMpvVideoEffectStack {
    if (mpvVideoEffectStack.isNotEmpty) {
      return List.unmodifiable(mpvVideoEffectStack);
    }
    return mpvVideoEffect == MpvVideoEffect.none ? const [] : [mpvVideoEffect];
  }
}

T _enumSetting<T extends Enum>(List<T> values, dynamic value, T fallback) {
  for (final item in values) {
    if (item.name == value) return item;
  }
  return fallback;
}

List<MpvVideoEffect> _videoEffectStackSetting(
  dynamic value,
  MpvVideoEffect legacyEffect,
) {
  final effects = <MpvVideoEffect>[];
  if (value is List) {
    for (final item in value) {
      if (item is! String) continue;
      final effect = _enumSetting(
        MpvVideoEffect.values,
        item,
        MpvVideoEffect.none,
      );
      if (effect != MpvVideoEffect.none && !effects.contains(effect)) {
        effects.add(effect);
      }
    }
  }
  if (effects.isEmpty && legacyEffect != MpvVideoEffect.none) {
    return [legacyEffect];
  }
  return effects;
}

List<String> _stringListSetting(dynamic value, {required int maxLength}) {
  if (value is! List) return const [];
  final items = <String>[];
  for (final item in value) {
    if (item is String && item.isNotEmpty && !items.contains(item)) {
      items.add(item);
      if (items.length == maxLength) break;
    }
  }
  return items;
}

double _finiteDoubleSetting(
  dynamic value, {
  required double fallback,
  required double minimum,
  required double maximum,
}) {
  if (value is! num || !value.isFinite) return fallback;
  return value.toDouble().clamp(minimum, maximum).toDouble();
}

List<PlaybackSkipInterval> _decodePlaybackSkipIntervals(dynamic value) {
  if (value is! List) return const [];
  final intervals = <PlaybackSkipInterval>[];
  for (final item in value.take(PlaybackSkipInterval.maxIntervals)) {
    try {
      intervals.add(PlaybackSkipInterval.fromJson(item));
    } on FormatException {
      continue;
    }
  }
  intervals.sort(
    (first, second) =>
        first.startMilliseconds.compareTo(second.startMilliseconds),
  );
  final nonOverlapping = <PlaybackSkipInterval>[];
  for (final interval in intervals) {
    if (nonOverlapping.isEmpty ||
        interval.startMilliseconds >= nonOverlapping.last.endMilliseconds) {
      nonOverlapping.add(interval);
    }
  }
  return nonOverlapping;
}

List<double> _audioEqualizerGains(dynamic value) {
  if (value is! List || value.length != 10) {
    return List<double>.filled(10, 0);
  }
  return [
    for (final item in value)
      item is num && item.isFinite
          ? item.toDouble().clamp(-20, 20).toDouble()
          : 0,
  ];
}

int _nonNegativeSeconds(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  return value.toInt().clamp(0, 3600).toInt();
}

double _videoGammaSetting(dynamic value) {
  if (value is! num || !value.isFinite) return 1;
  return value.toDouble().clamp(0.1, 4).toDouble();
}

double _boundedDoubleSetting(
  dynamic value, {
  required double min,
  required double max,
  required double fallback,
}) {
  if (value is! num || !value.isFinite) return fallback;
  return value.toDouble().clamp(min, max).toDouble();
}

double _videoEffectSigmaSetting(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  return value.toDouble().clamp(-20, 20).toDouble();
}

int _video360Angle(dynamic value, int limit) {
  if (value is! num || !value.isFinite) return 0;
  return value.toInt().clamp(-limit, limit).toInt();
}

int _videoCropMargin(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  return value.toInt().clamp(0, 4096).toInt();
}

int _videoBottomMarginPercent(dynamic value) {
  if (value is! num || !value.isFinite) return 0;
  final percent = value.toInt();
  return value == percent && percent >= 0 && percent <= 30 && percent % 5 == 0
      ? percent
      : 0;
}

String _customFilterSetting(dynamic value) {
  if (value is! String) return '';
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed.length > Settings.maxMpvCustomFilterLength) {
    return '';
  }
  if (trimmed.contains('\n') || trimmed.contains('\r')) return '';
  return trimmed;
}

int _boundedIntegerSetting(
  dynamic value, {
  required int min,
  required int max,
  required int fallback,
}) {
  if (value is! num || !value.isFinite || value != value.toInt()) {
    return fallback;
  }
  return value.toInt().clamp(min, max).toInt();
}
