import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/aspect_ratio_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_controller.dart';
import 'package:rein_player/features/player_frame/views/navigator_settings_dialog.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/controller/linux_update_check_service.dart';
import 'package:rein_player/features/settings/controller/linux_mpris_controller.dart';
import 'package:rein_player/features/settings/controller/linux_global_shortcuts_controller.dart';
import 'package:rein_player/features/settings/controller/linux_tray_controller.dart';
import 'package:rein_player/features/settings/views/control_panel_modal.dart';
import 'package:rein_player/features/settings/views/aspect_ratio_settings_dialog.dart';
import 'package:rein_player/features/settings/views/frame_size_preset_manager_dialog.dart';
import 'package:rein_player/features/settings/views/keyboard_bindings_modal.dart';
import 'package:rein_player/features/settings/views/linux_disc_settings_dialog.dart';
import 'package:rein_player/features/settings/views/linux_dvb_dialog.dart';
import 'package:rein_player/features/settings/views/linux_media_input_dialog.dart';
import 'package:rein_player/features/settings/views/misc_preset_manager_dialog.dart';
import 'package:rein_player/features/settings/views/playback_settings_modal.dart';
import 'package:rein_player/features/settings/views/screen_capture_settings_modal.dart';
import 'package:rein_player/features/settings/views/seek_settings_modal.dart';
import 'package:rein_player/features/settings/views/subtitle_settings_modal.dart';
import 'package:rein_player/features/settings/views/window_size_settings_dialog.dart';
import 'package:rein_player/features/settings/views/video_crop_margins_dialog.dart';
import 'package:rein_player/features/settings/views/video_effects_settings_dialog.dart';
import 'package:rein_player/features/settings/views/video_frame_sequence_settings_dialog.dart';
import 'package:rein_player/features/settings/views/video_pan_scan_dialog.dart';
import 'package:rein_player/features/settings/views/video_resize_settings_dialog.dart';
import 'package:rein_player/features/settings/views/video_sdr_luminance_dialog.dart';
import 'package:rein_player/features/settings/views/video_thumbnail_settings_dialog.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/app_languages.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _PreferencesSection {
  general,
  keyboard,
  playback,
  subtitles,
  video,
  audio,
  window,
  locations,
  devices,
  advanced,
}

class PreferencesDialog extends StatefulWidget {
  const PreferencesDialog({super.key});

  @override
  State<PreferencesDialog> createState() => _PreferencesDialogState();
}

class _PreferencesDialogState extends State<PreferencesDialog> {
  _PreferencesSection _section = _PreferencesSection.general;

  List<_PreferencesSection> get _sections => [
        _PreferencesSection.general,
        _PreferencesSection.keyboard,
        _PreferencesSection.playback,
        _PreferencesSection.subtitles,
        if (Platform.isLinux) _PreferencesSection.video,
        _PreferencesSection.audio,
        _PreferencesSection.window,
        if (Platform.isLinux) _PreferencesSection.locations,
        if (Platform.isLinux) _PreferencesSection.devices,
        if (Platform.isLinux) _PreferencesSection.advanced,
      ];

  String _sectionName(_PreferencesSection section) => switch (section) {
        _PreferencesSection.general => LocaleKeys.preferencesGeneral.tr,
        _PreferencesSection.keyboard => LocaleKeys.preferencesKeyboard.tr,
        _PreferencesSection.playback => LocaleKeys.preferencesPlayback.tr,
        _PreferencesSection.subtitles => LocaleKeys.preferencesSubtitles.tr,
        _PreferencesSection.video => LocaleKeys.preferencesVideo.tr,
        _PreferencesSection.audio => LocaleKeys.preferencesAudio.tr,
        _PreferencesSection.window => LocaleKeys.preferencesWindow.tr,
        _PreferencesSection.locations => LocaleKeys.preferencesLocations.tr,
        _PreferencesSection.devices => LocaleKeys.preferencesDevices.tr,
        _PreferencesSection.advanced => LocaleKeys.preferencesAdvanced.tr,
      };

