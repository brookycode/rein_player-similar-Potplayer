import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_context_menu/flutter_context_menu.dart';
import 'package:media_kit/media_kit.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/audio_track_controller.dart';
import 'package:rein_player/core/file_picker.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/views/bookmark_editor_modal.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/keyframe_navigation_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/playback_section_repeat_controller.dart';
import 'package:rein_player/features/playback/controller/playback_section_repeat_policy.dart';
import 'package:rein_player/features/playback/controller/playlist_type_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/frame_size_controller.dart';
import 'package:rein_player/features/playback/controller/aspect_ratio_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_size_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/player_frame/views/navigator_dialog.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/models/frame_size_configuration.dart';
import 'package:rein_player/features/settings/models/aspect_ratio_configuration.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';
import 'package:rein_player/features/settings/views/keyboard_bindings_modal.dart';
import 'package:rein_player/features/settings/views/about_dialog.dart';
import 'package:rein_player/features/settings/views/subtitle_settings_modal.dart';
import 'package:rein_player/features/settings/views/subtitle_editor_dialog.dart';
import 'package:rein_player/features/settings/views/subtitle_browser_dialog.dart';
import 'package:rein_player/features/settings/views/open_subtitles_dialog.dart';
import 'package:rein_player/features/settings/views/subtitle_translation_dialog.dart';
import 'package:rein_player/features/settings/views/subtitle_transcription_dialog.dart';
import 'package:rein_player/features/settings/views/mpv_custom_filter_dialog.dart';
import 'package:rein_player/features/settings/views/playback_settings_modal.dart';
import 'package:rein_player/features/settings/views/playback_jump_time_dialog.dart';
import 'package:rein_player/features/settings/views/seek_settings_modal.dart';
import 'package:rein_player/features/settings/views/control_panel_modal.dart';
import 'package:rein_player/features/settings/views/playback_system_info_dialog.dart';
import 'package:rein_player/features/settings/views/open_url_dialog.dart';
import 'package:rein_player/features/settings/views/linux_media_input_dialog.dart';
import 'package:rein_player/features/settings/views/linux_disc_settings_dialog.dart';
import 'package:rein_player/features/settings/views/linux_dvb_dialog.dart';
import 'package:rein_player/features/settings/views/video_frame_sequence_settings_dialog.dart';
import 'package:rein_player/features/settings/views/iptv_dialog.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/views/edit_favorites_modal.dart';
import 'package:rein_player/features/settings/views/screen_capture_settings_modal.dart';
import 'package:rein_player/features/settings/views/video_crop_margins_dialog.dart';
import 'package:rein_player/features/settings/views/video_effects_settings_dialog.dart';
import 'package:rein_player/features/settings/views/misc_preset_manager_dialog.dart';
import 'package:rein_player/features/settings/views/gstreamer_shader_stack_dialog.dart';
import 'package:rein_player/features/settings/views/video_resize_settings_dialog.dart';
import 'package:rein_player/features/settings/views/video_sdr_luminance_dialog.dart';
import 'package:rein_player/features/settings/views/video_pan_scan_dialog.dart';
import 'package:rein_player/features/settings/views/frame_size_margins_dialog.dart';
import 'package:rein_player/features/settings/views/frame_size_preset_manager_dialog.dart';
import 'package:rein_player/features/settings/views/aspect_ratio_settings_dialog.dart';
import 'package:rein_player/features/settings/views/custom_window_size_dialog.dart';
import 'package:rein_player/features/settings/views/window_size_settings_dialog.dart';
import 'package:rein_player/features/settings/views/preferences_dialog.dart';
import 'package:rein_player/features/settings/views/video_thumbnail_settings_dialog.dart';
import 'package:rein_player/features/tools/controller/tools_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/app_languages.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

Future<void> _selectMpvVapourSynthScript() async {
  final confirmed = await Get.dialog<bool>(
    AlertDialog(
      title: Text(LocaleKeys.menuMpvVapourSynthWarningTitle.tr),
      content: Text(LocaleKeys.menuMpvVapourSynthWarning.tr),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton(
          onPressed: () => Get.back(result: true),
          child: Text(LocaleKeys.confirm.tr),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  final selection = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['vpy'],
  );
  final scriptPath = selection.single.path;
  if (scriptPath == null) return;
  await VideoProcessingController.to.setMpvVapourSynthScript(scriptPath);
}

Future<void> _selectMpvIccProfile() async {
  final selection = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['icc', 'icm'],
  );
  final profilePath = selection.single.path;
  if (profilePath == null) return;
  await VideoProcessingController.to.setMpvIccProfile(profilePath);
}

Future<void> _selectCustomGStreamerShader() async {
  final selection = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['glsl', 'frag'],
  );
  final shaderPath = selection.single.path;
  if (shaderPath == null) return;

  try {
    final file = File(shaderPath);
    if (await file.length() > 262144) {
      RpSnackbar.error(message: LocaleKeys.menuShaderFileTooLarge.tr);
      return;
    }
    final fragment = await file.readAsString();
    await NativePlaybackBackendController.to.selectGStreamerCustomShader(
      fragment,
    );
    await SettingsController.to.updateGStreamerVideoShader(
      GStreamerVideoShader.custom,
      customShaderPath: shaderPath,
    );
  } catch (error) {
    RpSnackbar.error(message: '${LocaleKeys.menuShaderLoadFailed.tr}: $error');
  }
}

Future<void> _selectGStreamerShaderStack({bool postResize = false}) async {
  final selection = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['glsl', 'frag'],
  );
  final paths = selection
      .map((file) => file.path)
      .whereType<String>()
      .toSet()
      .toList();
  if (paths.isEmpty) return;
  if (paths.length > 16) {
    RpSnackbar.error(message: LocaleKeys.menuShaderStackTooMany.tr);
    return;
  }
  final orderedPaths = await Get.dialog<List<String>>(
    GStreamerShaderStackDialog(
      paths: paths,
      titleKey: postResize
          ? LocaleKeys.menuGStreamerPostResizeShaderStackTitle
          : LocaleKeys.menuGStreamerShaderStackTitle,
      helpKey: postResize
          ? LocaleKeys.menuGStreamerPostResizeShaderStackHelp
          : LocaleKeys.menuGStreamerShaderStackHelp,
    ),
  );
  if (orderedPaths == null) return;

  try {
    if (postResize) {
      await NativePlaybackBackendController.to
          .selectGStreamerPostResizeShaderStackFromPaths(orderedPaths);
      await SettingsController.to.updateGStreamerVideoPostResizeShaderStack(
        orderedPaths,
      );
    } else {
      await NativePlaybackBackendController.to
          .selectGStreamerShaderStackFromPaths(orderedPaths);
      await SettingsController.to.updateGStreamerVideoShaderStack(orderedPaths);
    }
    RpSnackbar.success(message: LocaleKeys.menuGStreamerShaderStackSaved.tr);
  } catch (error) {
    RpSnackbar.error(message: '${LocaleKeys.menuShaderLoadFailed.tr}: $error');
  }
}

Future<void> _reloadGStreamerShaderStack() async {
  try {
    await NativePlaybackBackendController.to.reloadGStreamerShaderStack();
    RpSnackbar.success(message: LocaleKeys.menuGStreamerShaderStackSaved.tr);
  } catch (error) {
    RpSnackbar.error(message: '${LocaleKeys.menuShaderLoadFailed.tr}: $error');
  }
}

Future<void> _reloadGStreamerPostResizeShaderStack() async {
  try {
    await NativePlaybackBackendController.to
        .reloadGStreamerPostResizeShaderStack();
    RpSnackbar.success(message: LocaleKeys.menuGStreamerShaderStackSaved.tr);
  } catch (error) {
    RpSnackbar.error(message: '${LocaleKeys.menuShaderLoadFailed.tr}: $error');
  }
}

Future<void> _clearGStreamerPostResizeShaderStack() async {
  try {
    await NativePlaybackBackendController.to
        .selectGStreamerPostResizeShaderStack(const []);
    await SettingsController.to.updateGStreamerVideoPostResizeShaderStack(
      const [],
    );
    RpSnackbar.success(
      message: LocaleKeys.menuGStreamerPostResizeShaderCleared.tr,
    );
  } catch (error) {
    RpSnackbar.error(message: '${LocaleKeys.menuShaderLoadFailed.tr}: $error');
  }
}

Future<void> _editVideoCropMargins(
  VideoProcessingController videoProcessing,
) async {
  final settings = SettingsController.to.settings;
  final margins = await Get.dialog<VideoCropMarginValues>(
    VideoCropMarginsDialog(
      left: settings.videoCropLeft,
      right: settings.videoCropRight,
      top: settings.videoCropTop,
      bottom: settings.videoCropBottom,
    ),
  );
  if (margins == null) return;
  await videoProcessing.updateVideoTransform(
    cropLeft: margins.left,
    cropRight: margins.right,
    cropTop: margins.top,
    cropBottom: margins.bottom,
  );
}

Future<void> _editVideoResizeTarget(
  VideoProcessingController videoProcessing,
) async {
  final settings = SettingsController.to.settings;
  final target = await Get.dialog<VideoResizeTargetValues>(
    VideoResizeSettingsDialog(
      width: settings.videoResizeWidth,
      height: settings.videoResizeHeight,
    ),
  );
  if (target == null) return;
  await videoProcessing.updateVideoResize(
    width: target.width,
    height: target.height,
  );
}

Future<void> _editMpvVideoPanScan(
  VideoProcessingController videoProcessing,
) async {
  final values = await Get.dialog<VideoPanScanValues>(
    VideoPanScanDialog(
      zoom: videoProcessing.videoPanScanZoom.value,
      panX: videoProcessing.videoPanScanX.value,
      panY: videoProcessing.videoPanScanY.value,
    ),
  );
  if (values == null) return;
  await videoProcessing.updateMpvVideoPanScan(
    zoom: values.zoom,
    panX: values.panX,
    panY: values.panY,
  );
}

String _frameSizePresetName(FrameSizePreset preset) => switch (preset.id) {
  'builtin:default' => LocaleKeys.frameSizePresetDefault.tr,
  'builtin:zoom-1' => LocaleKeys.frameSizePresetZoom1.tr,
  'builtin:zoom-2' => LocaleKeys.frameSizePresetZoom2.tr,
  'builtin:zoom-3' => LocaleKeys.frameSizePresetZoom3.tr,
  'builtin:width-1' => LocaleKeys.frameSizePresetWidth1.tr,
  'builtin:width-2' => LocaleKeys.frameSizePresetWidth2.tr,
  'builtin:width-3' => LocaleKeys.frameSizePresetWidth3.tr,
  'builtin:height-1' => LocaleKeys.frameSizePresetHeight1.tr,
  'builtin:height-2' => LocaleKeys.frameSizePresetHeight2.tr,
  'builtin:height-3' => LocaleKeys.frameSizePresetHeight3.tr,
  _ => preset.name,
};

String _aspectRatioModeName(AspectRatioMode mode) => switch (mode) {
  AspectRatioMode.keepAspectRatio => LocaleKeys.aspectRatioKeepAspect.tr,
  AspectRatioMode.stretchKeepingAspectRatio =>
    LocaleKeys.aspectRatioStretchKeepAspect.tr,
  AspectRatioMode.stretch => LocaleKeys.aspectRatioStretch.tr,
  AspectRatioMode.halfOutputSize => LocaleKeys.aspectRatioHalfOutputSize.tr,
  AspectRatioMode.outputSize => LocaleKeys.aspectRatioOutputSize.tr,
  AspectRatioMode.oneAndHalfOutputSize =>
    LocaleKeys.aspectRatioOneAndHalfOutputSize.tr,
  AspectRatioMode.doubleOutputSize => LocaleKeys.aspectRatioDoubleOutputSize.tr,
};

String _aspectRatioOverrideName(AspectRatioOverride override) =>
    switch (override) {
      AspectRatioOverride.display => LocaleKeys.aspectRatioDisplay.tr,
      AspectRatioOverride.original => LocaleKeys.aspectRatioOriginal.tr,
      AspectRatioOverride.ratio4x3 => '4:3',
      AspectRatioOverride.ratio16x9 => '16:9',
      AspectRatioOverride.ratio16x10 => '16:10',
      AspectRatioOverride.ratio185x100 => '1.85:1',
      AspectRatioOverride.ratio235x100 => '2.35:1',
      AspectRatioOverride.square => '1:1',
      AspectRatioOverride.custom => LocaleKeys.aspectRatioCustom.tr,
    };

Future<void> _toggleMpvCustomFilter({required bool isAudio}) async {
  final settings = SettingsController.to.settings;
  final filter = isAudio
      ? settings.mpvCustomAudioFilter
      : settings.mpvCustomVideoFilter;
  if (settings.playbackBackend != PlaybackBackendKind.mpv ||
      filter.trim().isEmpty) {
    RpSnackbar.error(
      message: 'A non-empty custom filter requires the mpv backend.',
    );
    return;
  }

  final enabled = isAudio
      ? !settings.mpvCustomAudioFilterEnabled
      : !settings.mpvCustomVideoFilterEnabled;
  try {
    if (isAudio) {
      await VideoProcessingController.to.applyMpvCustomAudioFilter(
        filter,
        enabled: enabled,
      );
    } else {
      await VideoProcessingController.to.applyMpvCustomVideoFilter(
        filter,
        enabled: enabled,
      );
    }
    await SettingsController.to.updateMpvCustomFilters(
      videoFilterEnabled: isAudio ? null : enabled,
      audioFilterEnabled: isAudio ? enabled : null,
    );
  } on ArgumentError catch (error) {
    RpSnackbar.error(message: error.message?.toString() ?? error.toString());
  } catch (error) {
    RpSnackbar.error(message: 'Could not toggle custom mpv filter: $error');
  }
}

Future<void> _selectPlayerIdleLogo() async {
  try {
    final selection = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
    );
    final logoPath = selection.single.path;
    if (logoPath == null) return;

    final fileSize = await File(logoPath).length();
    if (fileSize == 0) {
      RpSnackbar.error(message: LocaleKeys.menuIdleLogoInvalid.tr);
      return;
    }
    if (fileSize > Settings.maxPlayerIdleLogoFileBytes) {
      RpSnackbar.error(message: LocaleKeys.menuIdleLogoTooLarge.tr);
      return;
    }

    await SettingsController.to.updatePlayerIdleLogo(path: logoPath);
    RpSnackbar.success(message: LocaleKeys.menuIdleLogoUpdated.tr);
  } on Exception catch (error) {
    RpSnackbar.error(
      message: LocaleKeys.menuIdleLogoOperationFailed.trParams({
        'error': error.toString(),
      }),
    );
  }
}

Future<void> _clearPlayerIdleLogo() async {
  try {
    await SettingsController.to.updatePlayerIdleLogo(path: '');
  } on Exception catch (error) {
    RpSnackbar.error(
      message: LocaleKeys.menuIdleLogoOperationFailed.trParams({
        'error': error.toString(),
      }),
    );
  }
}

Future<void> _setPlayerIdleLogoPosition(SkinLogoPosition position) async {
  try {
    await SettingsController.to.updatePlayerIdleLogo(position: position);
  } on Exception catch (error) {
    RpSnackbar.error(
      message: LocaleKeys.menuIdleLogoOperationFailed.trParams({
        'error': error.toString(),
      }),
    );
  }
}

Future<void> _setPlayerStayOnTopMode(StayOnTopMode mode) async {
  try {
    await WindowActionsController.to.setStayOnTopMode(mode);
  } on Exception catch (error) {
    RpSnackbar.error(
      message: LocaleKeys.menuStayOnTopUpdateFailed.trParams({
        'error': error.toString(),
      }),
    );
  }
}

