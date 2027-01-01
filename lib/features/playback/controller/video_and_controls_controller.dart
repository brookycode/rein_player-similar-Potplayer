import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/audio_equalizer_controller.dart';
import 'package:rein_player/features/playback/controller/audio_track_controller.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/controller/chapter_title_skip_policy.dart';
import 'package:rein_player/features/playback/controller/playback_repeat_policy.dart';
import 'package:rein_player/features/playback/controller/playback_shuffle_queue.dart';
import 'package:rein_player/features/playback/controller/playback_skip_policy.dart';
import 'package:rein_player/features/playback/controller/playback_skip_interval_policy.dart';
import 'package:rein_player/features/playback/controller/reopen_item_policy.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/controller/misc_preset_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/constants/rp_extensions.dart';
import 'package:rein_player/utils/device/rp_device_utils.dart';
import 'package:rein_player/utils/extensions/media_extensions.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';
import 'package:rein_player/utils/helpers/linux_v4l2_timeshift.dart';
import 'package:rein_player/utils/helpers/disc_resume_policy.dart';
import 'package:rein_player/utils/helpers/linux_dvb_timeshift.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

import '../../../core/video_player.dart';
import '../../../utils/constants/rp_sizes.dart';
import 'controls_controller.dart';

class VideoAndControlController extends GetxController {
  static VideoAndControlController get to => Get.find();

  final storage = RpLocalStorage();

  final isVideoPlaying = false.obs;
  final isVideoCompleted = false.obs;
  final isFullScreenMode = false.obs;
  Rx<String> currentVideoUrl = "".obs;
  Rx<VideoOrAudioItem?> currentVideo = Rx<VideoOrAudioItem?>(null);
  VideoOrAudioItem? _lastSuccessfullyLoadedVideo;

  VideoOrAudioItem? get itemForReopen {
    final persistedPath = persistableLocalMediaPath(
      SettingsController.to.settings.lastOpenedLocalMediaPath,
    );
    final persistedItem = persistedPath == null
        ? null
        : VideoOrAudioItem(path.basename(persistedPath), persistedPath);
    return resolveReopenItem(
      currentItem: currentVideo.value,
      lastItem: _lastSuccessfullyLoadedVideo ?? persistedItem,
    );
  }

  Rx<double> videoAndControlScreenSize =
      RpSizes.minWindowAndControlScreenSize.obs;

  Player player = VideoPlayer.getInstance.player;
  late final videoPlayerController = VideoController(player);
  RxDouble reloadPlayerView = 0.0.obs;

  Timer? _positionSaveTimer;
  StreamSubscription<int>? _transitionSubscription;
  StreamSubscription<Playlist>? _mpvPlaylistSubscription;
  Worker? _windowMediaWorker;
  Worker? _windowPlaybackWorker;
  Worker? _screenSaverWorker;
  bool? _screenSaverIsInhibited;
  final PlaybackShuffleQueue _shuffleQueue = PlaybackShuffleQueue();
  PlaylistItem? _preparedSeamlessNextItem;
  bool _hasPreparedNextSelection = false;
  int _lastNativeTransitionCount = 0;
  int _lastMpvPlaylistIndex = -1;
  int? _preparedMpvQueueIndex;
  bool _adoptingMpvTransition = false;
  final Set<int> _checkedChapterTitleIndexes = {};
  final Set<String> _reportedChapterTitleSkipErrors = {};
  String? _chapterTitleSkipMediaLocation;
  String? _chapterTitleSkipPolicyFingerprint;
  int? _lastChapterTitleSkipCheckSecond;
  bool _chapterTitleSkipInProgress = false;
  String? _lastSkippedIntervalKey;
  String? _ignoredBackwardSkipIntervalKey;
  int? _ignoredBackwardSkipTargetMilliseconds;

  @override
  void onInit() {
    super.onInit();
    if (!Platform.isLinux) return;
    _windowMediaWorker = ever(
      currentVideoUrl,
      (_) => _updateWindowStayOnTopState(),
    );
    _windowPlaybackWorker = ever(
      isVideoPlaying,
      (_) => _updateWindowStayOnTopState(),
    );
    _screenSaverWorker = ever(
      isVideoPlaying,
      (_) => unawaited(syncScreenSaverInhibition()),
    );
  }

  @override
  void onReady() {
    super.onReady();
    _updateWindowStayOnTopState();
    unawaited(syncScreenSaverInhibition());
  }

  @override
  void dispose() async {
    await _stopPositionSaver();
    await _transitionSubscription?.cancel();
    await _mpvPlaylistSubscription?.cancel();
    _windowMediaWorker?.dispose();
    _windowPlaybackWorker?.dispose();
    _screenSaverWorker?.dispose();
    if (_screenSaverIsInhibited == true) {
      try {
        await NativePlaybackBackendController.to.setScreenSaverInhibited(false);
      } on Exception catch (error) {
        DeveloperLogController.to.log(
          'Could not release the desktop screen saver inhibition: $error',
        );
      }
    }
    super.dispose();
    await videoPlayerController.player.dispose();
    videoPlayerController.player.dispose();
  }