  IconData _sectionIcon(_PreferencesSection section) => switch (section) {
        _PreferencesSection.general => Icons.tune,
        _PreferencesSection.keyboard => Icons.keyboard,
        _PreferencesSection.playback => Icons.play_arrow,
        _PreferencesSection.subtitles => Icons.subtitles,
        _PreferencesSection.video => Icons.video_settings,
        _PreferencesSection.audio => Icons.volume_up,
        _PreferencesSection.window => Icons.web_asset,
        _PreferencesSection.locations => Icons.folder_outlined,
        _PreferencesSection.devices => Icons.devices,
        _PreferencesSection.advanced => Icons.settings_suggest,
      };

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: Colors.grey.shade900,
      child: SizedBox(
        width: (mediaSize.width * 0.82).clamp(320.0, 980.0),
        height: (mediaSize.height * 0.78).clamp(320.0, 700.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.menuPreferences.tr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: RpColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.close.tr,
                    onPressed: Get.back,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 200,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [
                        for (final section in _sections)
                          ListTile(
                            dense: true,
                            selected: section == _section,
                            leading: Icon(_sectionIcon(section), size: 20),
                            title: Text(_sectionName(section)),
                            onTap: () => setState(() => _section = section),
                          ),
                      ],
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildSection(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context) => switch (_section) {
        _PreferencesSection.general => _buildGeneralSettings(),
        _PreferencesSection.keyboard => _buildKeyboardSettings(),
        _PreferencesSection.playback => _buildPlaybackSettings(context),
        _PreferencesSection.subtitles => _buildLinks([
            _PreferenceLink(
              LocaleKeys.subtitleTitle.tr,
              Icons.subtitles,
              () => Get.dialog(const SubtitleSettingsModal()),
            ),
          ]),
        _PreferencesSection.video => _buildVideoSettings(),
        _PreferencesSection.audio => _buildLinks([
            _PreferenceLink(
              LocaleKeys.menuControlPanel.tr,
              Icons.tune,
              () => Get.dialog(
                const ControlPanelModal(
                  initialTab: ControlPanelInitialTab.audio,
                ),
              ),
            ),
          ]),
        _PreferencesSection.window => _buildLinks([
            if (Platform.isLinux)
              _PreferenceLink(
                LocaleKeys.menuWindowSize.tr,
                Icons.open_in_full,
                () => Get.dialog(const WindowSizeSettingsDialog()),
              ),
          ]),
        _PreferencesSection.locations => _buildLinks([
            _PreferenceLink(
              LocaleKeys.navigatorSettings.tr,
              Icons.folder_open,
              () => Get.dialog(const NavigatorSettingsDialog()),
            ),
            _PreferenceLink(
              LocaleKeys.subtitleTitle.tr,
              Icons.subtitles,
              () => Get.dialog(const SubtitleSettingsModal()),
            ),
            _PreferenceLink(
              LocaleKeys.menuScreenCaptureSettings.tr,
              Icons.screenshot_monitor,
              () => Get.dialog(const ScreenCaptureSettingsModal()),
            ),
          ]),
        _PreferencesSection.devices => _buildLinks([
            _PreferenceLink(
              LocaleKeys.linuxDeviceSettings.tr,
              Icons.video_settings,
              () => LinuxMediaInputDialog.showDeviceSettings(context),
            ),
            _PreferenceLink(
              LocaleKeys.menuOpenDigitalTv.tr,
              Icons.live_tv,
              () => LinuxDvbDialog.show(context),
            ),
            _PreferenceLink(
              LocaleKeys.linuxDiscSettings.tr,
              Icons.album,
              () => LinuxDiscSettingsDialog.show(context),
            ),
          ]),
        _PreferencesSection.advanced => _buildLinks([
            _PreferenceLink(
              LocaleKeys.miscPresetManager.tr,
              Icons.rule,
              () => Get.dialog(const MiscPresetManagerDialog()),
            ),
            _PreferenceLink(
              LocaleKeys.menuScreenCaptureSettings.tr,
              Icons.screenshot_monitor,
              () => Get.dialog(const ScreenCaptureSettingsModal()),
            ),
          ]),
      };

  Widget _buildVideoSettings() => GetBuilder<SettingsController>(
        builder: (controller) {
          final settings = controller.settings;
          final mpv = settings.playbackBackend == PlaybackBackendKind.mpv;
          return _buildLinks([
            _PreferenceLink(
              LocaleKeys.menuControlPanel.tr,
              Icons.tune,
              () => Get.dialog(
                const ControlPanelModal(
                  initialTab: ControlPanelInitialTab.video,
                ),
              ),
            ),
            if (mpv)
              _PreferenceLink(
                LocaleKeys.aspectRatioSettings.tr,
                Icons.aspect_ratio,
                () => Get.dialog(
                  AspectRatioSettingsDialog(
                    configuration: AspectRatioController.to.configuration.value,
                  ),
                ),
              ),
            _PreferenceLink(
              LocaleKeys.menuVideoResizeSettingsTitle.tr,
              Icons.photo_size_select_large,
              _editVideoResize,
            ),
            _PreferenceLink(
              LocaleKeys.menuVideoCropMargins.tr,
              Icons.crop,
              _editVideoCropMargins,
            ),
            if (mpv)
              _PreferenceLink(
                LocaleKeys.menuVideoPanScan.tr,
                Icons.zoom_in,
                _editVideoPanScan,
              ),
            if (mpv)
              _PreferenceLink(
                LocaleKeys.menuMpvEffectStackTitle.tr,
                Icons.auto_fix_high,
                _editMpvVideoEffects,
              ),
            if (mpv)
              _PreferenceLink(
                LocaleKeys.menuSdrLuminance.tr,
                Icons.brightness_6,
                _editVideoSdrLuminance,
              ),
            _PreferenceLink(
              LocaleKeys.frameSizePresetManager.tr,
              Icons.crop,
              () => Get.dialog(const FrameSizePresetManagerDialog()),
            ),
            _PreferenceLink(
              LocaleKeys.menuVideoFrameSequenceSettings.tr,
              Icons.video_library_outlined,
              () => Get.dialog(const VideoFrameSequenceSettingsDialog()),
            ),
            _PreferenceLink(
              LocaleKeys.menuVideoThumbnailSettings.tr,
              Icons.grid_view,
              () => Get.dialog(const VideoThumbnailSettingsDialog()),
            ),
          ]);
        },
      );

  Future<void> _editVideoResize() async {
    final settings = SettingsController.to.settings;
    final target = await Get.dialog<VideoResizeTargetValues>(
      VideoResizeSettingsDialog(
        width: settings.videoResizeWidth,
        height: settings.videoResizeHeight,
      ),
    );
    if (target == null) return;
    await VideoProcessingController.to.updateVideoResize(
      width: target.width,
      height: target.height,
    );
  }

  Future<void> _editVideoCropMargins() async {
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
    await VideoProcessingController.to.updateVideoTransform(
      cropLeft: margins.left,
      cropRight: margins.right,
      cropTop: margins.top,
      cropBottom: margins.bottom,
    );
  }

  Future<void> _editVideoPanScan() async {
    final video = VideoProcessingController.to;
    final values = await Get.dialog<VideoPanScanValues>(
      VideoPanScanDialog(
        zoom: video.videoPanScanZoom.value,
        panX: video.videoPanScanX.value,
        panY: video.videoPanScanY.value,
      ),
    );
    if (values == null) return;
    await video.updateMpvVideoPanScan(
      zoom: values.zoom,
      panX: values.panX,
      panY: values.panY,
    );
  }

  Future<void> _editMpvVideoEffects() async {
    final video = VideoProcessingController.to;
    final result = await Get.dialog<VideoEffectsDialogResult>(
      VideoEffectsSettingsDialog(
        effects: video.mpvVideoEffectStack.toList(),
        strengthPercent: video.mpvVideoEffectStrengthPercent.value,
      ),
    );
    if (result == null) return;
    await video.updateMpvVideoProcessing(
      effectStack: result.effects,
      effectStrengthPercent: result.strengthPercent,
    );
  }

  Future<void> _editVideoSdrLuminance() async {
    final video = VideoProcessingController.to;
    final luminance = await Get.dialog<int>(
      VideoSdrLuminanceDialog(
        luminanceNits: video.videoSdrLuminanceNits.value,
      ),
    );
    if (luminance == null) return;
    await video.updateMpvVideoProcessing(sdrLuminanceNits: luminance);
  }

  Widget _buildGeneralSettings() => GetBuilder<SettingsController>(
        builder: (controller) {
          final settings = controller.settings;
          return ListView(
            children: [
              _dropdown<AppLanguage>(
                label: LocaleKeys.menuLanguage.tr,
                value: settings.language,
                values: AppLanguage.values,
                name: (language) => language.displayName,
                onChanged: (value) async {
                  if (value != null) await controller.updateLanguage(value);
                },
              ),
              _dropdown<AppThemePreference>(
                label: LocaleKeys.preferencesTheme.tr,
                value: settings.appThemePreference,
                values: AppThemePreference.values,
                name: (preference) => switch (preference) {
                  AppThemePreference.dark => LocaleKeys.preferencesThemeDark.tr,
                  AppThemePreference.light =>
                    LocaleKeys.preferencesThemeLight.tr,
                  AppThemePreference.system =>
                    LocaleKeys.preferencesThemeSystem.tr,
                },
                onChanged: (value) async {
                  if (value != null) {
                    await controller.updateAppThemePreference(value);
                  }
                },
              ),
              _dropdown<DoubleClickAction>(
                label: LocaleKeys.menuDoubleClickAction.tr,
                value: settings.doubleClickAction,
                values: DoubleClickAction.values,
                name: (action) => switch (action) {
                  DoubleClickAction.toggleWindowSize =>
                    LocaleKeys.menuMaximizeMinimizeWindow.tr,
                  DoubleClickAction.playPause =>
                    LocaleKeys.menuPlayPauseVideo.tr,
                },
                onChanged: (value) async {
                  if (value != null) {
                    await controller.updateDoubleClickAction(value);
                  }
                },
              ),
              if (Platform.isLinux)
                _dropdown<MouseClickAction>(
                  label: LocaleKeys.preferencesMouseClickAction.tr,
                  value: settings.mouseClickAction,
                  values: MouseClickAction.values,
                  name: (action) => switch (action) {
                    MouseClickAction.doNothing =>
                      LocaleKeys.preferencesMouseDoNothing.tr,
                    MouseClickAction.switchToPlayer =>
                      LocaleKeys.preferencesMouseSwitchToPlayer.tr,
                    MouseClickAction.toggleWindowSize =>
                      LocaleKeys.menuMaximizeMinimizeWindow.tr,
                    MouseClickAction.playPause =>
                      LocaleKeys.menuPlayPauseVideo.tr,
                  },
                  onChanged: (value) async {
                    if (value != null) {
                      await controller.updateMouseActions(clickAction: value);
                    }
                  },
                ),
              if (Platform.isLinux)
                _dropdown<MouseWheelAction>(
                  label: LocaleKeys.preferencesMouseWheelAction.tr,
                  value: settings.mouseWheelAction,
                  values: MouseWheelAction.values,
                  name: (action) => switch (action) {
                    MouseWheelAction.volume =>
                      LocaleKeys.preferencesMouseWheelVolume.tr,
                    MouseWheelAction.seek =>
                      LocaleKeys.preferencesMouseWheelSeek.tr,
                  },
                  onChanged: (value) async {
                    if (value != null) {
                      await controller.updateMouseActions(wheelAction: value);
                    }
                  },
                ),
              _dropdown<DefaultOpenAction>(
                label: LocaleKeys.menuDefaultOpenAction.tr,
                value: settings.defaultOpenAction,
                values: DefaultOpenAction.values,
                name: (action) => switch (action) {
                  DefaultOpenAction.files => LocaleKeys.menuDefaultOpenFiles.tr,
                  DefaultOpenAction.url => LocaleKeys.menuDefaultOpenUrl.tr,
                  DefaultOpenAction.folder =>
                    LocaleKeys.menuDefaultOpenFolder.tr,
                  DefaultOpenAction.navigator =>
                    LocaleKeys.menuDefaultOpenNavigator.tr,
                },
                onChanged: (value) async {
                  if (value != null) {
                    await controller.updateDefaultOpenAction(value);
                  }
                },
              ),
              _dropdown<PlaybackBackendKind>(
                label: LocaleKeys.menuPlaybackBackend.tr,
                value: settings.playbackBackend,
                values: PlaybackBackendKind.values,
                name: (backend) => switch (backend) {
                  PlaybackBackendKind.mpv => 'mpv',
                  PlaybackBackendKind.gstreamer => 'GStreamer',
                  PlaybackBackendKind.vlc => 'VLC',
                },
                onChanged: (value) async {
                  if (value == null || value == settings.playbackBackend) {
                    return;
                  }
                  await ControlsController.to.stop();
                  await controller.updatePlaybackBackend(value);
                  await NativePlaybackBackendController.to.setBackend(
                    value,
                    videoSink: settings.gstreamerVideoSink,
                  );
                },
              ),
              if (Platform.isLinux)
                _dropdown<StayOnTopMode>(
                  label: LocaleKeys.menuStayOnTop.tr,
                  value: settings.stayOnTopMode,
                  values: StayOnTopMode.values,
                  name: (mode) => switch (mode) {
                    StayOnTopMode.never => LocaleKeys.menuStayOnTopNever.tr,
                    StayOnTopMode.whenMediaOpen =>
                      LocaleKeys.menuStayOnTopWhenMediaOpen.tr,
                    StayOnTopMode.always => LocaleKeys.menuStayOnTopAlways.tr,
                    StayOnTopMode.whilePlaying =>
                      LocaleKeys.menuStayOnTopWhilePlaying.tr,
                  },
                  onChanged: (value) async {
                    if (value != null) {
                      try {
                        await WindowActionsController.to
                            .setStayOnTopMode(value);
                      } on Exception catch (error) {
                        RpSnackbar.error(
                          message:
                              LocaleKeys.menuStayOnTopUpdateFailed.trParams({
                            'error': error.toString(),
                          }),
                        );
                      }
                    }
                  },
                ),
              if (Platform.isLinux) ...[
                _switchTile(
                  title: LocaleKeys.preferencesTrayIcon.tr,
                  subtitle: LocaleKeys.preferencesTrayIconHelp.tr,
                  value: settings.trayIconEnabled,
                  onChanged: (value) async {
                    await controller.updateWindowPlaybackPreferences(
                      trayIconEnabled: value,
                    );
                    try {
                      await LinuxTrayController.to.setEnabled(value);
                    } on Exception catch (error) {
                      await controller.updateWindowPlaybackPreferences(
                        trayIconEnabled: false,
                      );
                      RpSnackbar.error(
                        message: LocaleKeys.preferencesTrayFailed.trParams({
                          'error': error.toString(),
                        }),
                      );
                    }
                  },
                ),
                _switchTile(
                  title: LocaleKeys.preferencesSystemMediaControls.tr,
                  subtitle: LocaleKeys.preferencesSystemMediaControlsHelp.tr,
                  value: settings.systemMediaControlsEnabled,
                  onChanged: (value) async {
                    await controller.updateWindowPlaybackPreferences(
                      systemMediaControlsEnabled: value,
                    );
                    try {
                      await LinuxMprisController.to.setEnabled(value);
                    } on Exception catch (error) {
                      await controller.updateWindowPlaybackPreferences(
                        systemMediaControlsEnabled: false,
                      );
                      RpSnackbar.error(
                        message: LocaleKeys.preferencesSystemMediaFailed
                            .trParams({'error': error.toString()}),
                      );
                    }
                  },
                ),
                _switchTile(
                  title: LocaleKeys.preferencesCheckUpdatesAtStartup.tr,
                  value: settings.checkUpdatesAtStartup,
                  onChanged: (value) =>
                      controller.updateWindowPlaybackPreferences(
                    checkUpdatesAtStartup: value,
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final result =
                            await LinuxUpdateCheckService.instance.check(
                          force: true,
                        );
                        await LinuxUpdateCheckService.instance
                            .showResult(result);
                      } on Exception catch (error) {
                        RpSnackbar.error(
                          message:
                              LocaleKeys.preferencesUpdateCheckFailed.trParams({
                            'error': error.toString(),
                          }),
                        );
                      }
                    },
                    icon: const Icon(Icons.system_update_alt),
                    label: Text(LocaleKeys.preferencesCheckUpdatesNow.tr),
                  ),
                ),
                _switchTile(
                  title: LocaleKeys.preferencesPlayLastLocalMedia.tr,
                  subtitle: LocaleKeys.preferencesPlayLastLocalMediaHelp.tr,
                  value: settings.playLastLocalMediaAtStartup,
                  onChanged: (value) =>
                      controller.updateWindowPlaybackPreferences(
                    playLastLocalMediaAtStartup: value,
                  ),
                ),
                _switchTile(
                  title: LocaleKeys.preferencesPauseOnMinimize.tr,
                  value: settings.pauseOnWindowMinimize,
                  onChanged: (value) =>
                      controller.updateWindowPlaybackPreferences(
                    pauseOnWindowMinimize: value,
                  ),
                ),
                _switchTile(
                  title: LocaleKeys.preferencesRestoreLastWindowState.tr,
                  subtitle: LocaleKeys.preferencesRestoreLastWindowStateHelp.tr,
                  value: settings.restoreLastWindowState,
                  onChanged: (value) async {
                    await controller.updateWindowPlaybackPreferences(
                      restoreLastWindowState: value,
                    );
                    if (!value) return;
                    try {
                      await WindowController.to.persistCurrentWindowState();
                    } on Exception catch (error) {
                      await controller.updateWindowPlaybackPreferences(
                        restoreLastWindowState: false,
                      );
                      RpSnackbar.error(
                        message: LocaleKeys.preferencesWindowStateSaveFailed
                            .trParams({'error': error.toString()}),
                      );
                    }
                  },
                ),
                _switchTile(
                  title: LocaleKeys.preferencesPauseOnFocusLost.tr,
                  value: settings.pauseOnWindowFocusLost,
                  onChanged: (value) =>
                      controller.updateWindowPlaybackPreferences(
                    pauseOnWindowFocusLost: value,
                  ),
                ),
                _switchTile(
                  title: LocaleKeys.preferencesTouchGestures.tr,
                  subtitle: LocaleKeys.preferencesTouchGesturesHelp.tr,
                  value: settings.touchGesturesEnabled,
                  onChanged: (value) =>
                      controller.updateTouchGesturePreferences(
                    enabled: value,
                  ),
                ),
                if (settings.touchGesturesEnabled)
                  _switchTile(
                    title: LocaleKeys.preferencesTouchGesturesDuringPlayback.tr,
                    value: settings.touchGesturesOnlyDuringPlayback,
                    onChanged: (value) =>
                        controller.updateTouchGesturePreferences(
                      onlyDuringPlayback: value,
                    ),
                  ),
              ],
            ],
          );
        },
      );

