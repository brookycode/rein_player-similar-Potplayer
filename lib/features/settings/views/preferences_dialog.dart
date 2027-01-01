import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/player_frame/views/navigator_settings_dialog.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/views/control_panel_modal.dart';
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
        _PreferencesSection.keyboard => _buildLinks([
            _PreferenceLink(
              LocaleKeys.menuKeyboardBindings.tr,
              Icons.keyboard,
              () => Get.dialog(const KeyboardBindingsModal()),
            ),
          ]),
        _PreferencesSection.playback => _buildLinks([
            _PreferenceLink(
              LocaleKeys.playbackSettingsTitle.tr,
              Icons.play_circle_outline,
              () => Get.dialog(const PlaybackSettingsModal()),
            ),
            _PreferenceLink(
              LocaleKeys.seekTitle.tr,
              Icons.fast_forward,
              () => SeekSettingsModal.show(context),
            ),
          ]),
        _PreferencesSection.subtitles => _buildLinks([
            _PreferenceLink(
              LocaleKeys.subtitleTitle.tr,
              Icons.subtitles,
              () => Get.dialog(const SubtitleSettingsModal()),
            ),
          ]),
        _PreferencesSection.video => _buildLinks([
            _PreferenceLink(
              LocaleKeys.frameSizePresetManager.tr,
              Icons.crop,
              () => Get.dialog(const FrameSizePresetManagerDialog()),
            ),
          ]),
        _PreferencesSection.audio => _buildLinks([
            _PreferenceLink(
              LocaleKeys.menuControlPanel.tr,
              Icons.tune,
              () => Get.dialog(const ControlPanelModal()),
            ),
          ]),
        _PreferencesSection.window => _buildLinks([
            if (Platform.isLinux)
              _PreferenceLink(
                LocaleKeys.menuWindowSize.tr,
                Icons.open_in_full,
                () => Get.dialog(const WindowSizeSettingsDialog()),
              ),
            _PreferenceLink(
              LocaleKeys.navigatorSettings.tr,
              Icons.folder_open,
              () => Get.dialog(const NavigatorSettingsDialog()),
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
            ],
          );
        },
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
}