  void _updateWindowStayOnTopState() {
    if (!Get.isRegistered<WindowActionsController>()) return;
    WindowActionsController.to.updatePlaybackState(
      hasMedia: currentVideoUrl.value.isNotEmpty,
      isPlaying: isVideoPlaying.value,
    );
  }

  Future<void> syncScreenSaverInhibition() async {
    if (!Platform.isLinux) return;
    final shouldInhibit =
        SettingsController.to.settings.preventScreenSaverDuringPlayback &&
        isVideoPlaying.value;
    if (_screenSaverIsInhibited == shouldInhibit) return;
    try {
      await NativePlaybackBackendController.to.setScreenSaverInhibited(
        shouldInhibit,
      );
      _screenSaverIsInhibited = shouldInhibit;
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not update desktop screen saver inhibition: $error',
      );
      RpSnackbar.error(
        message: LocaleKeys.preferencesScreenSaverInhibitFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  // Load saved position for a video
  bool _shouldRememberPosition(VideoOrAudioItem media) {
    if (!AlbumController.to.shouldRememberPlaybackPositions()) return false;
    final settings = SettingsController.to.settings;
    final isAudio = RpFileExtensions.audioExtensions.contains(
      media.extension.toLowerCase(),
    );
    return isAudio
        ? settings.rememberAudioPlaybackPositions
        : settings.rememberVideoPlaybackPositions;
  }

  int? _getSavedPosition(VideoOrAudioItem media) {
    try {
      if (!_shouldRememberPosition(media)) return null;
      final positions = storage.readData<Map>(
        RpKeysConstants.videoPositionsKey,
      );
      if (positions == null) return null;

      final position = positions[media.location];
      return position != null ? position['position'] as int : null;
    } catch (e) {
      return null;
    }
  }

  // Save current position to storage
  Future<void> _saveCurrentPosition() async {
    try {
      final video = currentVideo.value;
      if (video == null || !_shouldRememberPosition(video)) {
        return;
      }
      final position = ControlsController.to.videoPosition.value;

      if (video.sourceDevice ==
              LinuxMediaInputLocations.liveScreenCaptureSourceDevice ||
          video.audioCaptureDevice != null ||
          video.isDvbTimeshift ||
          video.isV4l2Timeshift ||
          position == null) {
        return;
      }
      // Don't save if <5 seconds
      if (position.inSeconds < 5) return;

      final duration = ControlsController.to.videoDuration.value;
      if (duration != null && position.inSeconds > duration.inSeconds - 10) {
        // Don't save if within 10 seconds of end (video completed)
        return;
      }

      final positions =
          storage.readData<Map>(RpKeysConstants.videoPositionsKey) ?? {};
      positions[video.location] = {
        'position': position.inSeconds,
        'lastWatched': DateTime.now().toIso8601String(),
      };

      await storage.saveData(RpKeysConstants.videoPositionsKey, positions);
    } catch (e) {
      // do nothing
    }
  }

  // Start periodic position saving
  void _startPositionSaver() {
    _positionSaveTimer?.cancel();
    _positionSaveTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _saveCurrentPosition(),
    );
  }

  // Stop and save position
  Future<void> _stopPositionSaver() async {
    _positionSaveTimer?.cancel();
    await _saveCurrentPosition();
  }

  /// load media file from url
  Future<void> loadVideoFromUrl(
    VideoOrAudioItem media, {
    bool play = true,
    bool saveCurrentPosition = true,
  }) async {
    final isLiveScreenCapture =
        media.sourceDevice ==
        LinuxMediaInputLocations.liveScreenCaptureSourceDevice;
    final isLiveAudioCapture =
        media.audioCaptureDevice != null && !media.isV4l2Timeshift;
    final isLiveCapture = isLiveScreenCapture || isLiveAudioCapture;
    final isLiveSource =
        isLiveCapture || media.isDvbTimeshift || media.isV4l2Timeshift;
    final isOpticalDisc =
        Platform.isLinux &&
        LinuxMediaInputLocations.isOpticalDisc(media.location);
    if (!media.isDvbTimeshift) {
      await LinuxDvbTimeshiftManager.stop();
    }
    if (!media.isV4l2Timeshift) {
      await LinuxV4l2TimeshiftManager.stop();
    }
    await ControlsController.to.releaseDiscImageForPlayback(media.location);
    await SubtitleController.to.resetExternalSubtitleForMediaChange();
    // Save position of previous video before switching
    if (saveCurrentPosition) await _saveCurrentPosition();
    if (Platform.isLinux && Get.isRegistered<MiscPresetController>()) {
      await MiscPresetController.to.applyMatchingPreset(media);
    }
    final subtitleDisplayEnabled = isOpticalDisc
        ? SettingsController.to.settings.discSubtitlesEnabled
        : SettingsController.to.settings.isSubtitleEnabled;
    SubtitleController.to.isSubtitleEnabled.value = subtitleDisplayEnabled;
    _preparedSeamlessNextItem = null;
    _hasPreparedNextSelection = false;

    // if (currentVideo.value?.location == media.location) return;
    currentVideoUrl.value = media.location;
    currentVideo.value = media;
    _resetChapterTitleSkipState(media.location);
    ControlsController.to.resetVideoProgress();

    // Load bookmarks for new video
    if (!isLiveSource) {
      await BookmarkController.to.loadBookmarksForVideo(media.location);
    }
    _lastSkippedIntervalKey = null;

    // Auto-load PBF file if exists
    if (!isLiveSource) {
      await ABLoopController.to.autoLoadPBFForVideo(media.location);
    }

    VolumeController.to.currentVolume.value =
        VolumeController.to.currentVolume.value == 0
        ? RpSizes.defaultVolume
        : VolumeController.to.currentVolume.value;

    final windowSize = await RpDeviceUtils.getWindowFrameSize();
    if (windowSize.height == RpSizes.initialAppWindowSize.height &&
        windowSize.width == RpSizes.initialAppWindowSize.width) {
      await RpDeviceUtils.setWindowFrameSize(
        RpSizes.initialVideoLoadedAppWidowSize,
      );
    }

    final playbackBackend = SettingsController.to.settings.playbackBackend;
    // Add media streams to gather info.
    if (!isLiveCapture || playbackBackend != PlaybackBackendKind.mpv) {
      addMediaStreamsForInfo();
    }
    await NativePlaybackBackendController.to.setBackend(
      playbackBackend,
      videoSink: SettingsController.to.settings.gstreamerVideoSink,
    );
    final equalizer = Get.isRegistered<AudioEqualizerController>()
        ? AudioEqualizerController.to
        : Get.put(AudioEqualizerController());
    try {
      String? v4l2TimeshiftLocation;
      if (media.isV4l2Timeshift) {
        final devicePath = media.sourceDevice;
        if (devicePath == null) {
          throw StateError('The V4L2 timeshift device path is missing.');
        }
        v4l2TimeshiftLocation = await LinuxV4l2TimeshiftManager.start(
          devicePath: devicePath,
          audioCaptureDevice: media.audioCaptureDevice,
        );
      }
      final playbackLocation =
          v4l2TimeshiftLocation ?? media.playbackLocation ?? media.location;
      if (playbackBackend == PlaybackBackendKind.mpv) {
        final audioOutputDevice =
            SettingsController.to.settings.mpvAudioOutputDevice;
        if (audioOutputDevice.isNotEmpty && audioOutputDevice != 'auto') {
          await videoPlayerController.player.setAudioDevice(
            AudioDevice(audioOutputDevice, ''),
          );
        }
        await SubtitleController.to.applyLoadingPreferences(
          isOpticalDisc: LinuxMediaInputLocations.isOpticalDisc(media.location),
        );
        await videoPlayerController.player.open(Media(playbackLocation));
        if (!isLiveSource &&
            SettingsController.to.settings.autoLoadExternalAudio &&
            RpFileExtensions.videoExtensions.contains(
              media.extension.toLowerCase(),
            )) {
          await AudioTrackController.to.loadMatchingExternalAudio(
            media.location,
          );
        }
      } else {
        await NativePlaybackBackendController.to.open(
          playbackLocation,
          sourceDevice: media.isV4l2Timeshift ? null : media.sourceDevice,
          audioCaptureDevice: media.isV4l2Timeshift
              ? null
              : media.audioCaptureDevice,
        );
      }
      await equalizer.applyCurrentSettings();
    } catch (error) {
      if (media.isV4l2Timeshift) {
        await LinuxV4l2TimeshiftManager.stop();
      }
      rethrow;
    }
    if (!isLiveSource) {
      _lastSuccessfullyLoadedVideo = media;
      await SettingsController.to.updateLastOpenedLocalMediaPath(
        persistableLocalMediaPath(media.location) ?? '',
      );
    }
    if (!isLiveSource && Get.isRegistered<VideoProcessingController>()) {
      await VideoProcessingController.to.applyToActiveBackend();
    }
    if (!isLiveSource) {
      await PlaybackSpeedController.to.applyCurrentSpeed();
    }
    if (!isLiveScreenCapture) await VolumeController.to.ensureVolume();

    // Restore saved position (wait a bit for player to be ready)
    final discResumeBehavior =
        SettingsController.to.settings.discResumeBehavior;
    final storedPosition = isLiveSource ? null : _getSavedPosition(media);
    final shouldPrompt = shouldPromptDiscResume(
      isOpticalDisc: isOpticalDisc,
      behavior: discResumeBehavior,
      savedPosition: storedPosition,
    );
    final promptAccepted = shouldPrompt
        ? await _confirmOpticalDiscResume()
        : null;
    final resumeDecision = resolveDiscResumeDecision(
      isOpticalDisc: isOpticalDisc,
      behavior: discResumeBehavior,
      savedPosition: storedPosition,
      promptAccepted: promptAccepted,
    );
    final savedPosition = resumeDecision.positionSeconds;
    final startOpticalDiscFromBeginning = resumeDecision.skipIntro;
    if (savedPosition != null && savedPosition > 5) {
      // Small delay to ensure player is ready
      await Future.delayed(const Duration(milliseconds: 100));
      if (playbackBackend == PlaybackBackendKind.mpv) {
        await videoPlayerController.player.seek(
          Duration(seconds: savedPosition),
        );
      } else {
        await NativePlaybackBackendController.to.seek(savedPosition.toDouble());
      }
    } else {
      final settings = SettingsController.to.settings;
      final introSeconds =
          isLiveSource ||
              startOpticalDiscFromBeginning ||
              !settings.skipFeatureEnabled
          ? 0
          : settings.skipIntroSeconds;
      if (introSeconds > 0) {
        final duration = ControlsController.to.videoDuration.value;
        final requestedPosition = Duration(seconds: introSeconds);
        final maximumPosition = duration == null
            ? requestedPosition
            : duration - const Duration(seconds: 1);
        final introPosition = requestedPosition <= maximumPosition
            ? requestedPosition
            : maximumPosition;
        if (introPosition > Duration.zero) {
          if (playbackBackend == PlaybackBackendKind.mpv) {
            await videoPlayerController.player.seek(introPosition);
          } else {
            await NativePlaybackBackendController.to.seek(
              introPosition.inMilliseconds / 1000,
            );
          }
        }
      }
    }

    if (!isLiveSource && !subtitleDisplayEnabled) {
      await SubtitleController.to.disableSubtitle(
        persistPreference: !isOpticalDisc,
      );
    }

    if (play) {
      if (playbackBackend == PlaybackBackendKind.mpv) {
        await videoPlayerController.player.play();
      } else {
        await NativePlaybackBackendController.to.play();
      }
    } else {
      if (playbackBackend == PlaybackBackendKind.mpv) {
        await videoPlayerController.player.pause();
      } else {
        await NativePlaybackBackendController.to.pause();
      }
    }

    if (!isLiveSource) await _prepareSeamlessNext();

    // Start saving position periodically
    _startPositionSaver();
  }

  Future<bool> _confirmOpticalDiscResume() async {
    final shouldResume = await Get.dialog<bool>(
      AlertDialog(
        title: Text(LocaleKeys.linuxDiscResumePromptTitle.tr),
        content: Text(LocaleKeys.linuxDiscResumePromptMessage.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(LocaleKeys.linuxDiscStartOver.tr),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: Text(LocaleKeys.linuxDiscResumeNow.tr),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    return shouldResume == true;
  }

  void addMediaStreamsForInfo() {
    final playbackBackend = SettingsController.to.settings.playbackBackend;
    if (playbackBackend != PlaybackBackendKind.mpv) {
      final nativeController = NativePlaybackBackendController.to;
      _lastNativeTransitionCount = nativeController.transitionCount.value;
      _transitionSubscription ??= nativeController.transitionCount.listen(
        _handleNativeTransition,
      );
      nativeController.isPlaying.listen((playing) {
        isVideoPlaying.value = playing;
      });
      nativeController.duration.listen((duration) {
        ControlsController.to.videoDuration.value = duration;
      });
      nativeController.position.listen((position) {
        ControlsController.to.videoPosition.value = position;
        ControlsController.to.updateProgressFromPosition();
        if (position != null) {
          _handlePlaybackSkipInterval(position);
          _handleOutroSkip(position);
        }
      });
      nativeController.completed.listen((completed) async {
        if (completed) {
          await _handlePlaybackCompleted();
        }
      });
      return;
    }

    _mpvPlaylistSubscription ??= player.stream.playlist.listen(
      _handleMpvPlaylist,
    );

    /// playing listener
    player.stream.playing.listen((playing) {
      isVideoPlaying.value = playing;
    });

    /// duration listener
    player.stream.duration.listen((duration) {
      ControlsController.to.videoDuration.value = duration;
    });

    /// current video position listener
    player.stream.position.listen((position) {
      ControlsController.to.videoPosition.value = position;
      ControlsController.to.updateProgressFromPosition();
      _checkChapterTitleSkip(position);
      _handlePlaybackSkipInterval(position);
      _handleOutroSkip(position);
    });

    /// current video completion status
    player.stream.completed.listen((isCompleted) async {
      if (isCompleted && !isVideoCompleted.value) {
        await _handlePlaybackCompleted();
      }
    });
  }

  Future<void> skipChapter({required bool forward}) async {
    if (currentVideo.value == null) return;
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv) {
      final platform = player.platform;
      if (platform is! NativePlayer) {
        throw UnsupportedError('Chapter navigation is unavailable.');
      }
      final chapterCount = int.tryParse(
        await platform.getProperty('chapter-list/count'),
      );
      final currentChapter = int.tryParse(
        await platform.getProperty('chapter'),
      );
      if (chapterCount == null ||
          chapterCount < 2 ||
          currentChapter == null ||
          (forward && currentChapter >= chapterCount - 1) ||
          (!forward && currentChapter <= 0)) {
        RpSnackbar.error(message: LocaleKeys.playbackChapterUnavailable.tr);
        return;
      }
      await platform.command(['add', 'chapter', forward ? '1' : '-1']);
      return;
    }

    final skipped = await NativePlaybackBackendController.to.skipChapter(
      forward: forward,
    );
    if (!skipped) {
      RpSnackbar.error(message: LocaleKeys.playbackChapterUnavailable.tr);
    }
  }

  Future<void> refreshSeamlessQueue() => _prepareSeamlessNext();

  Future<void> _prepareSeamlessNext() async {
    final settings = SettingsController.to.settings;
    final backend = settings.playbackBackend;
    final nativeController = NativePlaybackBackendController.to;
    final isMpv = backend == PlaybackBackendKind.mpv;
    final isGStreamer = backend == PlaybackBackendKind.gstreamer;
    final isVlc = backend == PlaybackBackendKind.vlc;
    if ((!isMpv && !isGStreamer && !isVlc) ||
        ((isGStreamer || isVlc) && !nativeController.hasOpenedMedia) ||
        (isMpv && player.state.playlist.medias.isEmpty) ||
        currentVideo.value?.sourceDevice ==
            LinuxMediaInputLocations.liveScreenCaptureSourceDevice ||
        currentVideo.value?.audioCaptureDevice != null ||
        currentVideo.value?.isV4l2Timeshift == true ||
        currentVideo.value?.isDvbTimeshift == true) {
      if (isGStreamer || isVlc) {
        await nativeController.setNextMedia(null);
      }
      if (isMpv) await _removePreparedMpvQueue();
      _preparedSeamlessNextItem = null;
      _hasPreparedNextSelection = false;
      return;
    }
    if (!settings.seamlessPlayback) {
      if (isGStreamer || isVlc) {
        await nativeController.setNextMedia(null);
      }
      if (isMpv) await _removePreparedMpvQueue();
      _preparedSeamlessNextItem = null;
      _hasPreparedNextSelection = false;
      return;
    }

    final currentIndex = AlbumContentController.to
        .getIndexOfCurrentItemInPlaylist();
    if (currentIndex < 0) {
      if (isGStreamer || isVlc) {
        await nativeController.setNextMedia(null);
      }
      if (isMpv) await _removePreparedMpvQueue();
      _preparedSeamlessNextItem = null;
      _hasPreparedNextSelection = false;
      return;
    }

    if (isMpv && _preparedMpvQueueIndex != player.state.playlist.index) {
      _lastMpvPlaylistIndex = player.state.playlist.index;
    }
    final nextIndex = _chooseNextPlaylistIndex(currentIndex);
    final nextItem = nextIndex == null
        ? null
        : AlbumContentController.to.currentContent[nextIndex];
    final nextMedia = nextItem?.toVideoOrAudioItem();
    final location = nextMedia?.playbackLocation ?? nextMedia?.location;
    if (isGStreamer || isVlc) {
      _preparedSeamlessNextItem = nextItem;
      _hasPreparedNextSelection = true;
      final queued = await nativeController.setNextMedia(location);
      if (!queued) {
        _preparedSeamlessNextItem = null;
        _hasPreparedNextSelection = false;
      }
      return;
    }
    if (_preparedSeamlessNextItem == nextItem &&
        _preparedMpvQueueIndex != null &&
        _preparedMpvQueueIndex! < player.state.playlist.medias.length) {
      return;
    }
    await _removePreparedMpvQueue();
    if (nextItem == null || location == null) {
      _preparedSeamlessNextItem = null;
      _hasPreparedNextSelection = false;
      return;
    }
    try {
      await VideoPlayer.getInstance.setProperty('gapless-audio', 'yes');
      final queuedIndex = player.state.playlist.medias.length;
      await player.add(Media(location));
      _preparedMpvQueueIndex = queuedIndex;
      _preparedSeamlessNextItem = nextItem;
      _hasPreparedNextSelection = true;
    } catch (error) {
      _preparedMpvQueueIndex = null;
      _preparedSeamlessNextItem = null;
      _hasPreparedNextSelection = false;
      DeveloperLogController.to.log(
        'Could not queue the next mpv item for seamless playback: $error',
      );
      RpSnackbar.warning(
        message: LocaleKeys.playbackSeamlessPrepareFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> _removePreparedMpvQueue() async {
    final queueIndex = _preparedMpvQueueIndex;
    _preparedMpvQueueIndex = null;
    final playlist = player.state.playlist;
    if (queueIndex == null ||
        queueIndex <= playlist.index ||
        queueIndex >= playlist.medias.length) {
      return;
    }
    await player.remove(queueIndex);
  }

  void _handleMpvPlaylist(Playlist playlist) {
    if (_adoptingMpvTransition ||
        SettingsController.to.settings.playbackBackend !=
            PlaybackBackendKind.mpv ||
        !SettingsController.to.settings.seamlessPlayback ||
        playlist.index == _lastMpvPlaylistIndex) {
      return;
    }
    _lastMpvPlaylistIndex = playlist.index;
    final nextItem = _preparedSeamlessNextItem;
    final queueIndex = _preparedMpvQueueIndex;
    if (nextItem == null ||
        queueIndex == null ||
        playlist.index != queueIndex ||
        playlist.index < 0 ||
        playlist.index >= playlist.medias.length) {
      return;
    }
    _adoptingMpvTransition = true;
    unawaited(_finishMpvTransition(nextItem, playlist.index));
  }

  Future<void> _finishMpvTransition(
    PlaylistItem nextItem,
    int currentIndex,
  ) async {
    try {
      if (currentIndex > 0) await player.remove(currentIndex - 1);
      _lastMpvPlaylistIndex = player.state.playlist.index;
      await _adoptSeamlessNextItem(nextItem);
    } catch (error) {
      DeveloperLogController.to.log(
        'Could not adopt an mpv seamless transition: $error',
      );
      RpSnackbar.error(
        message: LocaleKeys.playbackSeamlessPrepareFailed.trParams({
          'error': error.toString(),
        }),
      );
    } finally {
      _adoptingMpvTransition = false;
    }
  }

  int? _chooseNextPlaylistIndex(int currentIndex) {
    final settings = SettingsController.to.settings;
    final playlist = AlbumContentController.to;
    return settings.shufflePlayback
        ? _shuffleQueue.nextIndex(
            itemLocations: playlist.currentContent
                .map((item) => item.location)
                .toList(),
            currentIndex: currentIndex,
            repeatPlaylist:
                settings.playbackRepeatMode == PlaybackRepeatMode.playlist,
          )
        : nextPlaybackIndex(
            repeatMode: settings.playbackRepeatMode,
            currentIndex: currentIndex,
            itemCount: playlist.currentContent.length,
          );
  }

  void _handleNativeTransition(int count) {
    if (count <= _lastNativeTransitionCount) return;
    _lastNativeTransitionCount = count;
    final nextItem = _preparedSeamlessNextItem;
    if (nextItem != null) unawaited(_adoptSeamlessNextItem(nextItem));
  }

  Future<void> _adoptSeamlessNextItem(PlaylistItem nextItem) async {
    final previousVideo = currentVideo.value;
    if (previousVideo != null) {
      final positions =
          storage.readData<Map>(RpKeysConstants.videoPositionsKey) ?? {};
      positions.remove(previousVideo.location);
      await storage.saveData(RpKeysConstants.videoPositionsKey, positions);
    }

    _preparedSeamlessNextItem = null;
    _hasPreparedNextSelection = false;
    _preparedMpvQueueIndex = null;
    final media = nextItem.toVideoOrAudioItem();
    currentVideoUrl.value = media.location;
    currentVideo.value = media;
    _resetChapterTitleSkipState(media.location);
    ControlsController.to.resetVideoProgress();
    await BookmarkController.to.loadBookmarksForVideo(media.location);
    await ABLoopController.to.autoLoadPBFForVideo(media.location);
    AlbumController.to.updateAlbumCurrentItemToPlay(nextItem.location);
    await AlbumController.to.dumpAllAlbumsToStorage();
    await _prepareSeamlessNext();
  }

  Future<void> _handlePlaybackCompleted() async {
    if (SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.mpv &&
        SettingsController.to.settings.seamlessPlayback &&
        _preparedSeamlessNextItem != null) {
      return;
    }
    if (isVideoCompleted.value) return;
    isVideoCompleted.value = true;

    final video = currentVideo.value;
    if (video != null) {
      final positions =
          storage.readData<Map>(RpKeysConstants.videoPositionsKey) ?? {};
      positions.remove(video.location);
      await storage.saveData(RpKeysConstants.videoPositionsKey, positions);
    }

    final settings = SettingsController.to.settings;
    final repeatMode = settings.playbackRepeatMode;
    if (repeatMode == PlaybackRepeatMode.currentItem && video != null) {
      await loadVideoFromUrl(video, saveCurrentPosition: false);
    } else {
      final playlist = AlbumContentController.to;
      final currentVideoIndex = playlist.getIndexOfCurrentItemInPlaylist();
      final preparedItem = _preparedSeamlessNextItem;
      final hadPreparedSelection = _hasPreparedNextSelection;
      _preparedSeamlessNextItem = null;
      _hasPreparedNextSelection = false;
      var nextIndex = hadPreparedSelection
          ? preparedItem == null
                ? null
                : playlist.currentContent.indexOf(preparedItem)
          : _chooseNextPlaylistIndex(currentVideoIndex);
      if (hadPreparedSelection &&
          preparedItem != null &&
          (nextIndex == null || nextIndex < 0)) {
        nextIndex = _chooseNextPlaylistIndex(currentVideoIndex);
      }

      if (nextIndex != null && nextIndex >= 0) {
        final nextItem =
            preparedItem != null &&
                preparedItem == playlist.currentContent[nextIndex]
            ? preparedItem
            : playlist.currentContent[nextIndex];
        await loadVideoFromUrl(
          nextItem.toVideoOrAudioItem(),
          saveCurrentPosition: false,
        );
        AlbumController.to.updateAlbumCurrentItemToPlay(nextItem.location);
        await AlbumController.to.dumpAllAlbumsToStorage();
      } else {
        final behavior = settings.playlistEndBehavior;
        if (behavior == PlaylistEndBehavior.showHomeScreen) {
          currentVideoUrl.value = '';
          currentVideo.value = null;
        } else if (behavior == PlaylistEndBehavior.shutdown) {
          WindowActionsController.to.closeWindow();
        }
      }
    }

    isVideoCompleted.value = false;
  }

  void _handleOutroSkip(Duration position) {
    final video = currentVideo.value;
    final duration = ControlsController.to.videoDuration.value;
    final settings = SettingsController.to.settings;
    final skipOutroSeconds = settings.skipFeatureEnabled
        ? settings.skipOutroSeconds
        : 0;
    if (video == null ||
        video.isDvbTimeshift ||
        isVideoCompleted.value ||
        !shouldSkipOutro(
          position: position,
          duration: duration,
          skipSeconds: skipOutroSeconds,
        )) {
      return;
    }

    unawaited(_handlePlaybackCompleted());
  }

  void _handlePlaybackSkipInterval(Duration position) {
    final settings = SettingsController.to.settings;
    final video = currentVideo.value;
    if (!settings.skipFeatureEnabled) {
      _lastSkippedIntervalKey = null;
      return;
    }
    if (video == null ||
        video.audioCaptureDevice != null ||
        video.isDvbTimeshift ||
        video.isV4l2Timeshift ||
        video.sourceDevice ==
            LinuxMediaInputLocations.liveScreenCaptureSourceDevice) {
      return;
    }
    final interval = skipIntervalAtPosition(
      intervals: settings.playbackSkipIntervals,
      positionMilliseconds: position.inMilliseconds,
    );
    if (interval == null) {
      _lastSkippedIntervalKey = null;
      if (_ignoredBackwardSkipTargetMilliseconds == null) {
        _ignoredBackwardSkipIntervalKey = null;
      }
      return;
    }
    final key =
        '${video.location}:${interval.startMilliseconds}:${interval.endMilliseconds}';
    if (_ignoredBackwardSkipIntervalKey == key) {
      _ignoredBackwardSkipTargetMilliseconds = null;
      return;
    }
    _ignoredBackwardSkipIntervalKey = null;
    _ignoredBackwardSkipTargetMilliseconds = null;
    if (_lastSkippedIntervalKey == key) return;
    _lastSkippedIntervalKey = key;
    unawaited(
      ControlsController.to
          .seekTo(Duration(milliseconds: interval.endMilliseconds))
          .catchError((Object error) {
            _lastSkippedIntervalKey = null;
            DeveloperLogController.to.log(
              'Could not skip configured interval in "${video.location}": $error',
            );
            RpSnackbar.error(
              message: LocaleKeys.playbackSkipIntervalFailed.trParams({
                'error': error.toString(),
              }),
            );
          }),
    );
  }

  Duration resolveSkipIntervalSeekTarget(Duration target) {
    final settings = SettingsController.to.settings;
    final currentPosition = ControlsController.to.videoPosition.value;
    _ignoredBackwardSkipIntervalKey = null;
    _ignoredBackwardSkipTargetMilliseconds = null;
    if (!settings.skipFeatureEnabled ||
        currentPosition == null ||
        target >= currentPosition) {
      return target;
    }
    final interval = skipIntervalAtPosition(
      intervals: settings.playbackSkipIntervals,
      positionMilliseconds: target.inMilliseconds,
    );
    if (interval == null) return target;
    final skipTarget = reverseSkipTargetMilliseconds(
      interval: interval,
      targetMilliseconds: target.inMilliseconds,
    );
    if (skipTarget != null) {
      if (skipTarget >= interval.startMilliseconds) {
        final video = currentVideo.value;
        _ignoredBackwardSkipIntervalKey = video == null
            ? null
            : '${video.location}:${interval.startMilliseconds}:${interval.endMilliseconds}';
        _ignoredBackwardSkipTargetMilliseconds = target.inMilliseconds;
      }
      return Duration(milliseconds: skipTarget);
    }
    final video = currentVideo.value;
    _ignoredBackwardSkipIntervalKey = video == null
        ? null
        : '${video.location}:${interval.startMilliseconds}:${interval.endMilliseconds}';
    _ignoredBackwardSkipTargetMilliseconds = target.inMilliseconds;
    _lastSkippedIntervalKey = null;
    return target;
  }

  void _resetChapterTitleSkipState(String location) {
    _ignoredBackwardSkipIntervalKey = null;
    _ignoredBackwardSkipTargetMilliseconds = null;
    _chapterTitleSkipMediaLocation = location;
    _lastChapterTitleSkipCheckSecond = null;
    _checkedChapterTitleIndexes.clear();
    _reportedChapterTitleSkipErrors.clear();
  }

  void _checkChapterTitleSkip(Duration position) {
    final settings = SettingsController.to.settings;
    final video = currentVideo.value;
    final policyFingerprint =
        '${settings.navigatorAutoSkipMatchingChapters}:'
        '${settings.navigatorChapterSkipKeywords}';
    if (_chapterTitleSkipPolicyFingerprint != policyFingerprint) {
      _chapterTitleSkipPolicyFingerprint = policyFingerprint;
      _checkedChapterTitleIndexes.clear();
      _lastChapterTitleSkipCheckSecond = null;
    }
    if (!settings.skipFeatureEnabled ||
        !settings.navigatorAutoSkipMatchingChapters ||
        settings.playbackBackend != PlaybackBackendKind.mpv ||
        video == null ||
        video.location != _chapterTitleSkipMediaLocation ||
        _chapterTitleSkipInProgress ||
        _lastChapterTitleSkipCheckSecond == position.inSeconds) {
      return;
    }

    _lastChapterTitleSkipCheckSecond = position.inSeconds;
    unawaited(_autoSkipMatchingChapter(video.location));
  }

  Future<void> _autoSkipMatchingChapter(String location) async {
    if (_chapterTitleSkipInProgress) return;
    _chapterTitleSkipInProgress = true;
    try {
      final player = VideoPlayer.getInstance;
      final chapterIndex = int.tryParse(
        (await player.getProperty('chapter')).trim(),
      );
      if (currentVideo.value?.location != location) return;
      final chapterCount = int.tryParse(
        (await player.getProperty('chapter-list/count')).trim(),
      );
      if (chapterIndex == null ||
          chapterCount == null ||
          chapterIndex < 0 ||
          chapterIndex >= chapterCount ||
          chapterCount > 500 ||
          _checkedChapterTitleIndexes.contains(chapterIndex)) {
        return;
      }

      final title = await player.getProperty(
        'chapter-list/$chapterIndex/title',
      );
      if (currentVideo.value?.location != location) return;
      _checkedChapterTitleIndexes.add(chapterIndex);
      final keywords = parseChapterSkipKeywords(
        SettingsController.to.settings.navigatorChapterSkipKeywords,
      );
      if (!shouldSkipChapterTitle(title: title, keywords: keywords) ||
          chapterIndex + 1 >= chapterCount) {
        return;
      }
      if (currentVideo.value?.location != location) return;

      final nextPositionValue = await player.getProperty(
        'chapter-list/${chapterIndex + 1}/time',
      );
      final nextPositionSeconds = double.tryParse(nextPositionValue.trim());
      if (nextPositionSeconds == null ||
          !nextPositionSeconds.isFinite ||
          nextPositionSeconds < 0) {
        throw FormatException(
          'Invalid chapter timestamp at index ${chapterIndex + 1}: '
          '$nextPositionValue',
        );
      }
      await player.command([
        'seek',
        nextPositionSeconds.toString(),
        'absolute',
        'exact',
      ]);
    } catch (error) {
      if (_reportedChapterTitleSkipErrors.add(location)) {
        DeveloperLogController.to.log(
          'Could not auto-skip a matching chapter in "$location": $error',
        );
        RpSnackbar.error(
          message: LocaleKeys.navigatorCouldNotAutoSkipChapter.trParams({
            'error': error.toString(),
          }),
        );
      }
    } finally {
      _chapterTitleSkipInProgress = false;
    }
  }

  Future<void> handleCommandLineArgs(
    List<String> args, {
    bool maximizeWindow = true,
  }) async {
    if (args.isEmpty) return;

    String filePath = args.first.trim();
    ControlsController.to.resetPlayer();

    if (filePath.isNotEmpty) {
      try {
        final media = VideoOrAudioItem(filePath.split('/').last, filePath);

        await AlbumController.to.setDefaultAlbum(
          filePath,
          currentItemToPlay: filePath,
        );
        await AlbumController.to.dumpAllAlbumsToStorage();

        final playlistItem = PlaylistItem(
          name: filePath.split('/').last,
          location: filePath,
          isDirectory: await FileSystemEntity.isDirectory(filePath),
          type: RpMediaHelper.getPlaylistItemType(filePath),
        );

        final shouldClear =
            SettingsController.to.settings.playlistLoadBehavior ==
            PlaylistLoadBehavior.clearAndReplace;
        AlbumContentController.to.addItemsToPlaylistContent([
          playlistItem,
        ], clearBefore: shouldClear);

        await loadVideoFromUrl(media);
        if (maximizeWindow) {
          WindowActionsController.to.maximizeWindow();
        }
      } catch (e) {
        DeveloperLogController.to.log("Error handling file: $e");
      }
    }
  }

  Future<void> playLastLocalMediaAtStartup() async {
    final mediaPath = SettingsController.to.settings.lastOpenedLocalMediaPath
        .trim();
    if (mediaPath.isEmpty) return;

    if (!await File(mediaPath).exists()) {
      DeveloperLogController.to.log(
        'Could not restore last media at startup because the local file '
        'does not exist: $mediaPath',
      );
      return;
    }

    await handleCommandLineArgs([mediaPath], maximizeWindow: false);
  }
}