  Widget _buildPlaybackSettings(BuildContext context) =>
      GetBuilder<SettingsController>(
        builder: (controller) => ListView(
          children: [
            if (Platform.isLinux)
              _switchTile(
                title: LocaleKeys.preferencesPreventScreenSaver.tr,
                subtitle: LocaleKeys.preferencesPreventScreenSaverHelp.tr,
                value: controller.settings.preventScreenSaverDuringPlayback,
                onChanged: (value) async {
                  await controller
                      .updatePreventScreenSaverDuringPlayback(value);
                  await VideoAndControlController.to
                      .syncScreenSaverInhibition();
                },
              ),
            _PreferenceLink(
              LocaleKeys.playbackSettingsTitle.tr,
              Icons.play_circle_outline,
              () => Get.dialog(const PlaybackSettingsModal()),
            ).build(),
            _PreferenceLink(
              LocaleKeys.seekTitle.tr,
              Icons.fast_forward,
              () => SeekSettingsModal.show(context),
            ).build(),
          ],
        ),
      );

  Widget _buildKeyboardSettings() => GetBuilder<SettingsController>(
        builder: (controller) => ListView(
          children: [
            if (Platform.isLinux)
              _switchTile(
                title: LocaleKeys.preferencesGlobalMediaShortcuts.tr,
                subtitle: LocaleKeys.preferencesGlobalMediaShortcutsHelp.tr,
                value: controller.settings.globalMediaShortcutsEnabled,
                onChanged: (value) async {
                  await controller.updateWindowPlaybackPreferences(
                    globalMediaShortcutsEnabled: value,
                  );
                  try {
                    await LinuxGlobalShortcutsController.to.setEnabled(value);
                  } on Exception catch (error) {
                    await controller.updateWindowPlaybackPreferences(
                      globalMediaShortcutsEnabled: false,
                    );
                    RpSnackbar.error(
                      message: LocaleKeys.preferencesGlobalShortcutsFailed
                          .trParams({'error': error.toString()}),
                    );
                  }
                },
              ),
            _PreferenceLink(
              LocaleKeys.menuKeyboardBindings.tr,
              Icons.keyboard,
              () => Get.dialog(const KeyboardBindingsModal()),
            ).build(),
          ],
        ),
      );

  Widget _switchTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        value: value,
        onChanged: onChanged,
      );

  Widget _dropdown<T>({
    required String label,
    required T value,
    required List<T> values,
    required String Function(T) name,
    required ValueChanged<T?> onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final item in values)
              DropdownMenuItem<T>(
                value: item,
                child: Text(name(item), overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
        ),
      );

  Widget _buildLinks(List<_PreferenceLink> links) => ListView(
        children: [
          for (final link in links)
            Card(
              color: RpColors.black_600,
              child: ListTile(
                leading: Icon(link.icon, color: RpColors.accent),
                title: Text(link.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: link.onTap,
              ),
            ),
        ],
      );
}

class _PreferenceLink {
  const _PreferenceLink(this.title, this.icon, this.onTap);

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  Widget build() => Card(
        color: RpColors.black_600,
        child: ListTile(
          leading: Icon(icon, color: RpColors.accent),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
