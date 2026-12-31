import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/settings/models/playback_skip_interval.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  test('custom mpv filter settings persist and reject unsafe values', () {
    final defaults = Settings.fromJson({});
    expect(defaults.mpvCustomVideoFilter, isEmpty);
    expect(defaults.mpvCustomAudioFilter, isEmpty);
    expect(defaults.mpvCustomVideoFilterEnabled, isTrue);
    expect(defaults.mpvCustomAudioFilterEnabled, isTrue);

    final restored = Settings.fromJson(
      Settings(
        mpvCustomVideoFilter: 'bwdif=mode=send_field',
        mpvCustomAudioFilter: 'aformat=sample_rates=48000',
        mpvCustomVideoFilterEnabled: false,
        mpvCustomAudioFilterEnabled: false,
      ).toJson(),
    );
    expect(restored.mpvCustomVideoFilter, 'bwdif=mode=send_field');
    expect(restored.mpvCustomAudioFilter, 'aformat=sample_rates=48000');
    expect(restored.mpvCustomVideoFilterEnabled, isFalse);
    expect(restored.mpvCustomAudioFilterEnabled, isFalse);

    final legacySettings = Settings.fromJson({
      RpKeysConstants.mpvCustomVideoFilterKey: 'eq=contrast=1.1',
    });
    expect(legacySettings.mpvCustomVideoFilterEnabled, isTrue);

    expect(
      Settings.fromJson({
        RpKeysConstants.mpvCustomVideoFilterKey: 'two\nlines',
      }).mpvCustomVideoFilter,
      isEmpty,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.mpvCustomAudioFilterKey:
            'x' * (Settings.maxMpvCustomFilterLength + 1),
      }).mpvCustomAudioFilter,
      isEmpty,
    );
  });

  test('custom mpv filter graphs use lavfi and preserve explicit graphs', () {
    expect(
      VideoProcessingController.mpvCustomFilterGraph('bwdif=mode=send_field'),
      'lavfi=[bwdif=mode=send_field]',
    );
    expect(
      VideoProcessingController.mpvCustomFilterGraph(
        'lavfi=[aformat=sample_rates=48000]',
      ),
      'lavfi=[aformat=sample_rates=48000]',
    );
    expect(VideoProcessingController.mpvCustomFilterGraph(''), isEmpty);
  });

  test('idle logo settings default safely and persist position and path', () {
    final defaults = Settings.fromJson({});
    expect(defaults.playerIdleLogoPath, isEmpty);
    expect(defaults.playerIdleLogoPosition, SkinLogoPosition.center);

    final restored = Settings.fromJson(
      Settings(
        playerIdleLogoPath: '/tmp/idle-logo.png',
        playerIdleLogoPosition: SkinLogoPosition.tile,
      ).toJson(),
    );
    expect(restored.playerIdleLogoPath, '/tmp/idle-logo.png');
    expect(restored.playerIdleLogoPosition, SkinLogoPosition.tile);

    final invalidPosition = Settings.fromJson({
      RpKeysConstants.playerIdleLogoPositionKey: 'unsupported',
    });
    expect(invalidPosition.playerIdleLogoPosition, SkinLogoPosition.center);
  });

  test('stay-on-top mode defaults to never and persists safely', () {
    final defaults = Settings.fromJson({});
    expect(defaults.stayOnTopMode, StayOnTopMode.never);

    final restored = Settings.fromJson(
      Settings(stayOnTopMode: StayOnTopMode.whilePlaying).toJson(),
    );
    expect(restored.stayOnTopMode, StayOnTopMode.whilePlaying);
    expect(
      Settings.fromJson({
        RpKeysConstants.stayOnTopModeKey: 'unsupported',
      }).stayOnTopMode,
      StayOnTopMode.never,
    );
  });

  test('audio processing settings default and persist safely', () {
    final defaults = Settings.fromJson({});
    expect(defaults.audioChannelMode, AudioChannelMode.both);
    expect(defaults.audioSyncMs, 0);
    expect(defaults.audioLeftBalancePercent, 100);
    expect(defaults.audioRightBalancePercent, 100);
    expect(defaults.audioOutputLayout, AudioOutputLayout.sameAsInput);
    expect(defaults.audioSampleRateMode, AudioSampleRateMode.sameAsInput);
    expect(defaults.audioVoiceRemovalEnabled, isFalse);
    expect(defaults.audioVoiceEmphasisEnabled, isFalse);
    expect(defaults.audioPitchPercent, 100);

    final restored = Settings.fromJson(
      Settings(
        audioChannelMode: AudioChannelMode.swap,
        audioSyncMs: 125,
        audioLeftBalancePercent: 75,
        audioRightBalancePercent: 125,
        audioOutputLayout: AudioOutputLayout.surround5_1,
        audioSampleRateMode: AudioSampleRateMode.hz48000,
        audioVoiceRemovalEnabled: true,
        audioVoiceEmphasisEnabled: true,
        audioPitchPercent: 125,
      ).toJson(),
    );
    expect(restored.audioChannelMode, AudioChannelMode.swap);
    expect(restored.audioSyncMs, 125);
    expect(restored.audioLeftBalancePercent, 75);
    expect(restored.audioRightBalancePercent, 125);
    expect(restored.audioOutputLayout, AudioOutputLayout.surround5_1);
    expect(restored.audioSampleRateMode, AudioSampleRateMode.hz48000);
    expect(restored.audioVoiceRemovalEnabled, isTrue);
    expect(restored.audioVoiceEmphasisEnabled, isTrue);
    expect(restored.audioPitchPercent, 125);

    final bounded = Settings.fromJson({
      RpKeysConstants.audioSyncMsKey: 9000,
      RpKeysConstants.audioLeftBalanceKey: 999,
      RpKeysConstants.audioPitchPercentKey: 25,
    });
    expect(bounded.audioSyncMs, Settings.maxAudioSyncMs);
    expect(bounded.audioLeftBalancePercent, Settings.maxAudioBalancePercent);
    expect(bounded.audioPitchPercent, Settings.minAudioPitchPercent);
  });

  test('mpv audio processing graph preserves default and composes options', () {
    expect(
      VideoProcessingController.mpvAudioProcessingFilterGraph(
        channelMode: AudioChannelMode.both,
        leftBalancePercent: 100,
        rightBalancePercent: 100,
        outputLayout: AudioOutputLayout.sameAsInput,
        sampleRateMode: AudioSampleRateMode.sameAsInput,
        voiceRemovalEnabled: false,
        voiceEmphasisEnabled: false,
        pitchPercent: 100,
      ),
      isNull,
    );
    expect(
      VideoProcessingController.mpvAudioProcessingFilterGraph(
        channelMode: AudioChannelMode.swap,
        leftBalancePercent: 100,
        rightBalancePercent: 100,
        outputLayout: AudioOutputLayout.surround5_1,
        sampleRateMode: AudioSampleRateMode.hz48000,
        voiceRemovalEnabled: true,
        voiceEmphasisEnabled: true,
        pitchPercent: 125,
      ),
      'lavfi=[pan=stereo|c0=c1|c1=c0,'
      'pan=stereo|c0=0.5*c0-0.5*c1|c1=0.5*c1-0.5*c0,'
      'highpass=f=300,lowpass=f=3000,volume=1.25,'
      'aformat=channel_layouts=5.1:sample_rates=48000,'
      'rubberband=pitch=1.25:tempo=1]',
    );
  });
  test('subtitle loading codepage preserves mpv auto decoding by default', () {
    final defaults = Settings.fromJson({});
    expect(defaults.subtitleCodepage, 'auto');

    final restored = Settings.fromJson(
      Settings(subtitleCodepage: 'cp1252').toJson(),
    );
    expect(restored.subtitleCodepage, 'cp1252');
    expect(
      Settings.fromJson({RpKeysConstants.subtitleCodepageKey: 'utf-8'})
          .subtitleCodepage,
      'utf-8',
    );
  });

  test('playback preferences default to behavior-preserving values', () {
    final settings = Settings();

    expect(settings.mpvAudioOutputDevice, 'auto');
    expect(settings.gstreamerAudioOutputDevice, isEmpty);
    expect(settings.vlcAudioOutputDevice, isEmpty);
    expect(settings.playbackRepeatMode, PlaybackRepeatMode.off);
    expect(settings.rememberVideoPlaybackPositions, isTrue);
    expect(settings.rememberAudioPlaybackPositions, isFalse);
    expect(settings.shufflePlayback, isFalse);
    expect(settings.skipIntroSeconds, 0);
    expect(settings.skipOutroSeconds, 0);
    expect(settings.hideMouseCursorDuringPlayback, isFalse);
    expect(settings.seamlessPlayback, isFalse);
    expect(
      settings.audioTimeStretchMode,
      AudioTimeStretchMode.preservePitch,
    );
    expect(settings.pauseWhenSeekingWithMouse, isFalse);
    expect(settings.showSeekThumbnailPreview, isTrue);
    expect(settings.showSeekTimeTooltip, isTrue);
    expect(settings.showBookmarkListInMenu, isTrue);
  });

  test('bookmark menu visibility setting defaults on and persists', () {
    expect(Settings.fromJson({}).showBookmarkListInMenu, isTrue);

    final restored = Settings.fromJson(
      Settings(showBookmarkListInMenu: false).toJson(),
    );
    expect(restored.showBookmarkListInMenu, isFalse);
  });

  test('per-backend audio output choices survive settings serialization', () {
    final settings = Settings(
      mpvAudioOutputDevice: 'pipewire/alsa_output.pci-test',
      gstreamerAudioOutputDevice: 'Audio/Sink|Built-in audio|device-id',
      vlcAudioOutputDevice: 'alsa_output.pci-test',
    );

    final restored = Settings.fromJson(settings.toJson());

    expect(restored.mpvAudioOutputDevice, settings.mpvAudioOutputDevice);
    expect(restored.gstreamerAudioOutputDevice,
        settings.gstreamerAudioOutputDevice);
    expect(restored.vlcAudioOutputDevice, settings.vlcAudioOutputDevice);
    expect(
        Settings.fromJson({'mpvAudioOutputDeviceKey': 42}).mpvAudioOutputDevice,
        'auto');
  });

  test('audio equalizer defaults, gains, and enabled state persist safely', () {
    final defaults = Settings.fromJson({});
    expect(defaults.audioEqualizerEnabled, isFalse);
    expect(defaults.audioEqualizerPreset, 'default');
    expect(defaults.audioEqualizerGains, List<double>.filled(10, 0));

    final restored = Settings.fromJson(
      Settings(
        audioEqualizerEnabled: true,
        audioEqualizerPreset: 'rock',
        audioEqualizerGains: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      ).toJson(),
    );
    expect(restored.audioEqualizerEnabled, isTrue);
    expect(restored.audioEqualizerPreset, 'rock');
    expect(restored.audioEqualizerGains, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);

    expect(
      Settings.fromJson({
        'audioEqualizerGainsKey': [
          -21,
          21,
          double.nan,
          0,
          0,
          0,
          0,
          0,
          0,
          0,
        ],
      }).audioEqualizerGains,
      [-20, 20, 0, 0, 0, 0, 0, 0, 0, 0],
    );
  });

  test('thumbnail overlay settings default off and persist', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoThumbnailSheetShowMediaName, isFalse);
    expect(defaults.videoThumbnailSheetLabelFontSize, 14);
    expect(defaults.videoThumbnailSheetBoldLabels, isFalse);
    expect(defaults.videoThumbnailSheetShowPlayerMark, isFalse);

    final restored = Settings.fromJson(
      Settings(
        videoThumbnailSheetShowMediaName: true,
        videoThumbnailSheetLabelFontSize: 22,
        videoThumbnailSheetBoldLabels: true,
        videoThumbnailSheetShowPlayerMark: true,
      ).toJson(),
    );
    expect(restored.videoThumbnailSheetShowMediaName, isTrue);
    expect(restored.videoThumbnailSheetLabelFontSize, 22);
    expect(restored.videoThumbnailSheetBoldLabels, isTrue);
    expect(restored.videoThumbnailSheetShowPlayerMark, isTrue);

    expect(
      Settings.fromJson({
        RpKeysConstants.videoThumbnailSheetLabelFontSizeKey: 100,
      }).videoThumbnailSheetLabelFontSize,
      32,
    );
  });

  test('playback preferences survive settings serialization', () {
    final settings = Settings(
      playbackRepeatMode: PlaybackRepeatMode.playlist,
      shufflePlayback: true,
      skipIntroSeconds: 12,
      skipOutroSeconds: 30,
      hideMouseCursorDuringPlayback: true,
      seamlessPlayback: true,
      pauseWhenSeekingWithMouse: true,
      showSeekThumbnailPreview: false,
      showSeekTimeTooltip: false,
    );

    final restored = Settings.fromJson(settings.toJson());

    expect(restored.playbackRepeatMode, PlaybackRepeatMode.playlist);
    expect(restored.shufflePlayback, isTrue);
    expect(restored.skipIntroSeconds, 12);
    expect(restored.skipOutroSeconds, 30);
    expect(restored.hideMouseCursorDuringPlayback, isTrue);
    expect(restored.seamlessPlayback, isTrue);
    expect(restored.pauseWhenSeekingWithMouse, isTrue);
    expect(restored.showSeekThumbnailPreview, isFalse);
    expect(restored.showSeekTimeTooltip, isFalse);
  });

  test('audio time-stretch selection persists and rejects unknown values', () {
    for (final mode in AudioTimeStretchMode.values) {
      final restored = Settings.fromJson(
        Settings(audioTimeStretchMode: mode).toJson(),
      );
      expect(restored.audioTimeStretchMode, mode);
    }
    expect(
      Settings.fromJson({'audioTimeStretchModeKey': 'unknown'})
          .audioTimeStretchMode,
      AudioTimeStretchMode.preservePitch,
    );
  });

  test('custom skip intervals persist and discard overlapping saved entries',
      () {
    final settings = Settings(
      playbackSkipIntervals: const [
        PlaybackSkipInterval(
          startMilliseconds: 1000,
          endMilliseconds: 2000,
          skipBackward: true,
        ),
        PlaybackSkipInterval(startMilliseconds: 3000, endMilliseconds: 4000),
      ],
    );
    final restored = Settings.fromJson(settings.toJson());
    expect(
      restored.playbackSkipIntervals
          .map((interval) => interval.toJson())
          .toList(),
      settings.playbackSkipIntervals
          .map((interval) => interval.toJson())
          .toList(),
    );

    final invalidStoredSettings = Settings.fromJson({
      RpKeysConstants.playbackSkipIntervalsKey: [
        const PlaybackSkipInterval(
          startMilliseconds: 1000,
          endMilliseconds: 3000,
        ).toJson(),
        const PlaybackSkipInterval(
          startMilliseconds: 2000,
          endMilliseconds: 4000,
        ).toJson(),
      ],
    });
    expect(invalidStoredSettings.playbackSkipIntervals, hasLength(1));
  });

  test('disc playback preferences default and persist', () {
    expect(Settings().discSubtitlesEnabled, isTrue);
    expect(Settings.fromJson({}).discPreferredAudioLanguages, isEmpty);
    expect(Settings.fromJson({}).discSubtitlesEnabled, isFalse);
    expect(
      Settings.fromJson({}).discBluRayMinimumTitleLengthSeconds,
      Settings.defaultDiscBluRayMinimumTitleLengthSeconds,
    );
    expect(Settings.fromJson({}).discSelectMainBluRayPlaylist, isFalse);
    expect(Settings.fromJson({}).discPromptForBluRayPlaylist, isFalse);
    expect(
      Settings.fromJson({
        RpKeysConstants.subtitleEnabledStorageKey: true,
      }).discSubtitlesEnabled,
      isTrue,
    );

    final restored = Settings.fromJson(
      Settings(
        discPreferredAudioLanguages: 'eng,ind',
        discSubtitlesEnabled: true,
        discResumeBehavior: DiscResumeBehavior.prompt,
        discBluRayMinimumTitleLengthSeconds: 180,
        discSelectMainBluRayPlaylist: true,
        discPromptForBluRayPlaylist: true,
      ).toJson(),
    );

    expect(restored.discPreferredAudioLanguages, 'eng,ind');
    expect(restored.discSubtitlesEnabled, isTrue);
    expect(restored.discResumeBehavior, DiscResumeBehavior.prompt);
    expect(restored.discBluRayMinimumTitleLengthSeconds, 180);
    expect(restored.discSelectMainBluRayPlaylist, isTrue);
    expect(restored.discPromptForBluRayPlaylist, isTrue);
    expect(
      Settings.fromJson({
        RpKeysConstants.discBluRayMinimumTitleLengthSecondsKey: -1,
      }).discBluRayMinimumTitleLengthSeconds,
      Settings.minDiscBluRayMinimumTitleLengthSeconds,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.discBluRayMinimumTitleLengthSecondsKey: 4000,
      }).discBluRayMinimumTitleLengthSeconds,
      Settings.maxDiscBluRayMinimumTitleLengthSeconds,
    );
    expect(
      Settings.fromJson({}).discResumeBehavior,
      DiscResumeBehavior.resumeAutomatically,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.discResumeBehaviorKey: 'invalid',
      }).discResumeBehavior,
      DiscResumeBehavior.resumeAutomatically,
    );
  });

  test('invalid saved repeat and skip values fall back safely', () {
    final restored = Settings.fromJson({
      'playbackRepeatModeKey': 'unknown',
      'skipIntroSecondsKey': -4,
      'skipOutroSecondsKey': 9000,
    });

    expect(restored.playbackRepeatMode, PlaybackRepeatMode.off);
    expect(restored.skipIntroSeconds, 0);
    expect(restored.skipOutroSeconds, 3600);
  });

  test('video color controls stay enabled by default and persist their state',
      () {
    expect(Settings.fromJson({}).videoColorControlsEnabled, isTrue);

    final restored = Settings.fromJson(
      Settings(
        videoBrightness: 12,
        videoContrast: -8,
        videoSaturation: 4,
        videoHue: 15,
        videoColorControlsEnabled: false,
      ).toJson(),
    );

    expect(restored.videoBrightness, 12);
    expect(restored.videoContrast, -8);
    expect(restored.videoSaturation, 4);
    expect(restored.videoHue, 15);
    expect(restored.videoColorControlsEnabled, isFalse);
  });

  test('GStreamer output sink defaults to Flutter texture and persists', () {
    final settings = Settings();
    expect(
      settings.gstreamerVideoSink,
      GStreamerVideoSink.flutterTexture,
    );
    expect(settings.gstreamerVideoShader, GStreamerVideoShader.off);
    expect(settings.gstreamerVideoShaderStackPaths, isEmpty);
    expect(settings.gstreamerVideoPostResizeShaderStackPaths, isEmpty);

    final restored = Settings.fromJson({
      ...settings.toJson(),
      RpKeysConstants.gstreamerVideoSinkKey: GStreamerVideoSink.vulkansink.name,
      RpKeysConstants.gstreamerVideoShaderKey:
          GStreamerVideoShader.grayscale.name,
    });
    expect(restored.gstreamerVideoSink, GStreamerVideoSink.vulkansink);
    expect(restored.gstreamerVideoShader, GStreamerVideoShader.grayscale);

    final customShader = Settings.fromJson(
      Settings(
        gstreamerVideoShader: GStreamerVideoShader.custom,
        gstreamerVideoShaderPath: '/home/user/shaders/soften.frag',
      ).toJson(),
    );
    expect(customShader.gstreamerVideoShader, GStreamerVideoShader.custom);
    expect(
      customShader.gstreamerVideoShaderPath,
      '/home/user/shaders/soften.frag',
    );
  });

  test('ordered GStreamer shader stack paths persist with a 16-file limit', () {
    final paths = [
      '/home/user/shaders/levels.frag',
      '/home/user/shaders/grain.frag',
    ];
    final restored = Settings.fromJson(
      Settings(
        gstreamerVideoShader: GStreamerVideoShader.stack,
        gstreamerVideoShaderStackPaths: paths,
      ).toJson(),
    );

    expect(restored.gstreamerVideoShader, GStreamerVideoShader.stack);
    expect(restored.gstreamerVideoShaderStackPaths, paths);
    expect(
      Settings.fromJson({
        RpKeysConstants.gstreamerVideoShaderStackPathsKey: [
          ...List.generate(16, (index) => '/shader-$index.frag'),
          '/shader-over-limit.frag',
        ],
      }).gstreamerVideoShaderStackPaths,
      hasLength(16),
    );
  });

  test('post-resize GStreamer shader paths persist independently', () {
    const paths = [
      '/home/user/shaders/levels-post.frag',
      '/home/user/shaders/grain-post.frag',
    ];
    final restored = Settings.fromJson(
      Settings(gstreamerVideoPostResizeShaderStackPaths: paths).toJson(),
    );

    expect(restored.gstreamerVideoPostResizeShaderStackPaths, paths);
    expect(
      Settings.fromJson({
        RpKeysConstants.gstreamerVideoPostResizeShaderStackPathsKey: [
          ...List.generate(16, (index) => '/post-shader-$index.frag'),
          '/post-shader-over-limit.frag',
        ],
      }).gstreamerVideoPostResizeShaderStackPaths,
      hasLength(16),
    );
  });

  test('video geometry and deinterlacing default safely and persist', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoTransform, VideoTransform.identity);
    expect(defaults.videoCropAspect, VideoCropAspect.original);
    expect(defaults.videoCropLeft, 0);
    expect(defaults.videoCropRight, 0);
    expect(defaults.videoCropTop, 0);
    expect(defaults.videoCropBottom, 0);
    expect(defaults.videoBottomMarginPercent, 0);
    expect(defaults.videoBottomMarginSubtitleOnly, isFalse);
    expect(
      defaults.videoDisplayScalingQuality,
      VideoDisplayScalingQuality.backendDefault,
    );
    expect(defaults.videoDeinterlaceEnabled, isFalse);

    final restored = Settings.fromJson(
      Settings(
        videoTransform: VideoTransform.transpose,
        videoCropAspect: VideoCropAspect.ratio21x9,
        videoCropLeft: 12,
        videoCropRight: 13,
        videoCropTop: 14,
        videoCropBottom: 15,
        videoBottomMarginPercent: 20,
        videoBottomMarginSubtitleOnly: true,
        videoDisplayScalingQuality: VideoDisplayScalingQuality.high,
        videoDeinterlaceEnabled: true,
        mpvVideoEffectStrengthPercent: 150,
        mpvHdr10PlusToneMappingEnabled: true,
        videoSdrLuminanceNits: 125,
      ).toJson(),
    );
    expect(restored.videoTransform, VideoTransform.transpose);
    expect(restored.videoCropAspect, VideoCropAspect.ratio21x9);
    expect(restored.videoCropLeft, 12);
    expect(restored.videoCropRight, 13);
    expect(restored.videoCropTop, 14);
    expect(restored.videoCropBottom, 15);
    expect(restored.videoBottomMarginPercent, 20);
    expect(restored.videoBottomMarginSubtitleOnly, isTrue);
    expect(
      restored.videoDisplayScalingQuality,
      VideoDisplayScalingQuality.high,
    );
    expect(restored.videoDeinterlaceEnabled, isTrue);
    expect(restored.mpvVideoEffectStrengthPercent, 150);
    expect(restored.mpvHdr10PlusToneMappingEnabled, isTrue);
    expect(restored.videoSdrLuminanceNits, 125);

    final clamped = Settings.fromJson({
      RpKeysConstants.videoCropLeftKey: -1,
      RpKeysConstants.videoCropRightKey: 4097,
      RpKeysConstants.videoCropTopKey: 'invalid',
      RpKeysConstants.videoCropBottomKey: 25.9,
      RpKeysConstants.videoBottomMarginPercentKey: 5.9,
    });

    expect(clamped.videoCropLeft, 0);
    expect(clamped.videoCropRight, 4096);
    expect(clamped.videoCropTop, 0);
    expect(clamped.videoCropBottom, 25);
    expect(clamped.videoBottomMarginPercent, 0);
  });

  test('display scaling quality preserves backend defaults and user choices',
      () {
    expect(
      VideoProcessingController.displayFilterQuality(
        VideoDisplayScalingQuality.backendDefault,
        nativeTexture: false,
      ),
      FilterQuality.low,
    );
    expect(
      VideoProcessingController.displayFilterQuality(
        VideoDisplayScalingQuality.backendDefault,
        nativeTexture: true,
      ),
      FilterQuality.medium,
    );
    expect(
      VideoProcessingController.displayFilterQuality(
        VideoDisplayScalingQuality.nearest,
        nativeTexture: false,
      ),
      FilterQuality.none,
    );
    expect(
      VideoProcessingController.displayFilterQuality(
        VideoDisplayScalingQuality.high,
        nativeTexture: true,
      ),
      FilterQuality.high,
    );
  });

  test('mpv video resize settings default safely and persist', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoResizeCondition, VideoResizeCondition.never);
    expect(defaults.videoResizeWidth, Settings.defaultVideoResizeWidth);
    expect(defaults.videoResizeHeight, Settings.defaultVideoResizeHeight);
    expect(defaults.videoResizer, VideoResizer.backendDefault);

    final restored = Settings.fromJson(
      Settings(
        videoResizeCondition: VideoResizeCondition.largerThanTarget,
        videoResizeWidth: 1920,
        videoResizeHeight: 1080,
        videoResizer: VideoResizer.lanczos,
      ).toJson(),
    );
    expect(
        restored.videoResizeCondition, VideoResizeCondition.largerThanTarget);
    expect(restored.videoResizeWidth, 1920);
    expect(restored.videoResizeHeight, 1080);
    expect(restored.videoResizer, VideoResizer.lanczos);

    final bounded = Settings.fromJson({
      RpKeysConstants.videoResizeWidthKey: 1,
      RpKeysConstants.videoResizeHeightKey: 90000,
      RpKeysConstants.videoResizerKey: 'not-a-resizer',
    });
    expect(bounded.videoResizeWidth, Settings.minVideoResizeDimension);
    expect(bounded.videoResizeHeight, Settings.maxVideoResizeDimension);
    expect(bounded.videoResizer, VideoResizer.backendDefault);
  });

  test('mpv ICC display profile defaults empty and persists', () {
    expect(Settings.fromJson({}).mpvIccProfilePath, isEmpty);

    final restored = Settings.fromJson(
      Settings(mpvIccProfilePath: '/home/user/display.icc').toJson(),
    );
    expect(restored.mpvIccProfilePath, '/home/user/display.icc');
  });

  test('mpv Pan & Scan settings default, persist, and clamp', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoPanScanZoom, 0);
    expect(defaults.videoPanScanX, 0);
    expect(defaults.videoPanScanY, 0);

    final restored = Settings.fromJson(
      Settings(
        videoPanScanZoom: 0.5,
        videoPanScanX: -0.25,
        videoPanScanY: 0.75,
      ).toJson(),
    );
    expect(restored.videoPanScanZoom, 0.5);
    expect(restored.videoPanScanX, -0.25);
    expect(restored.videoPanScanY, 0.75);

    final bounded = Settings.fromJson({
      RpKeysConstants.videoPanScanZoomKey: 3,
      RpKeysConstants.videoPanScanXKey: -4,
      RpKeysConstants.videoPanScanYKey: double.nan,
    });
    expect(bounded.videoPanScanZoom, Settings.maxVideoPanScanZoom);
    expect(bounded.videoPanScanX, Settings.minVideoPanScanOffset);
    expect(bounded.videoPanScanY, Settings.defaultVideoPanScanOffset);
  });

  test('mpv resize graph gates resize by source and target dimensions', () {
    String graph(VideoResizeCondition condition) =>
        VideoProcessingController.mpvVideoResizeFilterGraph(
          condition: condition,
          width: 1280,
          height: 720,
          resizer: VideoResizer.lanczos,
        )!;

    expect(
      VideoProcessingController.mpvVideoResizeFilterGraph(
        condition: VideoResizeCondition.never,
        width: 1280,
        height: 720,
        resizer: VideoResizer.backendDefault,
      ),
      isNull,
    );
    expect(
      graph(VideoResizeCondition.smallerThanTarget),
      contains("and(lt(iw,1280),lt(ih,720))"),
    );
    expect(
      graph(VideoResizeCondition.largerThanTarget),
      contains("if(gt(iw,1280),1280,iw)"),
    );
    expect(
      graph(VideoResizeCondition.always),
      contains('scale=w=1280:h=720'),
    );
    expect(graph(VideoResizeCondition.always), contains('flags=lanczos'));
  });

  test('mpv resize graph rejects invalid target dimensions', () {
    expect(
      () => VideoProcessingController.mpvVideoResizeFilterGraph(
        condition: VideoResizeCondition.always,
        width: 1,
        height: 720,
        resizer: VideoResizer.backendDefault,
      ),
      throwsRangeError,
    );
  });

  test('FFmpeg recording codec defaults to stream copy and persists choices',
      () {
    expect(
      Settings.fromJson({}).ffmpegVideoRecordingCodec,
      FfmpegVideoRecordingCodec.streamCopy,
    );
    expect(
      Settings.fromJson({}).ffmpegRecordingSegmentDuration,
      FfmpegRecordingSegmentDuration.off,
    );
    expect(Settings.fromJson({}).ffmpegAudioOnlyRecording, isFalse);

    final restored = Settings.fromJson(
      Settings(
        ffmpegVideoRecordingCodec: FfmpegVideoRecordingCodec.h264,
        ffmpegRecordingSegmentDuration: FfmpegRecordingSegmentDuration.oneHour,
        ffmpegAudioOnlyRecording: true,
      ).toJson(),
    );
    expect(
      restored.ffmpegVideoRecordingCodec,
      FfmpegVideoRecordingCodec.h264,
    );
    expect(
      restored.ffmpegRecordingSegmentDuration,
      FfmpegRecordingSegmentDuration.oneHour,
    );
    expect(restored.ffmpegAudioOnlyRecording, isTrue);
    expect(
      Settings.fromJson({
        RpKeysConstants.ffmpegVideoRecordingCodecKey: 'not-a-codec',
      }).ffmpegVideoRecordingCodec,
      FfmpegVideoRecordingCodec.streamCopy,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.ffmpegRecordingSegmentDurationKey: 'invalid',
      }).ffmpegRecordingSegmentDuration,
      FfmpegRecordingSegmentDuration.off,
    );
  });

  test('video gamma defaults safely, persists, and clamps invalid ranges', () {
    expect(Settings.fromJson({}).videoGamma, 1);
    expect(
      Settings.fromJson({RpKeysConstants.videoGammaKey: 'invalid'}).videoGamma,
      1,
    );
    expect(
      Settings.fromJson({RpKeysConstants.videoGammaKey: 10}).videoGamma,
      4,
    );
    final restored = Settings.fromJson(
      Settings(videoGamma: 1.5, videoEffectSigma: -2).toJson(),
    );
    expect(restored.videoGamma, 1.5);
    expect(restored.videoEffectSigma, -2);
    expect(
      Settings.fromJson({
        RpKeysConstants.videoEffectSigmaKey: 40,
      }).videoEffectSigma,
      20,
    );
  });

  test('stereo source layout and selected eye default and persist', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoStereoLayout, VideoStereoLayout.disabled);
    expect(defaults.videoStereoEye, VideoStereoEye.left);
    expect(defaults.mpvStereoOutput, MpvStereoOutput.mono);
    expect(defaults.videoStereoSwapEyes, isFalse);

    final restored = Settings.fromJson(
      Settings(
        videoStereoLayout: VideoStereoLayout.topBottom,
        videoStereoEye: VideoStereoEye.right,
        mpvStereoOutput: MpvStereoOutput.redCyanAnaglyph,
        videoStereoSwapEyes: true,
      ).toJson(),
    );
    expect(restored.videoStereoLayout, VideoStereoLayout.topBottom);
    expect(restored.videoStereoEye, VideoStereoEye.right);
    expect(restored.mpvStereoOutput, MpvStereoOutput.redCyanAnaglyph);
    expect(restored.videoStereoSwapEyes, isTrue);
  });

  test('mpv hardware decoding stays off by default and persists opt-in', () {
    expect(Settings.fromJson({}).mpvHardwareDecodingEnabled, isFalse);
    final restored = Settings.fromJson(
      Settings(mpvHardwareDecodingEnabled: true).toJson(),
    );
    expect(restored.mpvHardwareDecodingEnabled, isTrue);
  });

  test('360 projection settings default safely and persist', () {
    final defaults = Settings.fromJson({});
    expect(defaults.video360Enabled, isFalse);
    expect(defaults.video360AutoDetect, isFalse);
    expect(defaults.video360Projection, Video360Projection.equirectangular);
    expect(defaults.video360Yaw, 0);
    expect(defaults.video360Pitch, 0);

    final restored = Settings.fromJson(
      Settings(
        video360Enabled: true,
        video360AutoDetect: true,
        video360Projection: Video360Projection.dualFisheye,
        video360Yaw: -90,
        video360Pitch: 45,
      ).toJson(),
    );
    expect(restored.video360Enabled, isTrue);
    expect(restored.video360AutoDetect, isTrue);
    expect(restored.video360Projection, Video360Projection.dualFisheye);
    expect(restored.video360Yaw, -90);
    expect(restored.video360Pitch, 45);
  });

  test('malformed 360 projection settings use safe values', () {
    final settings = Settings.fromJson({
      RpKeysConstants.video360ProjectionKey: 'not-a-projection',
      RpKeysConstants.video360YawKey: 900,
      RpKeysConstants.video360PitchKey: -900,
    });

    expect(settings.video360Projection, Video360Projection.equirectangular);
    expect(settings.video360Yaw, 180);
    expect(settings.video360Pitch, -90);
  });

  test('mpv HDR and software video effects default and persist', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoHdrToneMappingEnabled, isFalse);
    expect(defaults.videoHdrToneMappingAutoDetect, isFalse);
    expect(defaults.mpvHdr10PlusToneMappingEnabled, isFalse);
    expect(defaults.mpvYcgcoConversionEnabled, isFalse);
    expect(
      defaults.videoSdrLuminanceNits,
      Settings.defaultVideoSdrLuminanceNits,
    );
    expect(
      defaults.mpvVideoEffectStrengthPercent,
      Settings.defaultMpvVideoEffectStrengthPercent,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.videoHdrToneMappingAutoDetectKey: 'invalid',
      }).videoHdrToneMappingAutoDetect,
      isFalse,
    );
    expect(defaults.mpvVideoEffect, MpvVideoEffect.none);
    expect(defaults.effectiveMpvVideoEffectStack, isEmpty);

    final restored = Settings.fromJson(
      Settings(
        videoHdrToneMappingEnabled: true,
        videoHdrToneMappingAutoDetect: true,
        mpvHdr10PlusToneMappingEnabled: true,
        mpvYcgcoConversionEnabled: true,
        videoSdrLuminanceNits: 125,
        mpvVideoEffect: MpvVideoEffect.deblock,
        mpvVideoEffectStrengthPercent: 150,
      ).toJson(),
    );
    expect(restored.videoHdrToneMappingEnabled, isTrue);
    expect(restored.videoHdrToneMappingAutoDetect, isTrue);
    expect(restored.mpvHdr10PlusToneMappingEnabled, isTrue);
    expect(restored.mpvYcgcoConversionEnabled, isTrue);
    expect(restored.videoSdrLuminanceNits, 125);
    expect(restored.mpvVideoEffect, MpvVideoEffect.deblock);
    expect(restored.mpvVideoEffectStrengthPercent, 150);
    expect(
      restored.effectiveMpvVideoEffectStack,
      [MpvVideoEffect.deblock],
    );
    final bounded = Settings.fromJson({
      RpKeysConstants.videoSdrLuminanceNitsKey: 900,
      RpKeysConstants.mpvVideoEffectStrengthPercentKey: -10,
    });
    expect(bounded.videoSdrLuminanceNits, Settings.maxVideoSdrLuminanceNits);
    expect(
      bounded.mpvVideoEffectStrengthPercent,
      Settings.minMpvVideoEffectStrengthPercent,
    );
  });

  test('automatic HDR detection uses transfer or tagged signal peak', () {
    expect(
      VideoProcessingController.isHdrVideoSignal(transfer: 'pq'),
      isTrue,
    );
    expect(
      VideoProcessingController.isHdrVideoSignal(transfer: 'HLG'),
      isTrue,
    );
    expect(
      VideoProcessingController.isHdrVideoSignal(signalPeak: 1.25),
      isTrue,
    );
    expect(
      VideoProcessingController.isHdrVideoSignal(
        transfer: 'bt.2020',
        signalPeak: 1.0,
      ),
      isFalse,
    );
    expect(
      VideoProcessingController.isHdrVideoSignal(signalPeak: double.nan),
      isFalse,
    );
  });

  test('ordered mpv effect stack persists and migrates legacy effect setting',
      () {
    final oldSettings = Settings.fromJson({
      RpKeysConstants.mpvVideoEffectKey: MpvVideoEffect.soften.name,
    });
    expect(
      oldSettings.effectiveMpvVideoEffectStack,
      [MpvVideoEffect.soften],
    );

    final settings = Settings(
      mpvVideoEffect: MpvVideoEffect.grayscale,
      mpvVideoEffectStack: [
        MpvVideoEffect.deband,
        MpvVideoEffect.grayscale,
        MpvVideoEffect.contrastAdaptiveSharpen,
      ],
    );
    final restored = Settings.fromJson(settings.toJson());
    expect(
      restored.effectiveMpvVideoEffectStack,
      [
        MpvVideoEffect.deband,
        MpvVideoEffect.grayscale,
        MpvVideoEffect.contrastAdaptiveSharpen,
      ],
    );
  });

  test('mpv ordered effect stack builds the selected filter order', () {
    expect(
      VideoProcessingController.mpvVideoEffectStackFilterGraph([
        MpvVideoEffect.grayscale,
        MpvVideoEffect.contrastAdaptiveSharpen,
        MpvVideoEffect.frameDoubler,
      ], sourceFrameRate: 23.976),
      'lavfi=[hue=s=0,cas=0.8,minterpolate=fps=47.952:mi_mode=mci]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectStackFilterGraph([
        MpvVideoEffect.deband,
        MpvVideoEffect.deband,
        MpvVideoEffect.none,
      ]),
      'lavfi=[deband=1thr=0.02:2thr=0.02:3thr=0.02:range=16:blur=1]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectStackFilterGraph(
        [MpvVideoEffect.sharpen, MpvVideoEffect.denoise],
        strengthPercent: 50,
      ),
      'lavfi=[unsharp=5:5:0.4:5:5:0,hqdn3d=1:0.75:1.5:1.5]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectStackFilterGraph(
        [MpvVideoEffect.contrastAdaptiveSharpen],
        strengthPercent: 200,
      ),
      'lavfi=[cas=1]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectStackFilterGraph(
        [MpvVideoEffect.sharpen, MpvVideoEffect.denoise],
        strengthPercent: 0,
      ),
      isNull,
    );
    expect(
      () => VideoProcessingController.mpvVideoEffectStackFilterGraph(
        [MpvVideoEffect.sharpen],
        strengthPercent: 201,
      ),
      throwsRangeError,
    );
    expect(
      () => VideoProcessingController.mpvVideoEffectStackFilterGraph(
        [MpvVideoEffect.frameDoubler],
      ),
      throwsArgumentError,
    );
  });

  test('HDR tone mapping graphs respect bounded SDR reference luminance', () {
    expect(
      VideoProcessingController.hdrToneMappingFilterGraphForNits(125),
      contains('zscale=transfer=linear:npl=125'),
    );
    expect(
      VideoProcessingController.hdr10PlusToneMappingFilterGraph,
      contains('tonemapping=st2094-40'),
    );
    expect(
      () => VideoProcessingController.hdrToneMappingFilterGraphForNits(301),
      throwsRangeError,
    );
  });

  test('YCgCo conversion graph preserves explicit source color metadata', () {
    expect(
      VideoProcessingController.mpvYcgcoFilterGraph(
        colorMatrix: 'bt.709',
        primaries: 'bt.709',
        transfer: 'bt.709',
        colorLevels: 'tv',
      ),
      'lavfi=[colorspace=iall=bt709:iprimaries=bt709:itrc=bt709:'
      'irange=tv:space=ycgco:primaries=bt709:trc=bt709:range=tv]',
    );
    expect(
      VideoProcessingController.mpvYcgcoFilterGraph(
        colorMatrix: 'unknown',
        primaries: 'bt.709',
        transfer: 'bt.709',
        colorLevels: 'tv',
      ),
      isNull,
    );
    expect(
      VideoProcessingController.mpvYcgcoFilterGraph(
        colorMatrix: 'bt.709',
        primaries: null,
        transfer: 'bt.709',
        colorLevels: 'tv',
      ),
      isNull,
    );
    expect(
      VideoProcessingController.mpvYcgcoFilterGraph(
        colorMatrix: 'bt.709',
        primaries: 'bt.709',
        transfer: null,
        colorLevels: 'tv',
      ),
      isNull,
    );
    expect(
      VideoProcessingController.mpvYcgcoFilterGraph(
        colorMatrix: 'bt.709',
        primaries: 'bt.709',
        transfer: 'bt.709',
        colorLevels: null,
      ),
      isNull,
    );
  });

  test('mpv source frame rates are bounded for 2x interpolation', () {
    expect(
      VideoProcessingController.parseMpvSourceFrameRate('29.970'),
      29.970,
    );
    expect(
      VideoProcessingController.parseMpvSourceFrameRate('0'),
      isNull,
    );
    expect(
      VideoProcessingController.parseMpvSourceFrameRate('60.01'),
      isNull,
    );
    expect(
      VideoProcessingController.parseMpvSourceFrameRate('N/A'),
      isNull,
    );
  });

  test('VapourSynth script path defaults empty and persists', () {
    expect(Settings.fromJson({}).mpvVapourSynthScriptPath, isEmpty);

    final restored = Settings.fromJson(
      Settings(mpvVapourSynthScriptPath: '/home/user/filters/test.vpy')
          .toJson(),
    );

    expect(restored.mpvVapourSynthScriptPath, '/home/user/filters/test.vpy');
  });

  test('VapourSynth filter graph safely delimits script paths', () {
    expect(
      VideoProcessingController.vapourSynthFilterGraph(
        '/home/user/video filters/a,b:c].vpy',
      ),
      r'vapoursynth=file=[/home/user/video filters/a\,b\:c\].vpy]',
    );
  });

  test('360 projection filter graph uses the selected projection and view', () {
    expect(
      VideoProcessingController.video360FilterGraph(
        projection: Video360Projection.equirectangular,
        yaw: 30,
        pitch: -15,
      ),
      'lavfi=[v360=input=equirect:output=flat:yaw=30:pitch=-15:'
      'h_fov=90:v_fov=90]',
    );
    expect(
      VideoProcessingController.video360FilterGraph(
        projection: Video360Projection.dualFisheye,
        yaw: 0,
        pitch: 0,
      ),
      'lavfi=[v360=input=dfisheye:output=flat:yaw=0:pitch=0:'
      'h_fov=90:v_fov=90]',
    );
  });

  test('360 pointer view adjustments wrap yaw and clamp pitch', () {
    expect(
      VideoProcessingController.adjustedVideo360Angles(
        yaw: 179,
        pitch: 85,
        yawDelta: 5,
        pitchDelta: 20,
      ),
      (yaw: -176, pitch: 90),
    );
    expect(
      VideoProcessingController.adjustedVideo360Angles(
        yaw: -179,
        pitch: -85,
        yawDelta: -5,
        pitchDelta: -20,
      ),
      (yaw: 176, pitch: -90),
    );
  });

  test('360 projection auto-detection uses conservative dimensions', () {
    expect(
      VideoProcessingController.detectVideo360Projection(
        width: 5760,
        height: 2880,
      ),
      Video360Projection.equirectangular,
    );
    expect(
      VideoProcessingController.detectVideo360Projection(
        width: 5760,
        height: 3840,
      ),
      Video360Projection.cubeMap3x2,
    );
    expect(
      VideoProcessingController.detectVideo360Projection(
        width: 1920,
        height: 960,
      ),
      isNull,
    );
  });

  test('mpv stereo output maps packed source formats to FFmpeg stereo3d', () {
    expect(
      VideoProcessingController.mpvStereoFilterGraph(
        layout: VideoStereoLayout.sideBySide,
        eye: VideoStereoEye.left,
        output: MpvStereoOutput.redCyanAnaglyph,
      ),
      'lavfi=[stereo3d=in=sbs2l:out=arcd]',
    );
    expect(
      VideoProcessingController.mpvStereoFilterGraph(
        layout: VideoStereoLayout.topBottom,
        eye: VideoStereoEye.right,
        output: MpvStereoOutput.mono,
      ),
      'lavfi=[stereo3d=in=tb2l:out=mr]',
    );
    expect(
      VideoProcessingController.mpvStereoFilterGraph(
        layout: VideoStereoLayout.sideBySide,
        eye: VideoStereoEye.left,
        output: MpvStereoOutput.sideBySide,
        stereoIn: 'sbs2r',
      ),
      'lavfi=[stereo3d=in=sbs2r:out=sbsl]',
    );
    expect(
      VideoProcessingController.mpvStereoFilterGraph(
        layout: VideoStereoLayout.topBottom,
        eye: VideoStereoEye.left,
        output: MpvStereoOutput.redCyanAnaglyph,
        stereoIn: 'ab2r',
      ),
      'lavfi=[stereo3d=in=ab2r:out=arcd]',
    );
    expect(
      VideoProcessingController.mpvStereoFilterGraph(
        layout: VideoStereoLayout.sideBySide,
        eye: VideoStereoEye.left,
        output: MpvStereoOutput.sideBySide,
        swapEyes: true,
        stereoIn: 'sbs2r',
      ),
      'lavfi=[stereo3d=in=sbs2l:out=sbsl]',
    );
    expect(
      VideoProcessingController.mpvStereoFilterGraph(
        layout: VideoStereoLayout.topBottom,
        eye: VideoStereoEye.left,
        output: MpvStereoOutput.redCyanAnaglyph,
        swapEyes: true,
        stereoIn: 'tb2l',
      ),
      'lavfi=[stereo3d=in=tb2r:out=arcd]',
    );
    for (final (output, format) in [
      (MpvStereoOutput.redCyanGray, 'arcg'),
      (MpvStereoOutput.redCyanHalfColor, 'arch'),
      (MpvStereoOutput.redCyanColor, 'arcc'),
      (MpvStereoOutput.greenMagentaGray, 'agmg'),
      (MpvStereoOutput.greenMagentaHalfColor, 'agmh'),
      (MpvStereoOutput.greenMagentaColor, 'agmc'),
      (MpvStereoOutput.greenMagentaDubois, 'agmd'),
      (MpvStereoOutput.yellowBlueGray, 'aybg'),
      (MpvStereoOutput.yellowBlueHalfColor, 'aybh'),
      (MpvStereoOutput.yellowBlueColor, 'aybc'),
      (MpvStereoOutput.yellowBlueDubois, 'aybd'),
      (MpvStereoOutput.redGreenGray, 'argg'),
      (MpvStereoOutput.rowInterleaved, 'irl'),
      (MpvStereoOutput.columnInterleaved, 'icl'),
      (MpvStereoOutput.checkerboard, 'chl'),
    ]) {
      expect(
        VideoProcessingController.mpvStereoFilterGraph(
          layout: VideoStereoLayout.sideBySide,
          eye: VideoStereoEye.left,
          output: output,
        ),
        'lavfi=[stereo3d=in=sbs2l:out=$format]',
      );
    }
  });

  test('stereo layout detection only accepts explicit packed 3D metadata', () {
    expect(
      VideoProcessingController.detectVideoStereoLayout(stereoIn: 'sbs2l'),
      VideoStereoLayout.sideBySide,
    );
    expect(
      VideoProcessingController.detectVideoStereoLayout(stereoIn: 'sbs2r'),
      VideoStereoLayout.sideBySide,
    );
    expect(
      VideoProcessingController.detectVideoStereoLayout(stereoIn: 'ab2l'),
      VideoStereoLayout.topBottom,
    );
    expect(
      VideoProcessingController.detectVideoStereoLayout(stereoIn: 'ab2r'),
      VideoStereoLayout.topBottom,
    );
    expect(
      VideoProcessingController.detectVideoStereoLayout(stereoIn: 'mono'),
      isNull,
    );
    expect(
      VideoProcessingController.detectVideoStereoLayout(stereoIn: null),
      isNull,
    );
  });

  test('mpv tone mapping and video effects map to tested libavfilter graphs',
      () {
    expect(
      VideoProcessingController.hdrToneMappingFilterGraph,
      contains('tonemap=tonemap=hable'),
    );
    expect(
      VideoProcessingController.mpvVideoEffectFilterGraph(
        MpvVideoEffect.grayscale,
      ),
      'lavfi=[hue=s=0]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectFilterGraph(
        MpvVideoEffect.none,
      ),
      isNull,
    );
    expect(
      VideoProcessingController.mpvVideoEffectFilterGraph(
        MpvVideoEffect.deblock,
      ),
      'lavfi=[deblock=filter=strong:block=8]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectFilterGraph(
        MpvVideoEffect.deband,
      ),
      'lavfi=[deband=1thr=0.02:2thr=0.02:3thr=0.02:range=16:blur=1]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectFilterGraph(
        MpvVideoEffect.soften,
      ),
      'lavfi=[gblur=sigma=1.5]',
    );
    expect(
      VideoProcessingController.mpvVideoEffectFilterGraph(
        MpvVideoEffect.autoLevels,
      ),
      'lavfi=[normalize=blackpt=black:whitept=white:smoothing=10]',
    );
  });

  test('mpv geometry filter graph combines transform, crop, and deinterlace',
      () {
    expect(
      VideoProcessingController.mpvVideoGeometryFilterGraph(
        transform: VideoTransform.identity,
        cropAspect: VideoCropAspect.original,
        cropLeft: 0,
        cropRight: 0,
        cropTop: 0,
        cropBottom: 0,
        deinterlaceEnabled: false,
      ),
      isNull,
    );
    expect(
      VideoProcessingController.mpvVideoGeometryFilterGraph(
        transform: VideoTransform.rotate90,
        cropAspect: VideoCropAspect.ratio16x9,
        cropLeft: 0,
        cropRight: 0,
        cropTop: 0,
        cropBottom: 0,
        deinterlaceEnabled: true,
      ),
      "lavfi=[transpose=clock,crop=w='min(iw,ih*16/9)':"
      "h='min(ih,iw/(16/9))',bwdif=mode=send_frame]",
    );
    expect(
      VideoProcessingController.mpvVideoGeometryFilterGraph(
        transform: VideoTransform.identity,
        cropAspect: VideoCropAspect.original,
        cropLeft: 10,
        cropRight: 20,
        cropTop: 30,
        cropBottom: 40,
        bottomMarginPercent: 0,
        deinterlaceEnabled: false,
      ),
      "lavfi=[crop=w='max(2,iw-10-20)':h='max(2,ih-30-40)':"
      "x='min(10,iw-2)':y='min(30,ih-2)']",
    );
    expect(
      VideoProcessingController.mpvVideoGeometryFilterGraph(
        transform: VideoTransform.identity,
        cropAspect: VideoCropAspect.original,
        cropLeft: 0,
        cropRight: 0,
        cropTop: 0,
        cropBottom: 0,
        bottomMarginPercent: 10,
        deinterlaceEnabled: false,
      ),
      "lavfi=[crop=w='max(2,iw-0-0)':"
      "h='max(2,ih-0-0-ih*10/100)':"
      "x='min(0,iw-2)':y='min(0,ih-2)']",
    );
    expect(
      VideoProcessingController.mpvVideoGeometryFilterGraph(
        transform: VideoTransform.identity,
        cropAspect: VideoCropAspect.original,
        cropLeft: 0,
        cropRight: 0,
        cropTop: 0,
        cropBottom: 0,
        bottomMarginPercent: 10,
        subtitleOnlyBottomMargin: true,
        deinterlaceEnabled: false,
      ),
      isNull,
    );
    for (final (aspect, ratio) in [
      (VideoCropAspect.ratio16x10, '16/10'),
      (VideoCropAspect.ratio185x100, '37/20'),
      (VideoCropAspect.ratio235x100, '47/20'),
    ]) {
      final graph = VideoProcessingController.mpvVideoGeometryFilterGraph(
        transform: VideoTransform.identity,
        cropAspect: aspect,
        cropLeft: 0,
        cropRight: 0,
        cropTop: 0,
        cropBottom: 0,
        deinterlaceEnabled: false,
      );
      expect(graph, contains("crop=w='min(iw,ih*$ratio)'"));
    }
    expect(
      Settings.fromJson(
        Settings(videoCropAspect: VideoCropAspect.ratio235x100).toJson(),
      ).videoCropAspect,
      VideoCropAspect.ratio235x100,
    );
  });

  test('video color shortcuts step by one and clamp to each control range', () {
    expect(
      VideoProcessingController.adjustedColorValue(
        VideoColorControl.brightness,
        0,
        -1,
      ),
      -1,
    );
    expect(
      VideoProcessingController.adjustedColorValue(
        VideoColorControl.contrast,
        100,
        1,
      ),
      100,
    );
    expect(
      VideoProcessingController.adjustedColorValue(
        VideoColorControl.hue,
        179,
        1,
      ),
      180,
    );
    expect(
      VideoProcessingController.adjustedColorValue(
        VideoColorControl.hue,
        -180,
        -1,
      ),
      -180,
    );
  });

  test('bottom-margin shortcut cycles through supported percentage steps', () {
    expect(
      VideoProcessingController.nextVideoBottomMarginPercent(0),
      5,
    );
    expect(
      VideoProcessingController.nextVideoBottomMarginPercent(25),
      30,
    );
    expect(
      VideoProcessingController.nextVideoBottomMarginPercent(30),
      0,
    );
  });
}