List<RpMenuItem> get defaultMenuData {
  final currentType = PlaylistTypeController.to.playlistType.value;
  final availableAudioTracks = AudioTrackController.to.availableAudioTracks;
  final currentAudioTrack = AudioTrackController.to.currentAudioTrack.value;
  final availableSubtitleTracks = SubtitleController.to.availableSubtitleTracks;
  final currentSubtitleTrack = SubtitleController.to.currentSubtitleTrack.value;
  final supportsMpvSubtitleControls =
      SettingsController.to.settings.playbackBackend == PlaybackBackendKind.mpv;
  final supportsSubtitleControls =
      supportsMpvSubtitleControls || Platform.isLinux;
  final currentLanguage = SettingsController.to.settings.language;
  final defaultOpenAction = SettingsController.to.settings.defaultOpenAction;
  final openFileFilter = SettingsController.to.settings.openFileFilter;
  final playerIdleLogoSettings = SettingsController.to.settings;
  final stayOnTopMode = SettingsController.to.settings.stayOnTopMode;
  final playbackRepeatMode = SettingsController.to.settings.playbackRepeatMode;
  final customFilterSettings = SettingsController.to.settings;
  final videoProcessing = VideoProcessingController.to;
  final frameSize = Platform.isLinux ? FrameSizeController.to : null;
  final aspectRatio = Platform.isLinux ? AspectRatioController.to : null;
  final windowSize = Platform.isLinux ? WindowSizeController.to : null;
  final keyboardPreferences = KeyboardPreferencesController.to;
  const gammaPresets = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0];
  const effectPresets = <(double, String)>[
    (0, LocaleKeys.menuVideoEffectOff),
    (1, LocaleKeys.menuVideoEffectBlurLow),
    (2, LocaleKeys.menuVideoEffectBlurHigh),
    (-1, LocaleKeys.menuVideoEffectSharpenLow),
    (-2, LocaleKeys.menuVideoEffectSharpenHigh),
  ];

  String videoShortcut(String action) => keyboardPreferences.getKeyDisplayName(
    keyboardPreferences.keyBindings[action]!,
  );

  String playerIdleLogoPositionName(SkinLogoPosition position) =>
      switch (position) {
        SkinLogoPosition.center => LocaleKeys.menuIdleLogoCenter.tr,
        SkinLogoPosition.tile => LocaleKeys.menuIdleLogoTile.tr,
        SkinLogoPosition.stretch => LocaleKeys.menuIdleLogoStretch.tr,
        SkinLogoPosition.fit => LocaleKeys.menuIdleLogoFit.tr,
      };

  String stayOnTopModeName(StayOnTopMode mode) => switch (mode) {
    StayOnTopMode.never => LocaleKeys.menuStayOnTopNever.tr,
    StayOnTopMode.whenMediaOpen => LocaleKeys.menuStayOnTopWhenMediaOpen.tr,
    StayOnTopMode.always => LocaleKeys.menuStayOnTopAlways.tr,
    StayOnTopMode.whilePlaying => LocaleKeys.menuStayOnTopWhilePlaying.tr,
  };

  String videoTransformName(VideoTransform transform) => switch (transform) {
    VideoTransform.identity => LocaleKeys.menuVideoIdentity.tr,
    VideoTransform.rotate90 => LocaleKeys.menuVideoRotate90.tr,
    VideoTransform.rotate180 => LocaleKeys.menuVideoRotate180.tr,
    VideoTransform.rotate270 => LocaleKeys.menuVideoRotate270.tr,
    VideoTransform.flipHorizontal => LocaleKeys.menuVideoFlipHorizontal.tr,
    VideoTransform.flipVertical => LocaleKeys.menuVideoFlipVertical.tr,
    VideoTransform.transpose => LocaleKeys.menuVideoTranspose.tr,
    VideoTransform.transverse => LocaleKeys.menuVideoTransverse.tr,
  };

  String videoCropAspectName(VideoCropAspect aspect) => switch (aspect) {
    VideoCropAspect.original => LocaleKeys.menuVideoCropOriginal.tr,
    VideoCropAspect.ratio4x3 => LocaleKeys.menuVideoCrop4x3.tr,
    VideoCropAspect.ratio16x9 => LocaleKeys.menuVideoCrop16x9.tr,
    VideoCropAspect.ratio21x9 => LocaleKeys.menuVideoCrop21x9.tr,
    VideoCropAspect.ratio16x10 => LocaleKeys.menuVideoCrop16x10.tr,
    VideoCropAspect.ratio185x100 => LocaleKeys.menuVideoCrop185.tr,
    VideoCropAspect.ratio235x100 => LocaleKeys.menuVideoCrop235.tr,
    VideoCropAspect.square => LocaleKeys.menuVideoCropSquare.tr,
  };

  String videoDisplayScalingQualityName(
    VideoDisplayScalingQuality quality,
  ) => switch (quality) {
    VideoDisplayScalingQuality.backendDefault =>
      LocaleKeys.menuVideoScalingBackendDefault.tr,
    VideoDisplayScalingQuality.nearest => LocaleKeys.menuVideoScalingNearest.tr,
    VideoDisplayScalingQuality.low => LocaleKeys.menuVideoScalingLow.tr,
    VideoDisplayScalingQuality.medium => LocaleKeys.menuVideoScalingMedium.tr,
    VideoDisplayScalingQuality.high => LocaleKeys.menuVideoScalingHigh.tr,
  };

  String videoResizeConditionName(VideoResizeCondition condition) =>
      switch (condition) {
        VideoResizeCondition.never => LocaleKeys.menuVideoResizeNever.tr,
        VideoResizeCondition.smallerThanTarget =>
          LocaleKeys.menuVideoResizeSmaller.tr,
        VideoResizeCondition.largerThanTarget =>
          LocaleKeys.menuVideoResizeLarger.tr,
        VideoResizeCondition.always => LocaleKeys.menuVideoResizeAlways.tr,
      };

  String videoResizerName(VideoResizer resizer) => switch (resizer) {
    VideoResizer.backendDefault => LocaleKeys.menuVideoResizerBackendDefault.tr,
    VideoResizer.fastBilinear => LocaleKeys.menuVideoResizerFastBilinear.tr,
    VideoResizer.bilinear => LocaleKeys.menuVideoResizerBilinear.tr,
    VideoResizer.bicubic => LocaleKeys.menuVideoResizerBicubic.tr,
    VideoResizer.gauss => LocaleKeys.menuVideoResizerGauss.tr,
    VideoResizer.lanczos => LocaleKeys.menuVideoResizerLanczos.tr,
    VideoResizer.spline => LocaleKeys.menuVideoResizerSpline.tr,
  };

  String ffmpegVideoRecordingCodecName(FfmpegVideoRecordingCodec codec) =>
      switch (codec) {
        FfmpegVideoRecordingCodec.streamCopy =>
          LocaleKeys.menuVideoRecordingCodecCopy.tr,
        FfmpegVideoRecordingCodec.mpeg4 =>
          LocaleKeys.menuVideoRecordingCodecMpeg4.tr,
        FfmpegVideoRecordingCodec.h264 =>
          LocaleKeys.menuVideoRecordingCodecH264.tr,
      };

  String ffmpegRecordingSegmentDurationName(
    FfmpegRecordingSegmentDuration duration,
  ) => switch (duration) {
    FfmpegRecordingSegmentDuration.off =>
      LocaleKeys.menuVideoRecordingSegmentsOff.tr,
    FfmpegRecordingSegmentDuration.oneHour =>
      LocaleKeys.menuVideoRecordingSegmentsHour.tr,
  };

  return [
    RpMenuItem(
      text: LocaleKeys.menuNavigate.tr,
      icon: Icons.explore,
      shortcut: 'F3',
      onTap: () => Get.dialog(NavigatorDialog.fromSettings()),
    ),

    /// Open file
    RpMenuItem(
      text: LocaleKeys.menuOpenFile.tr,
      icon: Icons.file_open,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.tune,
          text: LocaleKeys.menuOpenFileFilter.tr,
          subMenuItems: [
            _openFileFilterItem(
              OpenFileFilter.supported,
              LocaleKeys.openFilterSupported.tr,
              openFileFilter,
            ),
            _openFileFilterItem(
              OpenFileFilter.video,
              LocaleKeys.openFilterVideo.tr,
              openFileFilter,
            ),
            _openFileFilterItem(
              OpenFileFilter.audio,
              LocaleKeys.openFilterAudio.tr,
              openFileFilter,
            ),
            _openFileFilterItem(
              OpenFileFilter.playlists,
              LocaleKeys.openFilterPlaylists.tr,
              openFileFilter,
            ),
            _openFileFilterItem(
              OpenFileFilter.all,
              LocaleKeys.openFilterAll.tr,
              openFileFilter,
            ),
          ],
        ),
        RpMenuItem(
          icon: Icons.file_open,
          text: LocaleKeys.menuOpenFile.tr,
          shortcut: 'Ctrl+O',
          onTap: ControlsController.to.open,
        ),
        RpMenuItem(
          icon: Icons.keyboard,
          text: LocaleKeys.menuDefaultOpenAction.tr,
          shortcut: 'F12',
          subMenuItems: [
            _defaultOpenActionItem(
              DefaultOpenAction.files,
              LocaleKeys.menuDefaultOpenFiles.tr,
              defaultOpenAction,
            ),
            _defaultOpenActionItem(
              DefaultOpenAction.url,
              LocaleKeys.menuDefaultOpenUrl.tr,
              defaultOpenAction,
            ),
            _defaultOpenActionItem(
              DefaultOpenAction.folder,
              LocaleKeys.menuDefaultOpenFolder.tr,
              defaultOpenAction,
            ),
            _defaultOpenActionItem(
              DefaultOpenAction.navigator,
              LocaleKeys.menuDefaultOpenNavigator.tr,
              defaultOpenAction,
            ),
          ],
        ),
        RpMenuItem(
          icon: Icons.link,
          text: LocaleKeys.menuOpenUrl.tr,
          shortcut: 'Ctrl+U',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              OpenUrlDialog.show(context);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.folder_open,
          text: LocaleKeys.menuOpenFolder.tr,
          shortcut: 'F2',
          onTap: ControlsController.to.openFolder,
        ),
        RpMenuItem(
          icon: Icons.cloud,
          text: LocaleKeys.menuOpenRemote.tr,
          shortcut: 'Alt+F12',
          onTap: PlaylistController.to.showAddRemoteNavigatorModal,
        ),
        RpMenuItem(
          icon: Icons.live_tv,
          text: LocaleKeys.menuOpenIptv.tr,
          onTap: () {
            final context = Get.context;
            if (context != null) IptvDialog.show(context);
          },
        ),
        RpMenuItem(
          icon: Icons.videocam,
          text: LocaleKeys.menuOpenVideoDevice.tr,
          shortcut: 'Ctrl+J',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxMediaInputDialog.showVideoDevices(
                context,
                analogTuner: false,
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.live_tv,
          text: LocaleKeys.menuOpenAnalogTv.tr,
          shortcut: 'Ctrl+W',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxMediaInputDialog.showVideoDevices(
                context,
                analogTuner: true,
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.live_tv,
          text: LocaleKeys.menuOpenDigitalTv.tr,
          shortcut: 'Ctrl+K',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxDvbDialog.show(context);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.settings_input_component,
          text: LocaleKeys.linuxDeviceSettings.tr,
          shortcut: 'Alt+D',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxMediaInputDialog.showDeviceSettings(context);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.settings,
          text: LocaleKeys.linuxDiscSettings.tr,
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxDiscSettingsDialog.show(context);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.navigation,
          text: LocaleKeys.linuxDiscNavigation.tr,
          onTap: ControlsController.to.showMpvDiscNavigation,
        ),
        RpMenuItem(
          icon: Icons.disc_full,
          text: LocaleKeys.menuOpenDvd.tr,
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxMediaInputDialog.showOpticalDisc(context, bluRay: false);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.album,
          text: LocaleKeys.menuOpenBluRay.tr,
          shortcut: 'Ctrl+Alt+D',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              LinuxMediaInputDialog.showOpticalDisc(context, bluRay: true);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.folder_open,
          text: LocaleKeys.menuOpenDiscFolder.tr,
          onTap: () async {
            try {
              await ControlsController.to.openLinuxDiscFolder();
            } catch (error) {
              RpSnackbar.error(
                message: LocaleKeys.linuxMediaInputFailed.trParams({
                  'error': error.toString(),
                }),
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.album,
          text: LocaleKeys.menuOpenDvdIso.tr,
          onTap: () async {
            try {
              await ControlsController.to.openLinuxDiscImage(bluRay: false);
            } catch (error) {
              RpSnackbar.error(
                message: LocaleKeys.linuxMediaInputFailed.trParams({
                  'error': error.toString(),
                }),
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.album,
          text: LocaleKeys.menuOpenBluRayIso.tr,
          onTap: () async {
            try {
              await ControlsController.to.openLinuxDiscImage(bluRay: true);
            } catch (error) {
              RpSnackbar.error(
                message: LocaleKeys.linuxMediaInputFailed.trParams({
                  'error': error.toString(),
                }),
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.video_file,
          text: LocaleKeys.menuOpenDvdFiles.tr,
          onTap: () async {
            try {
              await ControlsController.to.openLinuxDiscFile(bluRay: false);
            } catch (error) {
              RpSnackbar.error(
                message: LocaleKeys.linuxMediaInputFailed.trParams({
                  'error': error.toString(),
                }),
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.playlist_play,
          text: LocaleKeys.menuOpenBluRayFiles.tr,
          onTap: () async {
            try {
              await ControlsController.to.openLinuxDiscFile(bluRay: true);
            } catch (error) {
              RpSnackbar.error(
                message: LocaleKeys.linuxMediaInputFailed.trParams({
                  'error': error.toString(),
                }),
              );
            }
          },
        ),
        RpMenuItem(
          icon: Icons.content_paste,
          text: LocaleKeys.menuOpenClipboard.tr,
          shortcut: 'Ctrl+V',
          onTap: ControlsController.to.openFromClipboard,
        ),
        RpMenuItem(
          icon: Icons.photo_camera,
          text: LocaleKeys.menuOpenLiveScreenCapture.tr,
          onTap: ControlsController.to.openLinuxScreenCapture,
        ),
        RpMenuItem(
          icon: Icons.photo_camera,
          text: LocaleKeys.menuOpenScreenCapture.tr,
          shortcut: 'Ctrl+S',
          onTap: ToolsController.to.captureFullScreen,
        ),
        RpMenuItem(
          icon: Icons.subtitles,
          text: LocaleKeys.menuLoadSubtitle.tr,
          shortcut: 'Alt+O',
          onTap: SubtitleController.to.loadSubtitle,
        ),
        RpMenuItem(
          icon: Icons.merge_type,
          text: LocaleKeys.menuCombineSubtitle.tr,
          onTap: SubtitleController.to.combineSubtitles,
        ),
        RpMenuItem(
          icon: Icons.list_alt,
          text: LocaleKeys.subtitleBrowserTitle.tr,
          onTap: () => Get.dialog(const SubtitleBrowserDialog()),
        ),
        RpMenuItem(
          icon: Icons.edit_note,
          text: LocaleKeys.subtitleEditorTitle.tr,
          onTap: () => Get.dialog(const SubtitleEditorDialog()),
        ),
        if (Platform.isLinux) ...[
          RpMenuItem(
            icon: Icons.cloud_download_outlined,
            text: LocaleKeys.subtitleOnlineSearchTitle.tr,
            onTap: () => Get.dialog(const OpenSubtitlesDialog()),
          ),
          RpMenuItem(
            icon: Icons.translate,
            text: LocaleKeys.subtitleTranslationTitle.tr,
            onTap: () => Get.dialog(const SubtitleTranslationDialog()),
          ),
          RpMenuItem(
            icon: Icons.graphic_eq,
            text: LocaleKeys.subtitleTranscriptionTitle.tr,
            onTap: () => Get.dialog(const SubtitleTranscriptionDialog()),
          ),
        ],
        RpMenuItem(
          icon: Icons.refresh,
          text: LocaleKeys.menuReloadSubtitle.tr,
          shortcut: 'Ctrl+Alt+Y',
          onTap: SubtitleController.to.reloadSubtitle,
        ),
        RpMenuItem(
          icon: Icons.audio_file,
          text: LocaleKeys.menuLoadExternalAudio.tr,
          onTap: AudioTrackController.to.loadExternalAudio,
        ),
        RpMenuItem(
          icon: Icons.replay,
          text: LocaleKeys.menuReopenCurrentItem.tr,
          shortcut: 'Ctrl+Y',
          onTap: ControlsController.to.reopenCurrentItem,
        ),
      ],
    ),

    /// Album/Favorites
    RpMenuItem(
      text: LocaleKeys.menuAlbumFavorites.tr,
      icon: Icons.favorite_border,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.add,
          text: LocaleKeys.menuAddCurrentItemToFavorites.tr,
          shortcut: 'Alt+Insert',
          onTap: AlbumController.to.addCurrentItemToFavorites,
        ),
        RpMenuItem(
          icon: Icons.create_new_folder,
          text: LocaleKeys.menuAddCurrentFolderToFavorites.tr,
          shortcut: 'Ctrl+Insert',
          onTap: AlbumController.to.addCurrentFolderToFavorites,
        ),
        RpMenuItem(
          icon: Icons.edit,
          text: LocaleKeys.menuEditFavorites.tr,
          onTap: () {
            Get.dialog(const EditFavoritesModal());
          },
        ),
      ],
    ),

    /// Tools
    RpMenuItem(
      text: LocaleKeys.menuTools.tr,
      icon: Icons.build,
      subMenuItems: [
        if (Platform.isLinux)
          RpMenuItem(
            icon: Icons.movie_outlined,
            text: LocaleKeys.navigatorScenes.tr,
            onTap: () {
              Get.dialog(NavigatorDialog.fromSettings(openScenes: true));
            },
          ),
        RpMenuItem(
          icon: Icons.language,
          text: LocaleKeys.menuBrowserWindow.tr,
          shortcut: 'F9',
          onTap: () {
            final context = Get.context;
            if (context != null) {
              ToolsController.to.openBrowserWindow(context);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.photo_camera,
          text: LocaleKeys.menuCaptureFullScreen.tr,
          onTap: ToolsController.to.captureFullScreen,
        ),
        RpMenuItem(
          icon: Icons.movie_creation_outlined,
          text: LocaleKeys.menuCaptureVideoFrame.tr,
          onTap: ToolsController.to.captureVideoFrame,
        ),
        RpMenuItem(
          icon: Icons.content_copy,
          text: LocaleKeys.menuCopyVideoFrameToClipboard.tr,
          onTap: ToolsController.to.copyVideoFrameToClipboard,
        ),
        RpMenuItem(
          icon: Icons.image_outlined,
          text: LocaleKeys.menuVideoFrameImageFormat.tr,
          subMenuItems: [
            for (final (format, key) in [
              (VideoFrameImageFormat.png, LocaleKeys.videoFrameImageFormatPng),
              (
                VideoFrameImageFormat.jpeg,
                LocaleKeys.videoFrameImageFormatJpeg,
              ),
              (VideoFrameImageFormat.bmp, LocaleKeys.videoFrameImageFormatBmp),
              (
                VideoFrameImageFormat.webp,
                LocaleKeys.videoFrameImageFormatWebp,
              ),
            ])
              RpMenuItem(
                icon:
                    SettingsController.to.settings.videoFrameImageFormat ==
                        format
                    ? Icons.check
                    : null,
                text: key.tr,
                onTap: () async {
                  try {
                    await SettingsController.to.updateVideoFrameImageFormat(
                      format,
                    );
                  } catch (error) {
                    RpSnackbar.error(
                      message: LocaleKeys.videoFrameImageFormatSaveFailed
                          .trParams({'error': '$error'}),
                    );
                  }
                },
              ),
          ],
        ),
        RpMenuItem(
          icon: Icons.burst_mode,
          text: LocaleKeys.menuCaptureVideoFrameSequence.trParams({
            'count':
                '${SettingsController.to.settings.videoFrameSequenceCount}',
          }),
          onTap: ToolsController.to.captureVideoFrameSequence,
        ),
        RpMenuItem(
          icon: Icons.tune,
          text: LocaleKeys.menuVideoFrameSequenceSettings.tr,
          onTap: () => Get.dialog(const VideoFrameSequenceSettingsDialog()),
        ),
        RpMenuItem(
          icon: Icons.grid_on,
          text: LocaleKeys.menuCreateVideoThumbnailSheet.tr,
          onTap: ToolsController.to.createVideoThumbnailSheet,
        ),
        RpMenuItem(
          icon: Icons.tune,
          text: LocaleKeys.menuVideoThumbnailSettings.tr,
          onTap: () => Get.dialog(const VideoThumbnailSettingsDialog()),
        ),
        if (!ToolsController.to.isStreamRecording.value)
          RpMenuItem(
            icon: SettingsController.to.settings.ffmpegAudioOnlyRecording
                ? Icons.check
                : Icons.audiotrack,
            text: LocaleKeys.menuVideoRecordingAudioOnly.tr,
            onTap: () => SettingsController.to.updateFfmpegAudioOnlyRecording(
              !SettingsController.to.settings.ffmpegAudioOnlyRecording,
            ),
          ),
        if (!ToolsController.to.isStreamRecording.value)
          RpMenuItem(
            icon: Icons.timer_outlined,
            text: LocaleKeys.menuVideoRecordingSegments.tr,
            subMenuItems: [
              for (final duration in FfmpegRecordingSegmentDuration.values)
                RpMenuItem(
                  icon:
                      SettingsController
                              .to
                              .settings
                              .ffmpegRecordingSegmentDuration ==
                          duration
                      ? Icons.check
                      : null,
                  text: ffmpegRecordingSegmentDurationName(duration),
                  onTap: () => SettingsController.to
                      .updateFfmpegRecordingSegmentDuration(duration),
                ),
            ],
          ),
        if (!ToolsController.to.isStreamRecording.value &&
            !SettingsController.to.settings.ffmpegAudioOnlyRecording)
          RpMenuItem(
            icon: Icons.video_settings,
            text: LocaleKeys.menuVideoRecordingCodec.tr,
            subMenuItems: [
              for (final codec in FfmpegVideoRecordingCodec.values)
                RpMenuItem(
                  icon:
                      SettingsController
                              .to
                              .settings
                              .ffmpegVideoRecordingCodec ==
                          codec
                      ? Icons.check
                      : null,
                  text: ffmpegVideoRecordingCodecName(codec),
                  onTap: () => SettingsController.to
                      .updateFfmpegVideoRecordingCodec(codec),
                ),
            ],
          ),
        RpMenuItem(
          icon: ToolsController.to.isStreamRecording.value
              ? Icons.stop_circle
              : Icons.fiber_manual_record,
          text: ToolsController.to.isStreamRecording.value
              ? LocaleKeys.menuStopStreamRecording.tr
              : SettingsController.to.settings.ffmpegAudioOnlyRecording
              ? LocaleKeys.menuStartAudioOnlyRecording.tr
              : LocaleKeys.menuStartStreamRecording.tr,
          onTap: ToolsController.to.toggleStreamRecording,
        ),
        RpMenuItem(
          icon: Icons.crop,
          text: LocaleKeys.menuCaptureArea1.tr,
          onTap: ToolsController.to.captureArea1,
        ),
        RpMenuItem(
          icon: Icons.crop_square,
          text: LocaleKeys.menuCaptureArea2.tr,
          onTap: ToolsController.to.captureArea2,
        ),
        RpMenuItem(
          icon: Icons.select_all,
          text: LocaleKeys.menuSelectCaptureArea1.tr,
          shortcut: 'Ctrl+Alt+F1',
          onTap: () => ToolsController.to.selectCaptureArea(1),
        ),
        RpMenuItem(
          icon: Icons.select_all,
          text: LocaleKeys.menuSelectCaptureArea2.tr,
          shortcut: 'Ctrl+Alt+F2',
          onTap: () => ToolsController.to.selectCaptureArea(2),
        ),
        RpMenuItem(
          icon: Icons.picture_in_picture_alt,
          text: LocaleKeys.menuCapturePip.tr,
          onTap: ToolsController.to.capturePip,
        ),
        if (Platform.isLinux)
          RpMenuItem(
            icon: Icons.picture_in_picture_alt,
            text: LocaleKeys.menuOpenLivePipCapture.tr,
            onTap: () async {
              try {
                await ControlsController.to.openLinuxScreenCapture(pip: true);
              } catch (error) {
                RpSnackbar.error(
                  message: LocaleKeys.linuxMediaInputFailed.trParams({
                    'error': error.toString(),
                  }),
                );
              }
            },
          ),
        RpMenuItem(
          icon: SettingsController.to.settings.capturePipPrimaryArea == 1
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
          text: LocaleKeys.menuCapturePipArea1.tr,
          shortcut: 'Ctrl+Alt+F3',
          onTap: () => ToolsController.to.setCapturePipPrimaryArea(1),
        ),
        RpMenuItem(
          icon: SettingsController.to.settings.capturePipPrimaryArea == 2
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
          text: LocaleKeys.menuCapturePipArea2.tr,
          shortcut: 'Ctrl+Alt+F4',
          onTap: () => ToolsController.to.setCapturePipPrimaryArea(2),
        ),
        RpMenuItem(
          icon: Icons.settings,
          text: LocaleKeys.menuScreenCaptureSettings.tr,
          shortcut: 'Ctrl+Alt+F5',
          onTap: () {
            Get.dialog(const ScreenCaptureSettingsModal());
          },
        ),
      ],
    ),

    /// Close Playback
    RpMenuItem(
      text: LocaleKeys.menuClosePlayback.tr,
      icon: Icons.close,
      shortcut: videoShortcut('close_playback'),
      onTap: ControlsController.to.stop,
    ),

    /// Playback
    RpMenuItem(
      text: LocaleKeys.menuPlayback.tr,
      icon: Icons.play_circle_outline,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.play_arrow,
          text: LocaleKeys.menuPlayPauseVideo.tr,
          onTap: ControlsController.to.pauseOrPlay,
        ),
        RpMenuItem(
          icon: Icons.skip_previous,
          text: LocaleKeys.menuPreviousItem.tr,
          onTap: ControlsController.to.goPreviousItemInPlaylist,
        ),
        RpMenuItem(
          icon: Icons.skip_next,
          text: LocaleKeys.menuNextItem.tr,
          onTap: ControlsController.to.goNextItemInPlaylist,
        ),
        RpMenuItem(
          icon: Icons.skip_previous,
          text: LocaleKeys.playbackPreviousChapter.tr,
          onTap: () => VideoAndControlController.to.skipChapter(forward: false),
        ),
        RpMenuItem(
          icon: Icons.skip_next,
          text: LocaleKeys.playbackNextChapter.tr,
          onTap: () => VideoAndControlController.to.skipChapter(forward: true),
        ),
        RpMenuItem(
          icon: Icons.fast_rewind,
          text: LocaleKeys.playbackJumpMenu.tr,
          subMenuItems: [
            RpMenuItem(
              icon: Icons.first_page,
              text: LocaleKeys.playbackJumpToStart.tr,
              onTap: ControlsController.to.seekToStart,
            ),
            RpMenuItem(
              icon: Icons.more_horiz,
              text: LocaleKeys.playbackJumpToMiddle.tr,
              onTap: ControlsController.to.jumpToMiddle,
            ),
            RpMenuItem(
              icon: Icons.last_page,
              text: LocaleKeys.playbackJumpBeforeEnd.tr,
              onTap: () => ControlsController.to.jumpBeforeEnd(
                const Duration(seconds: 30),
              ),
            ),
            RpMenuItem(
              icon: Icons.replay_5,
              text: LocaleKeys.playbackJumpBackwardSeconds.trArgsFmt([5]),
              onTap: () =>
                  ControlsController.to.jumpBy(const Duration(seconds: -5)),
            ),
            RpMenuItem(
              icon: Icons.replay_10,
              text: LocaleKeys.playbackJumpBackwardSeconds.trArgsFmt([30]),
              onTap: () =>
                  ControlsController.to.jumpBy(const Duration(seconds: -30)),
            ),
            RpMenuItem(
              icon: Icons.replay,
              text: LocaleKeys.playbackJumpBackwardSeconds.trArgsFmt([60]),
              onTap: () =>
                  ControlsController.to.jumpBy(const Duration(minutes: -1)),
            ),
            RpMenuItem(
              icon: Icons.forward_5,
              text: LocaleKeys.playbackJumpForwardSeconds.trArgsFmt([5]),
              onTap: () =>
                  ControlsController.to.jumpBy(const Duration(seconds: 5)),
            ),
            RpMenuItem(
              icon: Icons.forward_10,
              text: LocaleKeys.playbackJumpForwardSeconds.trArgsFmt([30]),
              onTap: () =>
                  ControlsController.to.jumpBy(const Duration(seconds: 30)),
            ),
            RpMenuItem(
              icon: Icons.forward,
              text: LocaleKeys.playbackJumpForwardSeconds.trArgsFmt([60]),
              onTap: () =>
                  ControlsController.to.jumpBy(const Duration(minutes: 1)),
            ),
            RpMenuItem(
              icon: Icons.timer,
              text: LocaleKeys.playbackJumpToTime.tr,
              shortcut: videoShortcut('jump_to_time'),
              onTap: PlaybackJumpTimeDialog.show,
            ),
            if (Platform.isLinux) ...[
              RpMenuItem(
                icon: Icons.skip_previous,
                text: LocaleKeys.playbackPreviousKeyframe.tr,
                onTap: () => KeyframeNavigationController.to
                    .jumpToAdjacentKeyframe(forward: false),
              ),
              RpMenuItem(
                icon: Icons.skip_next,
                text: LocaleKeys.playbackNextKeyframe.tr,
                onTap: () => KeyframeNavigationController.to
                    .jumpToAdjacentKeyframe(forward: true),
              ),
            ],
            if (Platform.isLinux &&
                SettingsController.to.settings.playbackBackend ==
                    PlaybackBackendKind.mpv) ...[
              RpMenuItem(
                icon: Icons.skip_previous,
                text: LocaleKeys.playbackPreviousFrame.tr,
                onTap: () => ControlsController.to.stepFrame(forward: false),
              ),
              RpMenuItem(
                icon: Icons.skip_next,
                text: LocaleKeys.playbackNextFrame.tr,
                onTap: () => ControlsController.to.stepFrame(forward: true),
              ),
            ],
          ],
        ),
        RpMenuItem(
          icon: Icons.speed,
          text: LocaleKeys.playbackSpeed.trArgsFmt([
            PlaybackSpeedController.to.speedText,
          ]),
          subMenuItems: [
            RpMenuItem(
              icon: Icons.remove,
              text: LocaleKeys.playbackSpeedDecrease.tr,
              shortcut: videoShortcut('decrease_speed'),
              onTap: PlaybackSpeedController.to.decreaseSpeed,
            ),
            RpMenuItem(
              icon: Icons.add,
              text: LocaleKeys.playbackSpeedIncrease.tr,
              shortcut: videoShortcut('increase_speed'),
              onTap: PlaybackSpeedController.to.increaseSpeed,
            ),
            for (final speed in PlaybackSpeedController.to.speedOptions)
              RpMenuItem(
                icon: PlaybackSpeedController.to.currentSpeed.value == speed
                    ? Icons.check
                    : Icons.speed,
                text: LocaleKeys.playbackSpeedOption.trArgsFmt([
                  speed == speed.roundToDouble()
                      ? speed.toStringAsFixed(0)
                      : speed.toString(),
                ]),
                onTap: () => PlaybackSpeedController.to.updateSpeed(speed),
              ),
          ],
        ),
        RpMenuItem(
          icon: Icons.shuffle,
          text: LocaleKeys.menuShufflePlaylist.tr,
          onTap: () {
            AlbumContentController.to.shufflePlaylistContent();
          },
        ),
        RpMenuItem(
          icon: SettingsController.to.settings.shufflePlayback
              ? Icons.check
              : Icons.shuffle,
          text: LocaleKeys.playbackShuffleMode.tr,
          onTap: () => SettingsController.to.updateShufflePlayback(
            !SettingsController.to.settings.shufflePlayback,
          ),
        ),
        RpMenuItem(
          icon: Icons.repeat,
          text: LocaleKeys.playbackRepeatMode.tr,
          subMenuItems: [
            _playbackRepeatModeItem(
              PlaybackRepeatMode.off,
              LocaleKeys.playbackRepeatOff.tr,
              playbackRepeatMode,
            ),
            _playbackRepeatModeItem(
              PlaybackRepeatMode.playlist,
              LocaleKeys.playbackRepeatPlaylist.tr,
              playbackRepeatMode,
            ),
            _playbackRepeatModeItem(
              PlaybackRepeatMode.currentItem,
              LocaleKeys.playbackRepeatCurrentItem.tr,
              playbackRepeatMode,
            ),
          ],
        ),
        RpMenuItem(
          icon: Icons.repeat_one,
          text: LocaleKeys.playbackABRepeatMenu.tr,
          subMenuItems: [
            if (SettingsController.to.settings.playbackBackend ==
                PlaybackBackendKind.mpv)
              RpMenuItem(
                icon: Icons.replay,
                text: LocaleKeys.playbackABQuickRepeat.tr,
                onTap: ABLoopController.to.startQuickRepeat,
              ),
            RpMenuItem(
              icon: ABLoopController.to.isABLoopActive.value
                  ? Icons.stop
                  : Icons.play_arrow,
              text: ABLoopController.to.isABLoopActive.value
                  ? LocaleKeys.playbackABStop.tr
                  : LocaleKeys.playbackABStart.tr,
              onTap: ABLoopController.to.toggleABLoopPlayback,
            ),
            RpMenuItem(
              icon: Icons.keyboard_double_arrow_left,
              text: LocaleKeys.playbackABPointEarlier.tr,
              onTap: () => ABLoopController.to.adjustCurrentSegmentPoints(
                startDeltaMs: -100,
                endDeltaMs: -100,
              ),
            ),
            RpMenuItem(
              icon: Icons.keyboard_double_arrow_right,
              text: LocaleKeys.playbackABPointLater.tr,
              onTap: () => ABLoopController.to.adjustCurrentSegmentPoints(
                startDeltaMs: 100,
                endDeltaMs: 100,
              ),
            ),
            RpMenuItem(
              icon: Icons.first_page,
              text: LocaleKeys.playbackABPointAEarlier.tr,
              onTap: () => ABLoopController.to.adjustCurrentSegmentPoints(
                startDeltaMs: -100,
              ),
            ),
            RpMenuItem(
              icon: Icons.last_page,
              text: LocaleKeys.playbackABPointALater.tr,
              onTap: () => ABLoopController.to.adjustCurrentSegmentPoints(
                startDeltaMs: 100,
              ),
            ),
            RpMenuItem(
              icon: Icons.remove,
              text: LocaleKeys.playbackABPointBEarlier.tr,
              onTap: () => ABLoopController.to.adjustCurrentSegmentPoints(
                endDeltaMs: -100,
              ),
            ),
            RpMenuItem(
              icon: Icons.add,
              text: LocaleKeys.playbackABPointBLater.tr,
              onTap: () => ABLoopController.to.adjustCurrentSegmentPoints(
                endDeltaMs: 100,
              ),
            ),
          ],
        ),
        RpMenuItem(
          icon: Icons.settings,
          text: LocaleKeys.playbackSettingsTitle.tr,
          onTap: () => Get.dialog(const PlaybackSettingsModal()),
        ),
      ],
    ),

    /// Video
    RpMenuItem(
      text: LocaleKeys.menuVideo.tr,
      icon: Icons.videocam,
      subMenuItems: [
        if (Platform.isLinux &&
            SettingsController.to.settings.playbackBackend ==
                PlaybackBackendKind.mpv)
          RpMenuItem(
            icon: Icons.memory,
            text: LocaleKeys.menuMpvHardwareDecoding.tr,
            subMenuItems: [
              for (final (enabled, key) in [
                (false, LocaleKeys.menuMpvHardwareDecodingOff),
                (true, LocaleKeys.menuMpvHardwareDecodingAutoSafe),
              ])
                RpMenuItem(
                  icon:
                      SettingsController
                              .to
                              .settings
                              .mpvHardwareDecodingEnabled ==
                          enabled
                      ? Icons.check
                      : null,
                  text: key.tr,
                  onTap: () => SettingsController.to
                      .updateMpvHardwareDecodingEnabled(enabled),
                ),
            ],
          ),
        if (Platform.isLinux)
          RpMenuItem(
            icon: Icons.display_settings,
            text: LocaleKeys.menuGStreamerVideoOutput.tr,
            subMenuItems: [
              for (final sink in GStreamerVideoSink.values)
                RpMenuItem(
                  icon:
                      SettingsController.to.settings.gstreamerVideoSink == sink
                      ? Icons.check
                      : null,
                  text: _gstreamerVideoSinkName(sink),
                  onTap: () async {
                    try {
                      if (sink ==
                          SettingsController.to.settings.gstreamerVideoSink) {
                        return;
                      }
                      await NativePlaybackBackendController.to
                          .selectGStreamerVideoSink(sink);
                      await SettingsController.to.updateGStreamerVideoSink(
                        sink,
                      );
                    } catch (error) {
                      RpSnackbar.error(message: '$error');
                    }
                  },
                ),
              if (SettingsController.to.settings.playbackBackend ==
                  PlaybackBackendKind.gstreamer)
                RpMenuItem(
                  icon: Icons.auto_awesome,
                  text: LocaleKeys.menuGStreamerGlslShader.tr,
                  subMenuItems: [
                    for (final (shader, key) in [
                      (
                        GStreamerVideoShader.off,
                        LocaleKeys.menuGStreamerShaderOff,
                      ),
                      (
                        GStreamerVideoShader.grayscale,
                        LocaleKeys.menuGStreamerShaderGrayscale,
                      ),
                      (
                        GStreamerVideoShader.invert,
                        LocaleKeys.menuGStreamerShaderInvert,
                      ),
                    ])
                      RpMenuItem(
                        icon:
                            SettingsController
                                    .to
                                    .settings
                                    .gstreamerVideoShader ==
                                shader
                            ? Icons.check
                            : null,
                        text: key.tr,
                        onTap: () async {
                          try {
                            await NativePlaybackBackendController.to
                                .selectGStreamerVideoShader(shader);
                            await SettingsController.to
                                .updateGStreamerVideoShader(shader);
                          } catch (error) {
                            RpSnackbar.error(message: '$error');
                          }
                        },
                      ),
                    RpMenuItem(
                      icon:
                          SettingsController.to.settings.gstreamerVideoShader ==
                              GStreamerVideoShader.custom
                          ? Icons.check
                          : Icons.code,
                      text: LocaleKeys.menuGStreamerShaderCustom.tr,
                      onTap: _selectCustomGStreamerShader,
                    ),
                    RpMenuItem(
                      icon:
                          SettingsController.to.settings.gstreamerVideoShader ==
                              GStreamerVideoShader.stack
                          ? Icons.check
                          : Icons.layers,
                      text: LocaleKeys.menuGStreamerShaderStack.tr,
                      onTap: _selectGStreamerShaderStack,
                    ),
                    if (SettingsController.to.settings.gstreamerVideoShader ==
                        GStreamerVideoShader.stack)
                      RpMenuItem(
                        icon: Icons.refresh,
                        text: LocaleKeys.menuGStreamerShaderStackReload.tr,
                        onTap: _reloadGStreamerShaderStack,
                      ),
                  ],
                ),
              if (SettingsController.to.settings.playbackBackend ==
                  PlaybackBackendKind.gstreamer) ...[
                RpMenuItem(
                  icon: Icons.layers,
                  text: LocaleKeys.menuGStreamerPostResizeShaderStack.tr,
                  onTap: () => _selectGStreamerShaderStack(postResize: true),
                ),
                if (SettingsController
                    .to
                    .settings
                    .gstreamerVideoPostResizeShaderStackPaths
                    .isNotEmpty) ...[
                  RpMenuItem(
                    icon: Icons.refresh,
                    text:
                        LocaleKeys.menuGStreamerPostResizeShaderStackReload.tr,
                    onTap: _reloadGStreamerPostResizeShaderStack,
                  ),
                  RpMenuItem(
                    icon: Icons.clear,
                    text: LocaleKeys.menuGStreamerPostResizeShaderStackClear.tr,
                    onTap: _clearGStreamerPostResizeShaderStack,
                  ),
                ],
              ],
            ],
          ),
        if (SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.mpv)
          RpMenuItem(
            icon: Icons.threed_rotation,
            text: LocaleKeys.menuVideo360.tr,
            subMenuItems: [
              RpMenuItem(
                icon: videoProcessing.video360Enabled.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuVideo360Enable.tr,
                onTap: () => videoProcessing.updateVideo360(
                  enabled: !videoProcessing.video360Enabled.value,
                ),
              ),
              RpMenuItem(
                icon: videoProcessing.video360AutoDetect.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuVideo360AutoDetect.tr,
                onTap: () => videoProcessing.setVideo360AutoDetect(
                  !videoProcessing.video360AutoDetect.value,
                ),
              ),
              RpMenuItem(
                icon: Icons.view_carousel,
                text: LocaleKeys.menuVideo360Projection.tr,
                subMenuItems: [
                  for (final (projection, key) in [
                    (
                      Video360Projection.equirectangular,
                      LocaleKeys.menuVideo360Equirectangular,
                    ),
                    (
                      Video360Projection.cubeMap3x2,
                      LocaleKeys.menuVideo360CubeMap3x2,
                    ),
                    (
                      Video360Projection.cubeMap6x1,
                      LocaleKeys.menuVideo360CubeMap6x1,
                    ),
                    (
                      Video360Projection.equiAngularCubeMap,
                      LocaleKeys.menuVideo360EquiAngular,
                    ),
                    (
                      Video360Projection.dualFisheye,
                      LocaleKeys.menuVideo360DualFisheye,
                    ),
                  ])
                    RpMenuItem(
                      icon:
                          videoProcessing.video360Projection.value == projection
                          ? Icons.check
                          : null,
                      text: key.tr,
                      onTap: () => videoProcessing.updateVideo360(
                        projection: projection,
                      ),
                    ),
                ],
              ),
              RpMenuItem(
                icon: Icons.rotate_left,
                text: LocaleKeys.menuVideo360YawLeft.tr,
                onTap: () => videoProcessing.updateVideo360(
                  yaw: videoProcessing.video360Yaw.value - 30,
                ),
              ),
              RpMenuItem(
                icon: Icons.rotate_right,
                text: LocaleKeys.menuVideo360YawRight.tr,
                onTap: () => videoProcessing.updateVideo360(
                  yaw: videoProcessing.video360Yaw.value + 30,
                ),
              ),
              RpMenuItem(
                icon: Icons.keyboard_arrow_up,
                text: LocaleKeys.menuVideo360PitchUp.tr,
                onTap: () => videoProcessing.updateVideo360(
                  pitch: videoProcessing.video360Pitch.value + 15,
                ),
              ),
              RpMenuItem(
                icon: Icons.keyboard_arrow_down,
                text: LocaleKeys.menuVideo360PitchDown.tr,
                onTap: () => videoProcessing.updateVideo360(
                  pitch: videoProcessing.video360Pitch.value - 15,
                ),
              ),
              RpMenuItem(
                icon: Icons.center_focus_strong,
                text: LocaleKeys.menuVideo360Reset.tr,
                onTap: () => videoProcessing.updateVideo360(yaw: 0, pitch: 0),
              ),
            ],
          ),
        if (SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.mpv)
          RpMenuItem(
            icon: Icons.auto_awesome,
            text: LocaleKeys.menuMpvVideoProcessing.tr,
            subMenuItems: [
              RpMenuItem(
                icon: videoProcessing.videoHdrToneMappingEnabled.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuHdrToneMapping.tr,
                onTap: () => videoProcessing.updateMpvVideoProcessing(
                  hdrToneMappingEnabled:
                      !videoProcessing.videoHdrToneMappingEnabled.value,
                ),
              ),
              RpMenuItem(
                icon: videoProcessing.videoHdrToneMappingAutoDetect.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuMpvHdrAutoDetect.tr,
                onTap: () => videoProcessing.updateMpvVideoProcessing(
                  hdrToneMappingAutoDetectEnabled:
                      !videoProcessing.videoHdrToneMappingAutoDetect.value,
                ),
              ),
              RpMenuItem(
                icon: videoProcessing.mpvHdr10PlusToneMappingEnabled.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuHdr10PlusToneMapping.tr,
                onTap: () => videoProcessing.updateMpvHdr10PlusToneMapping(
                  !videoProcessing.mpvHdr10PlusToneMappingEnabled.value,
                ),
              ),
              RpMenuItem(
                icon: videoProcessing.mpvYcgcoConversionEnabled.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuMpvYcgcoConversion.tr,
                onTap: () => videoProcessing.updateMpvYcgcoConversion(
                  !videoProcessing.mpvYcgcoConversionEnabled.value,
                ),
              ),
              RpMenuItem(
                icon: Icons.brightness_6,
                text:
                    '${LocaleKeys.menuSdrLuminance.tr} '
                    '(${videoProcessing.videoSdrLuminanceNits.value} nits)...',
                onTap: () async {
                  final luminance = await Get.dialog<int>(
                    VideoSdrLuminanceDialog(
                      luminanceNits:
                          videoProcessing.videoSdrLuminanceNits.value,
                    ),
                  );
                  if (luminance != null) {
                    await videoProcessing.updateMpvVideoProcessing(
                      sdrLuminanceNits: luminance,
                    );
                  }
                },
              ),
              RpMenuItem(
                icon: videoProcessing.mpvVideoEffectStack.isEmpty
                    ? Icons.tune
                    : Icons.check,
                text: LocaleKeys.menuMpvSoftwareEffect.tr,
                onTap: () async {
                  final result = await Get.dialog<VideoEffectsDialogResult>(
                    VideoEffectsSettingsDialog(
                      effects: videoProcessing.mpvVideoEffectStack.toList(),
                      strengthPercent:
                          videoProcessing.mpvVideoEffectStrengthPercent.value,
                    ),
                  );
                  if (result != null) {
                    await videoProcessing.updateMpvVideoProcessing(
                      effectStack: result.effects,
                      effectStrengthPercent: result.strengthPercent,
                    );
                  }
                },
              ),
              RpMenuItem(
                icon: videoProcessing.mpvVapourSynthScriptPath.value.isEmpty
                    ? Icons.filter_alt
                    : Icons.check,
                text: LocaleKeys.menuMpvVapourSynth.tr,
                onTap: _selectMpvVapourSynthScript,
              ),
              if (videoProcessing.mpvVapourSynthScriptPath.value.isNotEmpty)
                RpMenuItem(
                  icon: Icons.filter_alt_off,
                  text: LocaleKeys.menuMpvVapourSynthDisable.tr,
                  onTap: () => videoProcessing.setMpvVapourSynthScript(null),
                ),
            ],
          ),
        RpMenuItem(
          icon: Icons.aspect_ratio,
          text: LocaleKeys.menuVideoResize.tr,
          subMenuItems: [
            RpMenuItem(
              icon: Icons.tune,
              text: LocaleKeys.menuVideoResizeCondition.tr,
              subMenuItems: [
                for (final condition in VideoResizeCondition.values)
                  RpMenuItem(
                    icon:
                        videoProcessing.videoResizeCondition.value == condition
                        ? Icons.check
                        : null,
                    text: videoResizeConditionName(condition),
                    onTap: () =>
                        videoProcessing.updateVideoResize(condition: condition),
                  ),
              ],
            ),
            RpMenuItem(
              icon: Icons.settings,
              text: LocaleKeys.menuVideoResizeSettings.tr,
              onTap: () => _editVideoResizeTarget(videoProcessing),
            ),
            if (SettingsController.to.settings.playbackBackend ==
                PlaybackBackendKind.mpv)
              RpMenuItem(
                icon: Icons.high_quality,
                text: LocaleKeys.menuVideoResizer.tr,
                subMenuItems: [
                  for (final resizer in VideoResizer.values)
                    RpMenuItem(
                      icon: videoProcessing.videoResizer.value == resizer
                          ? Icons.check
                          : null,
                      text: videoResizerName(resizer),
                      onTap: () =>
                          videoProcessing.updateVideoResize(resizer: resizer),
                    ),
                ],
              ),
          ],
        ),
        RpMenuItem(
          icon: Icons.high_quality,
          text: LocaleKeys.menuVideoDisplayScalingQuality.tr,
          subMenuItems: [
            for (final quality in VideoDisplayScalingQuality.values)
              RpMenuItem(
                icon:
                    videoProcessing.videoDisplayScalingQuality.value == quality
                    ? Icons.check
                    : null,
                text: videoDisplayScalingQualityName(quality),
                onTap: () =>
                    videoProcessing.updateVideoDisplayScalingQuality(quality),
              ),
          ],
        ),
        if (SettingsController.to.settings.playbackBackend ==
                PlaybackBackendKind.gstreamer ||
            SettingsController.to.settings.playbackBackend ==
                PlaybackBackendKind.mpv)
          RpMenuItem(
            icon: Icons.transform,
            text: LocaleKeys.menuVideoGeometry.tr,
            subMenuItems: [
              if (SettingsController.to.settings.playbackBackend ==
                  PlaybackBackendKind.mpv)
                RpMenuItem(
                  icon: Icons.zoom_out_map,
                  text: LocaleKeys.menuVideoPanScan.tr,
                  onTap: () => _editMpvVideoPanScan(videoProcessing),
                ),
              for (final transform in VideoTransform.values)
                RpMenuItem(
                  icon: videoProcessing.videoTransform.value == transform
                      ? Icons.check
                      : null,
                  text: videoTransformName(transform),
                  onTap: () => videoProcessing.updateVideoTransform(
                    transform: transform,
                  ),
                ),
              RpMenuItem(
                icon: Icons.crop,
                text: LocaleKeys.menuVideoCropAspect.tr,
                subMenuItems: [
                  for (final aspect in VideoCropAspect.values)
                    RpMenuItem(
                      icon: videoProcessing.videoCropAspect.value == aspect
                          ? Icons.check
                          : null,
                      text: videoCropAspectName(aspect),
                      onTap: () => videoProcessing.updateVideoTransform(
                        cropAspect: aspect,
                      ),
                    ),
                ],
              ),
              RpMenuItem(
                icon: Icons.crop_free,
                text: LocaleKeys.menuVideoCropMargins.tr,
                onTap: () => _editVideoCropMargins(videoProcessing),
              ),
              RpMenuItem(
                icon: Icons.vertical_align_bottom,
                text: LocaleKeys.menuVideoBottomMargin.tr,
                shortcut:
                    'Ctrl+Alt+${videoShortcut('cycle_video_bottom_margin')}',
                subMenuItems: [
                  for (final (percent, key) in [
                    (0, LocaleKeys.menuVideoBottomMarginNone),
                    (5, LocaleKeys.menuVideoBottomMargin5),
                    (10, LocaleKeys.menuVideoBottomMargin10),
                    (15, LocaleKeys.menuVideoBottomMargin15),
                    (20, LocaleKeys.menuVideoBottomMargin20),
                    (25, LocaleKeys.menuVideoBottomMargin25),
                    (30, LocaleKeys.menuVideoBottomMargin30),
                  ])
                    RpMenuItem(
                      icon:
                          videoProcessing.videoBottomMarginPercent.value ==
                              percent
                          ? Icons.check
                          : null,
                      text: key.tr,
                      onTap: () => videoProcessing.updateVideoTransform(
                        bottomMarginPercent: percent,
                      ),
                    ),
                ],
              ),
              if (SettingsController.to.settings.playbackBackend ==
                  PlaybackBackendKind.mpv)
                RpMenuItem(
                  icon: videoProcessing.videoBottomMarginSubtitleOnly.value
                      ? Icons.check
                      : Icons.subtitles,
                  text: LocaleKeys.menuVideoBottomMarginSubtitleOnly.tr,
                  onTap: () => videoProcessing.updateVideoTransform(
                    subtitleOnlyBottomMargin:
                        !videoProcessing.videoBottomMarginSubtitleOnly.value,
                  ),
                ),
              if (SettingsController.to.settings.playbackBackend ==
                      PlaybackBackendKind.gstreamer ||
                  SettingsController.to.settings.playbackBackend ==
                      PlaybackBackendKind.mpv)
                RpMenuItem(
                  icon: Icons.threed_rotation,
                  text:
                      SettingsController.to.settings.playbackBackend ==
                          PlaybackBackendKind.mpv
                      ? LocaleKeys.menuMpvStereoOutput.tr
                      : LocaleKeys.menuVideoStereoConversion.tr,
                  subMenuItems: [
                    RpMenuItem(
                      icon: Icons.view_carousel,
                      text: LocaleKeys.menuVideoStereoLayout.tr,
                      subMenuItems: [
                        if (SettingsController.to.settings.playbackBackend ==
                            PlaybackBackendKind.mpv)
                          RpMenuItem(
                            icon: Icons.auto_fix_high,
                            text: LocaleKeys.menuVideoStereoDetectMetadata.tr,
                            onTap: videoProcessing
                                .detectVideoStereoLayoutFromMetadata,
                          ),
                        for (final (layout, key) in [
                          (
                            VideoStereoLayout.disabled,
                            LocaleKeys.menuVideoStereoDisabled,
                          ),
                          (
                            VideoStereoLayout.sideBySide,
                            LocaleKeys.menuVideoStereoSideBySide,
                          ),
                          (
                            VideoStereoLayout.topBottom,
                            LocaleKeys.menuVideoStereoTopBottom,
                          ),
                        ])
                          RpMenuItem(
                            icon: videoProcessing.stereoLayout.value == layout
                                ? Icons.check
                                : null,
                            text: key.tr,
                            onTap: () => videoProcessing.updateVideoStereoMode(
                              layout: layout,
                            ),
                          ),
                        if (SettingsController.to.settings.playbackBackend ==
                            PlaybackBackendKind.mpv)
                          RpMenuItem(
                            icon: videoProcessing.stereoSwapEyes.value
                                ? Icons.check
                                : Icons.swap_horiz,
                            text: LocaleKeys.menuVideoStereoSwapEyes.tr,
                            onTap: () => videoProcessing.updateVideoStereoMode(
                              swapEyes: !videoProcessing.stereoSwapEyes.value,
                            ),
                          ),
                        if (SettingsController.to.settings.playbackBackend ==
                            PlaybackBackendKind.mpv)
                          RpMenuItem(
                            icon: Icons.view_in_ar,
                            text: LocaleKeys.menuMpvStereoOutput.tr,
                            subMenuItems: [
                              for (final (output, key) in [
                                (
                                  MpvStereoOutput.mono,
                                  LocaleKeys.menuMpvStereoMono,
                                ),
                                (
                                  MpvStereoOutput.sideBySide,
                                  LocaleKeys.menuMpvStereoSideBySide,
                                ),
                                (
                                  MpvStereoOutput.topBottom,
                                  LocaleKeys.menuMpvStereoTopBottom,
                                ),
                                (
                                  MpvStereoOutput.redCyanAnaglyph,
                                  LocaleKeys.menuMpvStereoRedCyan,
                                ),
                                (
                                  MpvStereoOutput.redCyanGray,
                                  LocaleKeys.menuMpvStereoRedCyanGray,
                                ),
                                (
                                  MpvStereoOutput.redCyanHalfColor,
                                  LocaleKeys.menuMpvStereoRedCyanHalfColor,
                                ),
                                (
                                  MpvStereoOutput.redCyanColor,
                                  LocaleKeys.menuMpvStereoRedCyanColor,
                                ),
                                (
                                  MpvStereoOutput.greenMagentaGray,
                                  LocaleKeys.menuMpvStereoGreenMagentaGray,
                                ),
                                (
                                  MpvStereoOutput.greenMagentaHalfColor,
                                  LocaleKeys.menuMpvStereoGreenMagentaHalfColor,
                                ),
                                (
                                  MpvStereoOutput.greenMagentaColor,
                                  LocaleKeys.menuMpvStereoGreenMagentaColor,
                                ),
                                (
                                  MpvStereoOutput.greenMagentaDubois,
                                  LocaleKeys.menuMpvStereoGreenMagentaDubois,
                                ),
                                (
                                  MpvStereoOutput.yellowBlueGray,
                                  LocaleKeys.menuMpvStereoYellowBlueGray,
                                ),
                                (
                                  MpvStereoOutput.yellowBlueHalfColor,
                                  LocaleKeys.menuMpvStereoYellowBlueHalfColor,
                                ),
                                (
                                  MpvStereoOutput.yellowBlueColor,
                                  LocaleKeys.menuMpvStereoYellowBlueColor,
                                ),
                                (
                                  MpvStereoOutput.yellowBlueDubois,
                                  LocaleKeys.menuMpvStereoYellowBlueDubois,
                                ),
                                (
                                  MpvStereoOutput.redGreenGray,
                                  LocaleKeys.menuMpvStereoRedGreenGray,
                                ),
                                (
                                  MpvStereoOutput.rowInterleaved,
                                  LocaleKeys.menuMpvStereoRowInterleaved,
                                ),
                                (
                                  MpvStereoOutput.columnInterleaved,
                                  LocaleKeys.menuMpvStereoColumnInterleaved,
                                ),
                                (
                                  MpvStereoOutput.checkerboard,
                                  LocaleKeys.menuMpvStereoCheckerboard,
                                ),
                              ])
                                RpMenuItem(
                                  icon:
                                      videoProcessing.mpvStereoOutput.value ==
                                          output
                                      ? Icons.check
                                      : null,
                                  text: key.tr,
                                  onTap: () => videoProcessing
                                      .updateVideoStereoMode(output: output),
                                ),
                            ],
                          ),
                      ],
                    ),
                    RpMenuItem(
                      icon: Icons.remove_red_eye,
                      text: LocaleKeys.menuVideoStereoEye.tr,
                      subMenuItems: [
                        RpMenuItem(
                          icon:
                              videoProcessing.stereoEye.value ==
                                  VideoStereoEye.left
                              ? Icons.check
                              : null,
                          text: LocaleKeys.menuVideoStereoLeftEye.tr,
                          onTap: () => videoProcessing.updateVideoStereoMode(
                            eye: VideoStereoEye.left,
                          ),
                        ),
                        RpMenuItem(
                          icon:
                              videoProcessing.stereoEye.value ==
                                  VideoStereoEye.right
                              ? Icons.check
                              : null,
                          text: LocaleKeys.menuVideoStereoRightEye.tr,
                          onTap: () => videoProcessing.updateVideoStereoMode(
                            eye: VideoStereoEye.right,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              RpMenuItem(
                icon: videoProcessing.deinterlaceEnabled.value
                    ? Icons.check
                    : null,
                text: LocaleKeys.menuVideoDeinterlace.tr,
                shortcut: 'Ctrl+${videoShortcut('toggle_video_deinterlace')}',
                onTap: videoProcessing.toggleDeinterlacing,
              ),
            ],
          ),
        if (SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.gstreamer)
          RpMenuItem(
            icon: Icons.colorize,
            text: LocaleKeys.menuVideoEffects.tr,
            subMenuItems: [
              RpMenuItem(
                icon: Icons.wb_sunny,
                text: LocaleKeys.menuVideoGamma.trParams({
                  'value': videoProcessing.gamma.value.toStringAsFixed(2),
                }),
                subMenuItems: [
                  for (final gamma in gammaPresets)
                    RpMenuItem(
                      icon: (videoProcessing.gamma.value - gamma).abs() < 0.001
                          ? Icons.check
                          : null,
                      text: LocaleKeys.menuVideoGamma.trParams({
                        'value': gamma.toStringAsFixed(2),
                      }),
                      onTap: () => videoProcessing.updateGamma(gamma),
                    ),
                ],
              ),
              RpMenuItem(
                icon: Icons.tune,
                text: LocaleKeys.menuVideoEffectStrength.tr,
                subMenuItems: [
                  for (final (sigma, label) in effectPresets)
                    RpMenuItem(
                      icon:
                          (videoProcessing.effectSigma.value - sigma).abs() <
                              0.001
                          ? Icons.check
                          : null,
                      text: label.tr,
                      onTap: () => videoProcessing.updateEffectSigma(sigma),
                    ),
                ],
              ),
            ],
          ),
        RpMenuItem(
          icon: videoProcessing.colorControlsEnabled.value ? Icons.check : null,
          text: LocaleKeys.menuDisableRestoreColorControls.tr,
          shortcut: videoShortcut('toggle_video_color_controls'),
          onTap: videoProcessing.toggleColorControls,
        ),
        RpMenuItem(
          icon: Icons.color_lens,
          text: LocaleKeys.menuColorAdjustments.tr,
          subMenuItems: [
            RpMenuItem(
              icon: Icons.remove,
              text: LocaleKeys.menuDecreaseBrightness.tr,
              shortcut: videoShortcut('decrease_video_brightness'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.brightness, -1),
            ),
            RpMenuItem(
              icon: Icons.add,
              text: LocaleKeys.menuIncreaseBrightness.tr,
              shortcut: videoShortcut('increase_video_brightness'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.brightness, 1),
            ),
            RpMenuItem(
              icon: Icons.remove,
              text: LocaleKeys.menuDecreaseContrast.tr,
              shortcut: videoShortcut('decrease_video_contrast'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.contrast, -1),
            ),
            RpMenuItem(
              icon: Icons.add,
              text: LocaleKeys.menuIncreaseContrast.tr,
              shortcut: videoShortcut('increase_video_contrast'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.contrast, 1),
            ),
            RpMenuItem(
              icon: Icons.remove,
              text: LocaleKeys.menuDecreaseSaturation.tr,
              shortcut: videoShortcut('decrease_video_saturation'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.saturation, -1),
            ),
            RpMenuItem(
              icon: Icons.add,
              text: LocaleKeys.menuIncreaseSaturation.tr,
              shortcut: videoShortcut('increase_video_saturation'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.saturation, 1),
            ),
            RpMenuItem(
              icon: Icons.remove,
              text: LocaleKeys.menuDecreaseHue.tr,
              shortcut: videoShortcut('decrease_video_hue'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.hue, -1),
            ),
            RpMenuItem(
              icon: Icons.add,
              text: LocaleKeys.menuIncreaseHue.tr,
              shortcut: videoShortcut('increase_video_hue'),
              onTap: () =>
                  videoProcessing.adjustColor(VideoColorControl.hue, 1),
            ),
            if (SettingsController.to.settings.playbackBackend ==
                PlaybackBackendKind.mpv)
              RpMenuItem(
                icon: videoProcessing.mpvIccProfilePath.value.isEmpty
                    ? Icons.color_lens
                    : Icons.check,
                text: LocaleKeys.menuMpvIccProfile.tr,
                onTap: _selectMpvIccProfile,
              ),
            if (SettingsController.to.settings.playbackBackend ==
                    PlaybackBackendKind.mpv &&
                videoProcessing.mpvIccProfilePath.value.isNotEmpty)
              RpMenuItem(
                icon: Icons.clear,
                text: LocaleKeys.menuMpvIccProfileClear.tr,
                onTap: () => videoProcessing.setMpvIccProfile(null),
              ),
          ],
        ),
        RpMenuItem(
          icon: Icons.tune,
          text: LocaleKeys.menuControlPanel.tr,
          shortcut: videoShortcut('open_control_panel'),
          onTap: () => Get.dialog(const ControlPanelModal()),
        ),
      ],
    ),

    /// Subtitles
    RpMenuItem(
      text: LocaleKeys.menuSubtitles.tr,
      icon: Icons.subtitles,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.closed_caption,
          text: LocaleKeys.menuSubtitleTrack.tr,
          subMenuItems: _buildSubtitleTrackMenu(
            availableSubtitleTracks,
            currentSubtitleTrack,
            supportsSubtitleControls,
            supportsMpvSubtitleControls,
          ),
        ),
        RpMenuItem(
          icon: Icons.skip_next,
          text: LocaleKeys.menuCycleSubtitle.tr,
          shortcut: 'Alt+${videoShortcut('cycle_subtitle_track')}',
          onTap: SubtitleController.to.cycleSubtitleTrack,
        ),
        RpMenuItem(
          icon: Icons.sync,
          text: LocaleKeys.menuSubtitleSync.tr,
          subMenuItems: _buildSubtitleSyncMenu(supportsSubtitleControls),
        ),
        RpMenuItem(
          icon: Icons.add,
          text: LocaleKeys.menuAddSubtitle.tr,
          onTap: SubtitleController.to.loadSubtitle,
        ),
        RpMenuItem(
          icon: Icons.merge_type,
          text: LocaleKeys.menuCombineSubtitle.tr,
          onTap: SubtitleController.to.combineSubtitles,
        ),
        RpMenuItem(
          icon: Icons.remove,
          text: LocaleKeys.menuDisableSubtitle.tr,
          onTap: SubtitleController.to.disableSubtitle,
        ),
        RpMenuItem(
          icon: Icons.copy,
          text: LocaleKeys.menuCopyCurrentSubtitle.tr,
          onTap: SubtitleController.to.copyCurrentSubtitleToClipboard,
        ),
        RpMenuItem(
          icon: Icons.settings,
          text: LocaleKeys.menuSubtitleSettings.tr,
          onTap: () {
            Get.dialog(const SubtitleSettingsModal());
          },
        ),
      ],
    ),

    /// Audio
    RpMenuItem(
      text: LocaleKeys.menuAudio.tr,
      icon: Icons.audiotrack,
      subMenuItems: _buildAudioTrackMenu(
        availableAudioTracks,
        currentAudioTrack,
      ),
    ),

    /// Filters
    RpMenuItem(
      text: 'Filters',
      icon: Icons.tune,
      subMenuItems: [
        if (customFilterSettings.playbackBackend == PlaybackBackendKind.mpv &&
            customFilterSettings.mpvCustomVideoFilter.trim().isNotEmpty)
          RpMenuItem(
            icon: customFilterSettings.mpvCustomVideoFilterEnabled
                ? Icons.check
                : null,
            text:
                (customFilterSettings.mpvCustomVideoFilterEnabled
                        ? LocaleKeys.menuDisableCustomMpvVideoFilter
                        : LocaleKeys.menuEnableCustomMpvVideoFilter)
                    .tr,
            onTap: () => _toggleMpvCustomFilter(isAudio: false),
          ),
        if (customFilterSettings.playbackBackend == PlaybackBackendKind.mpv &&
            customFilterSettings.mpvCustomAudioFilter.trim().isNotEmpty)
          RpMenuItem(
            icon: customFilterSettings.mpvCustomAudioFilterEnabled
                ? Icons.check
                : null,
            text:
                (customFilterSettings.mpvCustomAudioFilterEnabled
                        ? LocaleKeys.menuDisableCustomMpvAudioFilter
                        : LocaleKeys.menuEnableCustomMpvAudioFilter)
                    .tr,
            onTap: () => _toggleMpvCustomFilter(isAudio: true),
          ),
        RpMenuItem(
          icon: Icons.movie_filter,
          text: 'Custom mpv video filter',
          onTap: () => MpvCustomFilterDialog.show(isAudio: false),
        ),
        RpMenuItem(
          icon: Icons.graphic_eq,
          text: 'Custom mpv audio filter',
          onTap: () => MpvCustomFilterDialog.show(isAudio: true),
        ),
        RpMenuItem(
          icon: Icons.clear,
          text: 'Clear custom mpv filters',
          onTap: () async {
            if (SettingsController.to.settings.playbackBackend !=
                PlaybackBackendKind.mpv) {
              RpSnackbar.error(
                message: 'Custom mpv filters require the mpv playback backend.',
              );
              return;
            }
            await SettingsController.to.updateMpvCustomFilters(
              videoFilter: '',
              audioFilter: '',
              videoFilterEnabled: false,
              audioFilterEnabled: false,
            );
            await VideoProcessingController.to.applyMpvCustomVideoFilter(
              '',
              enabled: false,
            );
            await VideoProcessingController.to.applyMpvCustomAudioFilter(
              '',
              enabled: false,
            );
          },
        ),
      ],
    ),

    if (Platform.isLinux)
      RpMenuItem(
        text: LocaleKeys.menuSkins.tr,
        icon: Icons.palette,
        subMenuItems: [
          RpMenuItem(
            text: LocaleKeys.menuSetIdleLogo.tr,
            onTap: _selectPlayerIdleLogo,
          ),
          if (playerIdleLogoSettings.playerIdleLogoPath.isNotEmpty)
            RpMenuItem(
              text: LocaleKeys.menuClearIdleLogo.tr,
              onTap: _clearPlayerIdleLogo,
            ),
          RpMenuItem(
            text: LocaleKeys.menuIdleLogoPosition.trArgsFmt([
              playerIdleLogoPositionName(
                playerIdleLogoSettings.playerIdleLogoPosition,
              ),
            ]),
            subMenuItems: [
              RpMenuItem(
                text: LocaleKeys.menuIdleLogoCenter.tr,
                onTap: () =>
                    _setPlayerIdleLogoPosition(SkinLogoPosition.center),
              ),
              RpMenuItem(
                text: LocaleKeys.menuIdleLogoTile.tr,
                onTap: () => _setPlayerIdleLogoPosition(SkinLogoPosition.tile),
              ),
              RpMenuItem(
                text: LocaleKeys.menuIdleLogoStretch.tr,
                onTap: () =>
                    _setPlayerIdleLogoPosition(SkinLogoPosition.stretch),
              ),
              RpMenuItem(
                text: LocaleKeys.menuIdleLogoFit.tr,
                onTap: () => _setPlayerIdleLogoPosition(SkinLogoPosition.fit),
              ),
            ],
          ),
        ],
      ),

    if (Platform.isLinux)
      RpMenuItem(
        text: LocaleKeys.menuMisc.tr,
        icon: Icons.more_horiz,
        subMenuItems: [
          RpMenuItem(
            icon: Icons.settings,
            text: LocaleKeys.miscPresetManager.tr,
            onTap: () => Get.dialog(const MiscPresetManagerDialog()),
          ),
          RpMenuItem(
            text: LocaleKeys.menuStayOnTop.tr,
            subMenuItems: [
              for (final mode in StayOnTopMode.values)
                RpMenuItem(
                  icon: stayOnTopMode == mode ? Icons.check : null,
                  text: stayOnTopModeName(mode),
                  onTap: () => _setPlayerStayOnTopMode(mode),
                ),
            ],
          ),
        ],
      ),

    if (aspectRatio != null)
      RpMenuItem(
        text: LocaleKeys.menuAspectRatio.tr,
        icon: Icons.aspect_ratio,
        subMenuItems: [
          if (!aspectRatio.isSupported)
            RpMenuItem(
              icon: Icons.info_outline,
              text: LocaleKeys.aspectRatioMpvOnly.tr,
              onTap: aspectRatio.showUnsupportedNotice,
            )
          else ...[
            RpMenuItem(
              icon: Icons.repeat,
              text: LocaleKeys.aspectRatioCycleMode.tr,
              shortcut: 'Ctrl+${videoShortcut('cycle_aspect_ratio_mode')}',
              onTap: aspectRatio.cycleMode,
            ),
            for (final mode in AspectRatioMode.values)
              RpMenuItem(
                icon: aspectRatio.configuration.value.mode == mode
                    ? Icons.check
                    : null,
                text: _aspectRatioModeName(mode),
                onTap: () => aspectRatio.updateConfiguration(
                  aspectRatio.configuration.value.copyWith(mode: mode),
                ),
              ),
            RpMenuItem(
              icon: Icons.repeat,
              text: LocaleKeys.aspectRatioCycleOverride.tr,
              shortcut: 'Ctrl+${videoShortcut('cycle_aspect_ratio_override')}',
              onTap: aspectRatio.cycleOverride,
            ),
            for (final override in AspectRatioOverride.values)
              RpMenuItem(
                icon:
                    aspectRatio.configuration.value.aspectRatioOverride ==
                        override
                    ? Icons.check
                    : null,
                text: _aspectRatioOverrideName(override),
                onTap: () => aspectRatio.updateConfiguration(
                  aspectRatio.configuration.value.copyWith(
                    aspectRatioOverride: override,
                  ),
                ),
              ),
            RpMenuItem(
              icon: Icons.settings,
              text: LocaleKeys.aspectRatioSettings.tr,
              onTap: () => Get.dialog(
                AspectRatioSettingsDialog(
                  configuration: aspectRatio.configuration.value,
                ),
              ),
            ),
          ],
        ],
      ),

    if (frameSize != null)
      RpMenuItem(
        text: LocaleKeys.menuFrameSize.tr,
        icon: Icons.aspect_ratio,
        subMenuItems: [
          RpMenuItem(
            icon: Icons.fit_screen,
            text: LocaleKeys.frameSizeActualSize.tr,
            onTap: frameSize.resetSize,
          ),
          RpMenuItem(
            icon: Icons.photo_size_select_large,
            text: LocaleKeys.frameSizePresets.tr,
            subMenuItems: [
              RpMenuItem(
                icon: Icons.skip_next,
                text: LocaleKeys.frameSizeCyclePresets.tr,
                shortcut: videoShortcut('cycle_frame_size_presets'),
                onTap: frameSize.cyclePresets,
              ),
              for (final preset in frameSize.allPresets)
                RpMenuItem(
                  icon: frameSize.transform == preset.transform
                      ? Icons.check
                      : null,
                  text: _frameSizePresetName(preset),
                  onTap: () => frameSize.applyPreset(preset),
                ),
              RpMenuItem(
                icon: Icons.edit,
                text: LocaleKeys.frameSizePresetManager.tr,
                onTap: () => Get.dialog(const FrameSizePresetManagerDialog()),
              ),
            ],
          ),
          RpMenuItem(
            icon: Icons.zoom_in,
            text: LocaleKeys.frameSizeZoomIn.tr,
            shortcut: videoShortcut('frame_size_zoom_in'),
            onTap: frameSize.zoomIn,
          ),
          RpMenuItem(
            icon: Icons.zoom_out,
            text: LocaleKeys.frameSizeZoomOut.tr,
            shortcut: videoShortcut('frame_size_zoom_out'),
            onTap: frameSize.zoomOut,
          ),
          RpMenuItem(
            icon: Icons.swap_horiz,
            text: LocaleKeys.frameSizeStretchHorizontal.tr,
            shortcut: videoShortcut('frame_size_stretch_horizontal'),
            onTap: frameSize.stretchHorizontal,
          ),
          RpMenuItem(
            icon: Icons.unfold_less,
            text: LocaleKeys.frameSizeCompressHorizontal.tr,
            shortcut: videoShortcut('frame_size_compress_horizontal'),
            onTap: frameSize.compressHorizontal,
          ),
          RpMenuItem(
            icon: Icons.swap_vert,
            text: LocaleKeys.frameSizeStretchVertical.tr,
            shortcut: videoShortcut('frame_size_stretch_vertical'),
            onTap: frameSize.stretchVertical,
          ),
          RpMenuItem(
            icon: Icons.compress,
            text: LocaleKeys.frameSizeCompressVertical.tr,
            shortcut: videoShortcut('frame_size_compress_vertical'),
            onTap: frameSize.compressVertical,
          ),
          RpMenuItem(
            icon: Icons.open_with,
            text: LocaleKeys.frameSizeMove.tr,
            subMenuItems: [
              RpMenuItem(
                icon: Icons.arrow_upward,
                text: LocaleKeys.frameSizeMoveUp.tr,
                shortcut: 'Ctrl+${videoShortcut('frame_size_move_up')}',
                onTap: () => frameSize.moveBy(dx: 0, dy: -0.05),
              ),
              RpMenuItem(
                icon: Icons.arrow_downward,
                text: LocaleKeys.frameSizeMoveDown.tr,
                shortcut: 'Ctrl+${videoShortcut('frame_size_move_down')}',
                onTap: () => frameSize.moveBy(dx: 0, dy: 0.05),
              ),
              RpMenuItem(
                icon: Icons.arrow_back,
                text: LocaleKeys.frameSizeMoveLeft.tr,
                shortcut: 'Ctrl+${videoShortcut('frame_size_move_left')}',
                onTap: () => frameSize.moveBy(dx: -0.05, dy: 0),
              ),
              RpMenuItem(
                icon: Icons.arrow_forward,
                text: LocaleKeys.frameSizeMoveRight.tr,
                shortcut: 'Ctrl+${videoShortcut('frame_size_move_right')}',
                onTap: () => frameSize.moveBy(dx: 0.05, dy: 0),
              ),
            ],
          ),
          RpMenuItem(
            icon: Icons.center_focus_strong,
            text: LocaleKeys.frameSizeActualPosition.tr,
            shortcut: 'Ctrl+${videoShortcut('frame_size_actual_position')}',
            onTap: frameSize.resetPosition,
          ),
          RpMenuItem(
            icon: Icons.crop,
            text: LocaleKeys.frameSizeMargins.tr,
            onTap: () =>
                Get.dialog(FrameSizeMarginsDialog(margins: frameSize.margins)),
          ),
          RpMenuItem(
            icon: frameSize.configuration.value.marginsOnlyInFullscreen
                ? Icons.check
                : Icons.fullscreen,
            text: LocaleKeys.frameSizeMarginsOnlyFullscreen.tr,
            onTap: () => frameSize.setMarginsOnlyInFullscreen(
              !frameSize.configuration.value.marginsOnlyInFullscreen,
            ),
          ),
          RpMenuItem(
            icon: frameSize.configuration.value.rememberSizePosition
                ? Icons.check
                : Icons.history,
            text: LocaleKeys.frameSizeRememberSizePosition.tr,
            onTap: () => frameSize.setRememberSizePosition(
              !frameSize.configuration.value.rememberSizePosition,
            ),
          ),
          RpMenuItem(
            icon: frameSize.configuration.value.rememberMargins
                ? Icons.check
                : Icons.history,
            text: LocaleKeys.frameSizeRememberMargins.tr,
            onTap: () => frameSize.setRememberMargins(
              !frameSize.configuration.value.rememberMargins,
            ),
          ),
        ],
      ),

    /// Window Size
    RpMenuItem(
      text: LocaleKeys.menuWindowSize.tr,
      icon: Icons.aspect_ratio,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.minimize,
          text: LocaleKeys.menuMinimize.tr,
          onTap: WindowActionsController.to.minimizeWindow,
        ),
        if (windowSize != null) ...[
          RpMenuItem(
            icon: Icons.photo_size_select_small,
            text: LocaleKeys.menuWindowSizeMinimum.tr,
            onTap: windowSize.resizeToMinimum,
          ),
          for (final scale in [0.5, 1.0, 1.5, 2.0])
            RpMenuItem(
              icon: Icons.aspect_ratio,
              text: LocaleKeys.menuWindowSizeVideoScale.trParams({
                'scale': scale.toStringAsFixed(1),
              }),
              onTap: () => windowSize.resizeToVideoOutputScale(scale),
            ),
          for (
            var index = 0;
            index < windowSize.desktopSizePercentages.length;
            index++
          )
            RpMenuItem(
              icon: Icons.desktop_windows,
              text: LocaleKeys.menuWindowSizeDesktopPercent.trParams({
                'percent': '${windowSize.desktopSizePercentages[index]}',
              }),
              shortcut:
                  'Alt+${videoShortcut("window_size_desktop_${index + 1}")}',
              onTap: () => windowSize.resizeToDesktopPercent(
                windowSize.desktopSizePercentages[index],
              ),
            ),
          RpMenuItem(
            icon: Icons.open_in_full,
            text: LocaleKeys.menuWindowSizeMaximum.tr,
            onTap: windowSize.maximizeToWorkArea,
          ),
          RpMenuItem(
            icon: Icons.video_file,
            text: LocaleKeys.menuWindowSizeFitVideo.tr,
            onTap: windowSize.fitToVideoAspectRatio,
          ),
          RpMenuItem(
            icon: Icons.straighten,
            text: LocaleKeys.menuWindowSizeCustom.tr,
            onTap: () => Get.dialog(const CustomWindowSizeDialog()),
          ),
          RpMenuItem(
            icon: Icons.zoom_in,
            text: LocaleKeys.menuWindowSizeIncrease.tr,
            shortcut: 'Ctrl+Alt+${videoShortcut('window_size_increase')}',
            onTap: () => windowSize.resizeByStep(increase: true),
          ),
          RpMenuItem(
            icon: Icons.zoom_out,
            text: LocaleKeys.menuWindowSizeDecrease.tr,
            shortcut: 'Ctrl+Alt+${videoShortcut('window_size_decrease')}',
            onTap: () => windowSize.resizeByStep(increase: false),
          ),
          RpMenuItem(
            icon: Icons.open_with,
            text: LocaleKeys.menuWindowSizeMove.tr,
            subMenuItems: [
              for (final entry in [
                (
                  LocaleKeys.menuWindowSizeCenter,
                  WindowPlacement.center,
                  'window_size_place_center',
                ),
                (
                  LocaleKeys.menuWindowSizeTopLeft,
                  WindowPlacement.topLeft,
                  'window_size_place_top_left',
                ),
                (
                  LocaleKeys.menuWindowSizeTopRight,
                  WindowPlacement.topRight,
                  'window_size_place_top_right',
                ),
                (
                  LocaleKeys.menuWindowSizeBottomLeft,
                  WindowPlacement.bottomLeft,
                  'window_size_place_bottom_left',
                ),
                (
                  LocaleKeys.menuWindowSizeBottomRight,
                  WindowPlacement.bottomRight,
                  'window_size_place_bottom_right',
                ),
              ])
                RpMenuItem(
                  text: entry.$1.tr,
                  shortcut: 'Ctrl+Alt+${videoShortcut(entry.$3)}',
                  onTap: () => windowSize.placeWindow(entry.$2),
                ),
              for (final entry in [
                (
                  LocaleKeys.menuWindowSizeMoveLeft,
                  'window_size_move_left',
                  -0.05,
                  0.0,
                ),
                (
                  LocaleKeys.menuWindowSizeMoveRight,
                  'window_size_move_right',
                  0.05,
                  0.0,
                ),
                (
                  LocaleKeys.menuWindowSizeMoveUp,
                  'window_size_move_up',
                  0.0,
                  -0.05,
                ),
                (
                  LocaleKeys.menuWindowSizeMoveDown,
                  'window_size_move_down',
                  0.0,
                  0.05,
                ),
              ])
                RpMenuItem(
                  text: entry.$1.tr,
                  shortcut: 'Ctrl+Alt+${videoShortcut(entry.$2)}',
                  onTap: () => windowSize.moveByDesktopFraction(
                    dx: entry.$3,
                    dy: entry.$4,
                  ),
                ),
            ],
          ),
          RpMenuItem(
            icon: Icons.settings,
            text: LocaleKeys.menuWindowSizeControl.tr,
            onTap: () => Get.dialog(const WindowSizeSettingsDialog()),
          ),
        ],
        RpMenuItem(
          icon: Icons.open_in_full,
          text: LocaleKeys.menuMaximizeRestore.tr,
          onTap: WindowActionsController.to.toggleWindowSize,
        ),
        RpMenuItem(
          icon: Icons.fullscreen,
          text: LocaleKeys.menuFullscreen.tr,
          onTap: WindowActionsController.to.toggleFullScreenWindow,
        ),
        RpMenuItem(
          icon: Icons.fullscreen_exit,
          text: LocaleKeys.menuExitFullscreen.tr,
          onTap: WindowActionsController.to.exitFullscreen,
        ),
      ],
    ),

    RpMenuItem(
      icon: Icons.fullscreen,
      text: LocaleKeys.menuFullscreenKeepAspect.tr,
      onTap: WindowActionsController.to.toggleFullscreenKeepAspectRatio,
    ),
    RpMenuItem(
      icon: Icons.fullscreen,
      text: LocaleKeys.menuFullscreenStretch.tr,
      shortcut: 'Ctrl+${videoShortcut('toggle_fullscreen_stretch')}',
      onTap: WindowActionsController.to.toggleFullscreenStretch,
    ),

    // Preferences submenu
    RpMenuItem(
      text: LocaleKeys.menuPreferences.tr,
      icon: Icons.settings,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.settings,
          text: LocaleKeys.preferencesOpen.tr,
          shortcut: videoShortcut('open_preferences'),
          onTap: () => Get.dialog(const PreferencesDialog()),
        ),
        RpMenuItem(
          icon: Icons.keyboard,
          text: LocaleKeys.menuKeyboardBindings.tr,
          onTap: () {
            Get.dialog(const KeyboardBindingsModal());
          },
        ),
        RpMenuItem(
          text: LocaleKeys.menuDoubleClickAction.tr,
          icon: Icons.mouse,
          subMenuItems: [
            RpMenuItem(
              icon:
                  SettingsController.to.settings.doubleClickAction ==
                      DoubleClickAction.toggleWindowSize
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuMaximizeMinimizeWindow.tr,
              onTap: () async {
                await SettingsController.to.updateDoubleClickAction(
                  DoubleClickAction.toggleWindowSize,
                );
              },
            ),
            RpMenuItem(
              icon:
                  SettingsController.to.settings.doubleClickAction ==
                      DoubleClickAction.playPause
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuPlayPauseVideo.tr,
              onTap: () async {
                await SettingsController.to.updateDoubleClickAction(
                  DoubleClickAction.playPause,
                );
              },
            ),
          ],
        ),
        RpMenuItem(
          text: LocaleKeys.menuLanguage.tr,
          icon: Icons.language,
          subMenuItems: [
            for (final language in AppLanguage.values)
              RpMenuItem(
                icon: currentLanguage == language ? Icons.check : null,
                text: language.displayName,
                onTap: () async {
                  await SettingsController.to.updateLanguage(language);
                },
              ),
          ],
        ),
        RpMenuItem(
          text: LocaleKeys.menuPlaybackBackend.tr,
          icon: Icons.memory,
          subMenuItems: [
            for (final backend in PlaybackBackendKind.values)
              RpMenuItem(
                icon: SettingsController.to.settings.playbackBackend == backend
                    ? Icons.check
                    : null,
                text: _playbackBackendName(backend),
                onTap: () async {
                  if (SettingsController.to.settings.playbackBackend !=
                      backend) {
                    await ControlsController.to.stop();
                  }
                  await SettingsController.to.updatePlaybackBackend(backend);
                  await NativePlaybackBackendController.to.setBackend(
                    backend,
                    videoSink:
                        SettingsController.to.settings.gstreamerVideoSink,
                  );
                },
              ),
          ],
        ),
        RpMenuItem(
          icon: Icons.fast_forward,
          text: LocaleKeys.menuSeekIntervals.tr,
          onTap: () {
            final context = Get.context;
            if (context != null) {
              SeekSettingsModal.show(context);
            }
          },
        ),
        RpMenuItem(
          text: LocaleKeys.menuWhenPlaylistEnds.tr,
          icon: Icons.playlist_remove,
          subMenuItems: [
            RpMenuItem(
              icon:
                  SettingsController.to.settings.playlistEndBehavior ==
                      PlaylistEndBehavior.showHomeScreen
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuShowHomeScreen.tr,
              onTap: () async {
                await SettingsController.to.updatePlaylistEndBehavior(
                  PlaylistEndBehavior.showHomeScreen,
                );
                RpSnackbar.success(
                  title: LocaleKeys.snackPlaylistEndBehaviorUpdated.tr,
                  message: LocaleKeys.snackPlaylistEndHomeMsg.tr,
                );
              },
            ),
            RpMenuItem(
              icon:
                  SettingsController.to.settings.playlistEndBehavior ==
                      PlaylistEndBehavior.shutdown
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuShutdownApplication.tr,
              onTap: () async {
                await SettingsController.to.updatePlaylistEndBehavior(
                  PlaylistEndBehavior.shutdown,
                );
                RpSnackbar.success(
                  title: LocaleKeys.snackPlaylistEndBehaviorUpdated.tr,
                  message: LocaleKeys.snackPlaylistEndShutdownMsg.tr,
                );
              },
            ),
          ],
        ),
      ],
    ),

    /// Playlist
    RpMenuItem(
      text: LocaleKeys.menuPlaylist.tr,
      icon: Icons.playlist_play,
      shortcut: videoShortcut('toggle_playlist_window'),
      subMenuItems: [
        /// Playlist Type submenu
        RpMenuItem(
          text: LocaleKeys.menuPlaylistType.tr,
          icon: Icons.featured_play_list,
          subMenuItems: [
            RpMenuItem(
              icon: currentType == PlaylistType.defaultPlaylistType
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuDefault.tr,
              onTap: () => PlaylistTypeController.to.changePlaylistType(
                PlaylistType.defaultPlaylistType,
              ),
            ),
            RpMenuItem(
              icon: currentType == PlaylistType.potPlayerPlaylistType
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuPotPlayer.tr,
              onTap: () => PlaylistTypeController.to.changePlaylistType(
                PlaylistType.potPlayerPlaylistType,
              ),
            ),
          ],
        ),

        /// Control Panel
        RpMenuItem(
          text: LocaleKeys.menuControlPanel.tr,
          icon: Icons.tune,
          shortcut: videoShortcut('open_control_panel'),
          onTap: () {
            Get.dialog(const ControlPanelModal());
          },
        ),

        /// Playback/System Info
        RpMenuItem(
          text: LocaleKeys.menuPlaybackSystemInfo.tr,
          icon: Icons.info_outline,
          shortcut: 'Ctrl+${videoShortcut('open_playback_system_info')}',
          onTap: () {
            Get.dialog(const PlaybackSystemInfoDialog());
          },
        ),

        /// Shuffle Playlist
        RpMenuItem(
          icon: Icons.shuffle,
          text: LocaleKeys.menuShufflePlaylist.tr,
          onTap: () {
            Get.find<AlbumContentController>().shufflePlaylistContent();
            RpSnackbar.success(
              title: LocaleKeys.snackPlaylistShuffled.tr,
              message: LocaleKeys.snackPlaylistShuffledMsg.tr,
            );
          },
        ),

        /// Playlist Load Behavior submenu
        RpMenuItem(
          text: LocaleKeys.menuWhenLoadingFiles.tr,
          icon: Icons.playlist_add,
          subMenuItems: [
            RpMenuItem(
              icon:
                  SettingsController.to.settings.playlistLoadBehavior ==
                      PlaylistLoadBehavior.clearAndReplace
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuClearAndReplacePlaylist.tr,
              onTap: () async {
                await SettingsController.to.updatePlaylistLoadBehavior(
                  PlaylistLoadBehavior.clearAndReplace,
                );
                RpSnackbar.success(
                  title: LocaleKeys.snackPlaylistBehaviorUpdated.tr,
                  message: LocaleKeys.snackPlaylistLoadClearMsg.tr,
                );
              },
            ),
            RpMenuItem(
              icon:
                  SettingsController.to.settings.playlistLoadBehavior ==
                      PlaylistLoadBehavior.appendToExisting
                  ? Icons.check
                  : null,
              text: LocaleKeys.menuAppendToExistingPlaylist.tr,
              onTap: () async {
                await SettingsController.to.updatePlaylistLoadBehavior(
                  PlaylistLoadBehavior.appendToExisting,
                );
                RpSnackbar.success(
                  title: LocaleKeys.snackPlaylistBehaviorUpdated.tr,
                  message: LocaleKeys.snackPlaylistLoadAppendMsg.tr,
                );
              },
            ),
          ],
        ),
      ],
    ),

    /// Bookmarks
    RpMenuItem(
      text: LocaleKeys.menuBookmarks.tr,
      icon: Icons.bookmark,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.bookmark_add,
          text: LocaleKeys.menuAddBookmark.tr,
          onTap: () async {
            await BookmarkController.to.addBookmark();
          },
        ),
        RpMenuItem(
          icon: Icons.bookmark_border,
          text: LocaleKeys.menuShowBookmarks.tr,
          onTap: () {
            BookmarkController.to.toggleBookmarkOverlay();
          },
        ),
        RpMenuItem(
          icon: SettingsController.to.settings.showBookmarkListInMenu
              ? Icons.check
              : null,
          text: LocaleKeys.menuShowBookmarkListInMenu.tr,
          onTap: () async {
            await SettingsController.to.updateShowBookmarkListInMenu(
              !SettingsController.to.settings.showBookmarkListInMenu,
            );
          },
        ),
        if (SettingsController.to.settings.showBookmarkListInMenu)
          ...BookmarkController.to.bookmarks.indexed.map((entry) {
            final (index, bookmark) = entry;
            final name = bookmark.name.trim();
            return RpMenuItem(
              icon: Icons.bookmark,
              text: name.isEmpty
                  ? bookmark.formattedTimestamp
                  : '${bookmark.formattedTimestamp} - $name',
              onTap: () async {
                await BookmarkController.to.jumpToBookmark(index);
              },
            );
          }),
        RpMenuItem(
          icon: Icons.edit_note,
          text: LocaleKeys.bookmarkEditorTitle.tr,
          onTap: () {
            Get.dialog(const BookmarkEditorModal());
          },
        ),
        RpMenuItem(
          icon: Icons.skip_next,
          text: LocaleKeys.menuNextBookmark.tr,
          onTap: () async {
            await BookmarkController.to.jumpToNextBookmark();
          },
        ),
        RpMenuItem(
          icon: Icons.skip_previous,
          text: LocaleKeys.menuPreviousBookmark.tr,
          onTap: () async {
            await BookmarkController.to.jumpToPreviousBookmark();
          },
        ),
        RpMenuItem(
          icon: Icons.clear_all,
          text: LocaleKeys.menuClearAllBookmarks.tr,
          onTap: () {
            final video = VideoAndControlController.to.currentVideo.value;
            if (video != null) {
              // Show confirmation dialog before clearing
              Get.dialog(
                Builder(
                  builder: (context) => AlertDialog(
                    backgroundColor: RpColors.gray_900,
                    title: Text(
                      LocaleKeys.dialogClearAllBookmarksTitle.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    content: Text(
                      LocaleKeys.dialogClearAllBookmarksMessage.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(LocaleKeys.cancel.tr),
                      ),
                      TextButton(
                        onPressed: () {
                          BookmarkController.to.clearBookmarksForVideo(
                            video.location,
                          );
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          LocaleKeys.clearAll.tr,
                          style: const TextStyle(color: RpColors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              RpSnackbar.warning(message: LocaleKeys.noVideoPlaying.tr);
            }
          },
        ),
      ],
    ),

    /// A-B Loop Segments
    RpMenuItem(
      text: LocaleKeys.menuAbLoopSegments.tr,
      icon: Icons.repeat,
      subMenuItems: [
        RpMenuItem(
          icon: Icons.add,
          text: LocaleKeys.menuAddSegmentAtCurrentPosition.tr,
          onTap: () async {
            ABLoopController.to.addSegmentAtCurrentPosition();
          },
        ),
        RpMenuItem(
          icon: Icons.list,
          text: LocaleKeys.menuShowSegments.tr,
          onTap: () {
            ABLoopController.to.toggleOverlay();
          },
        ),
        RpMenuItem(
          icon: Icons.play_circle,
          text: LocaleKeys.menuStartStopABLoopPlayback.tr,
          onTap: () {
            ABLoopController.to.toggleABLoopPlayback();
          },
        ),
        if (Platform.isLinux)
          RpMenuItem(
            icon: Icons.subtitles,
            text: LocaleKeys.subtitleRepeatMenu.tr,
            subMenuItems: [
              RpMenuItem(
                icon: Icons.folder_open,
                text: LocaleKeys.subtitleRepeatLoadFile.tr,
                onTap: PlaybackSectionRepeatController.to.loadSubtitleFile,
              ),
              RpMenuItem(
                icon: Icons.skip_previous,
                text: LocaleKeys.subtitleRepeatPrevious.tr,
                onTap: () => PlaybackSectionRepeatController.to
                    .repeatSubtitleSection(SectionRepeatNavigation.previous),
              ),
              RpMenuItem(
                icon: Icons.replay,
                text: LocaleKeys.subtitleRepeatCurrent.tr,
                onTap: () => PlaybackSectionRepeatController.to
                    .repeatSubtitleSection(SectionRepeatNavigation.current),
              ),
              RpMenuItem(
                icon: Icons.skip_next,
                text: LocaleKeys.subtitleRepeatNext.tr,
                onTap: () => PlaybackSectionRepeatController.to
                    .repeatSubtitleSection(SectionRepeatNavigation.next),
              ),
            ],
          ),
        if (Platform.isLinux)
          RpMenuItem(
            icon: Icons.bookmarks,
            text: LocaleKeys.markedSectionRepeatMenu.tr,
            subMenuItems: [
              RpMenuItem(
                icon: Icons.skip_previous,
                text: LocaleKeys.markedSectionRepeatPrevious.tr,
                onTap: () => PlaybackSectionRepeatController.to
                    .repeatMarkedSection(SectionRepeatNavigation.previous),
              ),
              RpMenuItem(
                icon: Icons.replay,
                text: LocaleKeys.markedSectionRepeatCurrent.tr,
                onTap: () => PlaybackSectionRepeatController.to
                    .repeatMarkedSection(SectionRepeatNavigation.current),
              ),
              RpMenuItem(
                icon: Icons.skip_next,
                text: LocaleKeys.markedSectionRepeatNext.tr,
                onTap: () => PlaybackSectionRepeatController.to
                    .repeatMarkedSection(SectionRepeatNavigation.next),
              ),
            ],
          ),
        if (Platform.isLinux &&
            PlaybackSectionRepeatController.to.isRepeating.value)
          RpMenuItem(
            icon: Icons.stop,
            text: LocaleKeys.playbackSectionRepeatStop.tr,
            onTap: PlaybackSectionRepeatController.to.stopRepeat,
          ),
        RpMenuItem(
          icon: Icons.skip_next,
          text: LocaleKeys.menuNextSegment.tr,
          onTap: () async {
            await ABLoopController.to.jumpToNextSegment();
          },
        ),
        RpMenuItem(
          icon: Icons.skip_previous,
          text: LocaleKeys.menuPreviousSegment.tr,
          onTap: () async {
            await ABLoopController.to.jumpToPreviousSegment();
          },
        ),
        RpMenuItem(
          icon: Icons.file_upload,
          text: LocaleKeys.menuImportPBF.tr,
          onTap: () async {
            final result = await FilePicker.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pbf'],
            );
            if (result.isNotEmpty && result.single.path != null) {
              await ABLoopController.to.importFromPBF(result.single.path!);
            }
          },
        ),
        RpMenuItem(
          icon: Icons.file_download,
          text: LocaleKeys.menuExportPBF.tr,
          onTap: () async {
            await ABLoopController.to.exportToPBF();
          },
        ),
        RpMenuItem(
          icon: Icons.clear_all,
          text: LocaleKeys.menuClearAllSegments.tr,
          onTap: () {
            final segments = ABLoopController.to.segments;
            if (segments.isEmpty) {
              RpSnackbar.info(message: LocaleKeys.noSegmentsToClear.tr);
              return;
            }

            // Show confirmation dialog
            Get.dialog(
              Builder(
                builder: (context) => AlertDialog(
                  backgroundColor: RpColors.gray_900,
                  title: Text(
                    LocaleKeys.dialogClearAllSegmentsTitle.tr,
                    style: const TextStyle(color: RpColors.white),
                  ),
                  content: Text(
                    LocaleKeys.dialogClearAllSegmentsMessage.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(LocaleKeys.cancel.tr),
                    ),
                    TextButton(
                      onPressed: () {
                        ABLoopController.to.clearSegments();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        LocaleKeys.clearAll.tr,
                        style: const TextStyle(color: RpColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    ),

    /// About
    RpMenuItem(
      text: LocaleKeys.menuAbout.tr,
      icon: Icons.info_outline,
      shortcut: videoShortcut('open_about'),
      onTap: () {
        Get.dialog(const RpAboutDialog());
      },
    ),

    /// Exit
    RpMenuItem(
      text: LocaleKeys.menuExit.tr,
      icon: Icons.exit_to_app,
      onTap: () {
        WindowActionsController.to.closeWindow();
      },
    ),
  ];
}

RpMenuItem _openFileFilterItem(
  OpenFileFilter filter,
  String label,
  OpenFileFilter selectedFilter,
) {
  final selected = filter == selectedFilter;
  return RpMenuItem(
    text: selected ? '$label (${LocaleKeys.openOptionSelected.tr})' : label,
    onTap: () => SettingsController.to.updateOpenFileFilter(filter),
  );
}

RpMenuItem _defaultOpenActionItem(
  DefaultOpenAction action,
  String label,
  DefaultOpenAction selectedAction,
) {
  final selected = action == selectedAction;
  return RpMenuItem(
    text: selected ? '$label (${LocaleKeys.openOptionSelected.tr})' : label,
    onTap: () => SettingsController.to.updateDefaultOpenAction(action),
  );
}

String _playbackBackendName(PlaybackBackendKind backend) {
  switch (backend) {
    case PlaybackBackendKind.mpv:
      return 'mpv';
    case PlaybackBackendKind.gstreamer:
      return 'GStreamer';
    case PlaybackBackendKind.vlc:
      return 'VLC';
  }
}

String _gstreamerVideoSinkName(GStreamerVideoSink sink) => switch (sink) {
  GStreamerVideoSink.flutterTexture => 'Flutter texture',
  GStreamerVideoSink.glimagesink => 'GStreamer OpenGL (glimagesink)',
  GStreamerVideoSink.vulkansink => 'GStreamer Vulkan (vulkansink)',
};

RpMenuItem _playbackRepeatModeItem(
  PlaybackRepeatMode mode,
  String text,
  PlaybackRepeatMode currentMode,
) {
  return RpMenuItem(
    icon: mode == currentMode ? Icons.check : null,
    text: text,
    onTap: () => SettingsController.to.updatePlaybackRepeatMode(mode),
  );
}

List<RpMenuItem> _buildAudioTrackMenu(
  List<AudioTrack> availableAudioTracks,
  AudioTrack? currentAudioTrack,
) {
  List<RpMenuItem> audioMenuItems = [];
  // If no tracks are available, show a message
  if (availableAudioTracks.isEmpty) {
    audioMenuItems.add(
      RpMenuItem(
        icon: null,
        text: LocaleKeys.menuNoAdditionalTracks.tr,
        enabled: false,
        onTap: () {},
      ),
    );
  } else {
    // Add all available audio tracks
    for (int i = 0; i < availableAudioTracks.length; i++) {
      final track = availableAudioTracks[i];
      final isSelected = currentAudioTrack?.id == track.id;
      final displayName = AudioTrackController.to.getAudioTrackDisplayName(
        track,
      );

      audioMenuItems.add(
        RpMenuItem(
          icon: isSelected ? Icons.check : null,
          text: displayName,
          onTap: () async {
            try {
              await AudioTrackController.to.selectAudioTrack(track);
            } catch (e) {
              //do nothing
            }
          },
        ),
      );
    }
  }
  audioMenuItems.add(
    RpMenuItem(
      icon: ToolsController.to.isStreamRecording.value
          ? Icons.stop_circle
          : Icons.audiotrack,
      text: ToolsController.to.isStreamRecording.value
          ? LocaleKeys.menuStopStreamRecording.tr
          : LocaleKeys.menuStartAudioOnlyRecording.tr,
      onTap: () async {
        if (!ToolsController.to.isStreamRecording.value) {
          await SettingsController.to.updateFfmpegAudioOnlyRecording(true);
        }
        await ToolsController.to.toggleStreamRecording();
      },
    ),
  );

  return audioMenuItems;
}

List<RpMenuItem> _buildSubtitleTrackMenu(
  List<SubtitleTrack> availableSubtitleTracks,
  SubtitleTrack? currentSubtitleTrack,
  bool supportsSubtitleControls,
  bool supportsMpvSubtitleControls,
) {
  if (!supportsSubtitleControls) {
    return [
      RpMenuItem(
        icon: null,
        text: LocaleKeys.subtitleTrackBackendRequired.tr,
        enabled: false,
        onTap: () {},
      ),
    ];
  }

  final subtitleMenuItems = <RpMenuItem>[
    if (supportsMpvSubtitleControls)
      RpMenuItem(
        icon: currentSubtitleTrack?.id == SubtitleTrack.auto().id
            ? Icons.check
            : null,
        text: LocaleKeys.menuSubtitleTrackAuto.tr,
        onTap: SubtitleController.to.selectAutomaticSubtitleTrack,
      ),
  ];

  if (availableSubtitleTracks.isEmpty) {
    subtitleMenuItems.add(
      RpMenuItem(
        icon: null,
        text: LocaleKeys.menuNoAdditionalTracks.tr,
        enabled: false,
        onTap: () {},
      ),
    );
    return subtitleMenuItems;
  }

  for (final track in availableSubtitleTracks) {
    subtitleMenuItems.add(
      RpMenuItem(
        icon: currentSubtitleTrack?.id == track.id ? Icons.check : null,
        text: SubtitleController.subtitleTrackDisplayName(track),
        onTap: () => SubtitleController.to.selectSubtitleTrack(track),
      ),
    );
  }

  return subtitleMenuItems;
}

List<RpMenuItem> _buildSubtitleSyncMenu(bool supportsMpvSubtitleControls) {
  if (!supportsMpvSubtitleControls) {
    return [
      RpMenuItem(
        icon: null,
        text: LocaleKeys.subtitleTrackBackendRequired.tr,
        enabled: false,
        onTap: () {},
      ),
    ];
  }

  return [
    RpMenuItem(
      icon: Icons.fast_rewind,
      text: LocaleKeys.menuSubtitleSyncEarlier.tr,
      onTap: SubtitleController.to.showSubtitleEarlier,
    ),
    RpMenuItem(
      icon: Icons.fast_forward,
      text: LocaleKeys.menuSubtitleSyncLater.tr,
      onTap: SubtitleController.to.showSubtitleLater,
    ),
    RpMenuItem(
      icon: Icons.fast_rewind,
      text: LocaleKeys.menuSubtitleSyncEarlier5.tr,
      onTap: SubtitleController.to.showSubtitleEarlierByFiveSeconds,
    ),
    RpMenuItem(
      icon: Icons.fast_forward,
      text: LocaleKeys.menuSubtitleSyncLater5.tr,
      onTap: SubtitleController.to.showSubtitleLaterByFiveSeconds,
    ),
    RpMenuItem(
      icon: Icons.fast_rewind,
      text: LocaleKeys.menuSubtitleSyncEarlier50.tr,
      onTap: SubtitleController.to.showSubtitleEarlierByFiftySeconds,
    ),
    RpMenuItem(
      icon: Icons.fast_forward,
      text: LocaleKeys.menuSubtitleSyncLater50.tr,
      onTap: SubtitleController.to.showSubtitleLaterByFiftySeconds,
    ),
    RpMenuItem(
      icon: Icons.restart_alt,
      text: LocaleKeys.menuSubtitleSyncReset.tr,
      onTap: SubtitleController.to.resetSubtitleSync,
    ),
  ];
}

ContextMenu createContextMenu() {
  return ContextMenu(
    entries: convertToContextMenuEntries(defaultMenuData),
    boxDecoration: const BoxDecoration(
      color: RpColors.gray_800,
      borderRadius: BorderRadius.zero,
    ),
    padding: EdgeInsets.zero,
  );
}

List<ContextMenuEntry> convertToContextMenuEntries(List<RpMenuItem> items) {
  return items.map((item) {
    if (item.hasSubMenu) {
      return MenuItem.submenu(
        label: Text(item.text),
        icon: item.icon == null ? null : Icon(item.icon),
        items: convertToContextMenuEntries(item.subMenuItems!),
      );
    } else {
      return MenuItem(
        label: Text(item.text),
        icon: item.icon == null ? null : Icon(item.icon),
        enabled: item.enabled,
        value: item.text,
        onSelected: (_) => item.onTap?.call(),
      );
    }
  }).toList();
}
