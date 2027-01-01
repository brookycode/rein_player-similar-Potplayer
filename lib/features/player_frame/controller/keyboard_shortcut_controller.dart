import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_dialog.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/audio_equalizer_controller.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/open_action_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/frame_size_controller.dart';
import 'package:rein_player/features/playback/controller/aspect_ratio_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_size_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/player_frame/controller/navigation_context_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/player_frame/views/navigator_dialog.dart';
import 'package:rein_player/features/player_frame/views/subtitle_navigator_dialog.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_sort.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';
import 'package:rein_player/features/settings/views/about_dialog.dart';
import 'package:rein_player/features/settings/views/control_panel_modal.dart';
import 'package:rein_player/features/settings/views/keyboard_bindings_modal.dart';
import 'package:rein_player/features/settings/views/open_url_dialog.dart';
import 'package:rein_player/features/settings/views/playback_system_info_dialog.dart';
import 'package:rein_player/features/settings/views/preferences_dialog.dart';
import 'package:rein_player/features/settings/views/playback_jump_time_dialog.dart';
import 'package:rein_player/features/settings/views/screen_capture_settings_modal.dart';
import 'package:rein_player/features/settings/views/linux_media_input_dialog.dart';
import 'package:rein_player/features/settings/views/linux_dvb_dialog.dart';
import 'package:rein_player/features/tools/controller/tools_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/linux_system_volume.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

bool matchesFullscreenStretchShortcut({
  required LogicalKeyboardKey pressedKey,
  required LogicalKeyboardKey? configuredKey,
  required bool controlPressed,
  required bool altPressed,
  required bool shiftPressed,
  required bool textInputFocused,
}) =>
    !textInputFocused &&
    controlPressed &&
    !altPressed &&
    !shiftPressed &&
    pressedKey == configuredKey;

class KeyboardController extends GetxController {
  static KeyboardController get to => Get.find();

  void handleKey(KeyEvent event) async {
    if (event is KeyDownEvent) {
      // Check if shortcuts are enabled
      if (!KeyboardPreferencesController.to.shortcutsEnabled.value) {
        return; // Skip all shortcut processing
      }

      final isShiftPressed = HardwareKeyboard.instance.isShiftPressed;
      final isCtrlPressed = HardwareKeyboard.instance.isControlPressed;
      final isAltPressed = HardwareKeyboard.instance.isAltPressed;
      final currentKey = event.logicalKey;

      final keyPrefs = KeyboardPreferencesController.to;
      final keyBindings = keyPrefs.keyBindings;
      final isTextInputFocused =
          FocusManager.instance.primaryFocus?.context?.widget is EditableText;

      if (!isTextInputFocused &&
          isCtrlPressed &&
          isAltPressed &&
          isShiftPressed &&
          currentKey == keyBindings['increase_system_volume']) {
        if (!Platform.isLinux) {
          RpSnackbar.warning(
            message: LocaleKeys.kbdSystemVolumeLinuxOnly.tr,
          );
          return;
        }
        try {
          await LinuxSystemVolume().increasePercent(5);
        } on ProcessException {
          RpSnackbar.warning(
            message: LocaleKeys.controlPanelSystemVolumeUnavailable.tr,
          );
        } on StateError catch (error) {
          RpSnackbar.error(message: error.message);
        } on FormatException catch (error) {
          RpSnackbar.error(message: error.message);
        }
        return;
      }

      if (matchesFullscreenStretchShortcut(
        pressedKey: currentKey,
        configuredKey: keyBindings['toggle_fullscreen_stretch'],
        controlPressed: isCtrlPressed,
        altPressed: isAltPressed,
        shiftPressed: isShiftPressed,
        textInputFocused: isTextInputFocused,
      )) {
        await WindowActionsController.to.toggleFullscreenStretch();
        return;
      }

      if (!isTextInputFocused && !isAltPressed && !isShiftPressed) {
        if (!isCtrlPressed && currentKey == keyBindings['close_playback']) {
          await ControlsController.to.stop();
          return;
        }
        if (!isCtrlPressed && currentKey == keyBindings['open_preferences']) {
          if (Get.isDialogOpen != true) {
            Get.dialog(const PreferencesDialog());
          }
          return;
        }
        if (!isCtrlPressed &&
            currentKey == keyBindings['toggle_playlist_window']) {
          _togglePlaylistWindow();
          return;
        }
        if (!isCtrlPressed && currentKey == keyBindings['open_about']) {
          if (Get.isDialogOpen != true) Get.dialog(const RpAboutDialog());
          return;
        }
        if (isCtrlPressed &&
            currentKey == keyBindings['open_playback_system_info']) {
          if (Get.isDialogOpen != true) {
            Get.dialog(const PlaybackSystemInfoDialog());
          }
          return;
        }
      }

      if (currentKey == LogicalKeyboardKey.f3 &&
          !isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed) {
        if (Get.isDialogOpen != true) {
          Get.dialog(NavigatorDialog.fromSettings());
        }
        return;
      }

      if (!isTextInputFocused &&
          currentKey == keyBindings['open_menu_navigator'] &&
          isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed) {
        if (Get.isDialogOpen != true) {
          Get.dialog(NavigatorDialog.fromSettings(openMenu: true));
        }
        return;
      }

      if (!isTextInputFocused &&
          currentKey == keyBindings['open_subtitle_navigator'] &&
          isCtrlPressed &&
          !isAltPressed &&
          isShiftPressed) {
        if (Get.isDialogOpen != true) {
          Get.dialog(const SubtitleNavigatorDialog());
        }
        return;
      }

      if (currentKey == keyBindings['open_control_panel'] &&
          !isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed) {
        if (Get.isDialogOpen != true) {
          Get.dialog(const ControlPanelModal());
        }
        return;
      }

      if (!isTextInputFocused &&
          currentKey == keyBindings['toggle_audio_equalizer'] &&
          isShiftPressed &&
          !isCtrlPressed &&
          !isAltPressed) {
        final equalizer = Get.isRegistered<AudioEqualizerController>()
            ? AudioEqualizerController.to
            : Get.put(AudioEqualizerController());
        await equalizer.setEnabled(!equalizer.enabled.value);
        return;
      }

      if (!isTextInputFocused &&
          isCtrlPressed &&
          isAltPressed &&
          !isShiftPressed) {
        if (currentKey == keyBindings['select_capture_area1']) {
          await ToolsController.to.selectCaptureArea(1);
          return;
        }
        if (currentKey == keyBindings['select_capture_area2']) {
          await ToolsController.to.selectCaptureArea(2);
          return;
        }
        if (currentKey == keyBindings['capture_pip_area1']) {
          await ToolsController.to.setCapturePipPrimaryArea(1);
          return;
        }
        if (currentKey == keyBindings['capture_pip_area2']) {
          await ToolsController.to.setCapturePipPrimaryArea(2);
          return;
        }
        if (currentKey == keyBindings['cycle_video_bottom_margin']) {
          await VideoProcessingController.to.cycleVideoBottomMargin();
          return;
        }
      }
      if (!isTextInputFocused &&
          isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed &&
          currentKey == keyBindings['toggle_video_deinterlace']) {
        await VideoProcessingController.to.toggleDeinterlacing();
        return;
      }
      if (!isTextInputFocused &&
          !isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed &&
          currentKey == keyBindings['open_browser_window']) {
        final context = Get.context;
        if (context != null) ToolsController.to.openBrowserWindow(context);
        return;
      }
      if (!isTextInputFocused &&
          !isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed &&
          currentKey == keyBindings['default_open_action']) {
        await OpenActionController.executeDefaultOpenAction();
        return;
      }
      if (!isTextInputFocused &&
          !isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed &&
          currentKey == keyBindings['jump_to_time']) {
        await PlaybackJumpTimeDialog.show();
        return;
      }
      if (!isTextInputFocused) {
        if (isAltPressed &&
            !isCtrlPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['add_current_item_to_favorites']) {
          await AlbumController.to.addCurrentItemToFavorites();
          return;
        }
        if (isCtrlPressed &&
            !isAltPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['add_current_folder_to_favorites']) {
          await AlbumController.to.addCurrentFolderToFavorites();
          return;
        }
        if (isCtrlPressed &&
            isAltPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_screen_capture_settings']) {
          Get.dialog(const ScreenCaptureSettingsModal());
          return;
        }
        if (isCtrlPressed &&
            !isShiftPressed &&
            !isAltPressed &&
            currentKey == keyBindings['open_file']) {
          ControlsController.to.open();
          return;
        }
        if (isCtrlPressed &&
            !isShiftPressed &&
            !isAltPressed &&
            currentKey == keyBindings['open_url']) {
          final context = Get.context;
          if (context != null) OpenUrlDialog.show(context);
          return;
        }
        if (!isCtrlPressed &&
            !isAltPressed &&
            currentKey == keyBindings['open_folder']) {
          ControlsController.to.openFolder();
          return;
        }
        if (isAltPressed &&
            !isCtrlPressed &&
            currentKey == keyBindings['open_remote']) {
          PlaylistController.to.showAddRemoteNavigatorModal();
          return;
        }
        if (isAltPressed && !isCtrlPressed && !isShiftPressed) {
          if (currentKey == keyBindings['toggle_subtitle_bold']) {
            final styling = SubtitleStylingController.to;
            await styling.updateBold(!styling.settings.value.isBold);
            return;
          }
          if (currentKey == keyBindings['increase_subtitle_size']) {
            await SubtitleStylingController.to.increaseFontSize();
            return;
          }
          if (currentKey == keyBindings['decrease_subtitle_size']) {
            await SubtitleStylingController.to.decreaseFontSize();
            return;
          }
        }
        if (isCtrlPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_clipboard']) {
          ControlsController.to.openFromClipboard();
          return;
        }
        if (isCtrlPressed &&
            !isAltPressed &&
            currentKey == keyBindings['reopen_current_item']) {
          ControlsController.to.reopenCurrentItem();
          return;
        }
        if (isAltPressed &&
            !isCtrlPressed &&
            currentKey == keyBindings['load_subtitle']) {
          SubtitleController.to.loadSubtitle();
          return;
        }
        if (isAltPressed &&
            !isCtrlPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['cycle_subtitle_track']) {
          await SubtitleController.to.cycleSubtitleTrack();
          return;
        }
        if (isCtrlPressed &&
            isAltPressed &&
            currentKey == keyBindings['reload_subtitle']) {
          SubtitleController.to.reloadSubtitle();
          return;
        }
        if (isCtrlPressed &&
            !isAltPressed &&
            currentKey == keyBindings['open_screen_capture']) {
          ToolsController.to.captureFullScreen();
          return;
        }
        if (isCtrlPressed &&
            !isAltPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_video_device']) {
          final context = Get.context;
          if (context != null) {
            LinuxMediaInputDialog.showVideoDevices(context, analogTuner: false);
          }
          return;
        }
        if (isCtrlPressed &&
            !isAltPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_analog_tv']) {
          final context = Get.context;
          if (context != null) {
            LinuxMediaInputDialog.showVideoDevices(context, analogTuner: true);
          }
          return;
        }
        if (isCtrlPressed &&
            !isAltPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_dvb']) {
          final context = Get.context;
          if (context != null) {
            LinuxDvbDialog.show(context);
          }
          return;
        }
        if (Platform.isLinux &&
            isAltPressed &&
            !isCtrlPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_device_settings']) {
          final context = Get.context;
          if (context != null) {
            LinuxMediaInputDialog.showDeviceSettings(context);
          }
          return;
        }
        if (isCtrlPressed &&
            isAltPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['open_bluray']) {
          final context = Get.context;
          if (context != null) {
            LinuxMediaInputDialog.showOpticalDisc(context, bluRay: true);
          }
          return;
        }
      }

      // Get action context early for context-aware checks
      final actionContext = NavigationContextController.to.currentContext.value;

      if (Platform.isLinux &&
          !isTextInputFocused &&
          actionContext == ActionContext.player &&
          Get.isRegistered<WindowSizeController>()) {
        final windowSize = WindowSizeController.to;
        if (isAltPressed && !isCtrlPressed && !isShiftPressed) {
          for (var index = 0; index < 4; index++) {
            if (currentKey == keyBindings['window_size_desktop_${index + 1}']) {
              await windowSize.resizeToDesktopPercent(
                windowSize.desktopSizePercentages[index],
              );
              return;
            }
          }
        }
        if (isAltPressed && isCtrlPressed && !isShiftPressed) {
          final actions = <String, Future<void> Function()>{
            'window_size_increase': () =>
                windowSize.resizeByStep(increase: true),
            'window_size_decrease': () =>
                windowSize.resizeByStep(increase: false),
            'window_size_move_left': () =>
                windowSize.moveByDesktopFraction(dx: -0.05, dy: 0),
            'window_size_move_right': () =>
                windowSize.moveByDesktopFraction(dx: 0.05, dy: 0),
            'window_size_move_up': () =>
                windowSize.moveByDesktopFraction(dx: 0, dy: -0.05),
            'window_size_move_down': () =>
                windowSize.moveByDesktopFraction(dx: 0, dy: 0.05),
            'window_size_place_center': () =>
                windowSize.placeWindow(WindowPlacement.center),
            'window_size_place_top_left': () =>
                windowSize.placeWindow(WindowPlacement.topLeft),
            'window_size_place_top_right': () =>
                windowSize.placeWindow(WindowPlacement.topRight),
            'window_size_place_bottom_left': () =>
                windowSize.placeWindow(WindowPlacement.bottomLeft),
            'window_size_place_bottom_right': () =>
                windowSize.placeWindow(WindowPlacement.bottomRight),
          };
          for (final entry in actions.entries) {
            if (currentKey == keyBindings[entry.key]) {
              await entry.value();
              return;
            }
          }
        }
      }

      if (Platform.isLinux &&
          !isTextInputFocused &&
          actionContext == ActionContext.player &&
          isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed &&
          Get.isRegistered<AspectRatioController>()) {
        final aspectRatio = AspectRatioController.to;
        if (currentKey == keyBindings['cycle_aspect_ratio_mode']) {
          await aspectRatio.cycleMode();
          return;
        }
        if (currentKey == keyBindings['cycle_aspect_ratio_override']) {
          await aspectRatio.cycleOverride();
          return;
        }
      }

      if (Platform.isLinux &&
          !isTextInputFocused &&
          actionContext == ActionContext.player &&
          Get.isRegistered<FrameSizeController>()) {
        final frameSizeActions =
            isCtrlPressed && !isAltPressed && !isShiftPressed
                ? <String, Future<void> Function()>{
                    'frame_size_move_right': () =>
                        FrameSizeController.to.moveBy(dx: 0.05, dy: 0),
                    'frame_size_move_left': () =>
                        FrameSizeController.to.moveBy(dx: -0.05, dy: 0),
                    'frame_size_move_up': () =>
                        FrameSizeController.to.moveBy(dx: 0, dy: -0.05),
                    'frame_size_move_down': () =>
                        FrameSizeController.to.moveBy(dx: 0, dy: 0.05),
                    'frame_size_actual_position':
                        FrameSizeController.to.resetPosition,
                  }
                : !isCtrlPressed && !isAltPressed && !isShiftPressed
                    ? <String, Future<void> Function()>{
                        'cycle_frame_size_presets':
                            FrameSizeController.to.cyclePresets,
                        'frame_size_zoom_in': FrameSizeController.to.zoomIn,
                        'frame_size_zoom_out': FrameSizeController.to.zoomOut,
                        'frame_size_stretch_horizontal':
                            FrameSizeController.to.stretchHorizontal,
                        'frame_size_compress_horizontal':
                            FrameSizeController.to.compressHorizontal,
                        'frame_size_stretch_vertical':
                            FrameSizeController.to.stretchVertical,
                        'frame_size_compress_vertical':
                            FrameSizeController.to.compressVertical,
                      }
                    : const <String, Future<void> Function()>{};
        for (final entry in frameSizeActions.entries) {
          if (currentKey == keyBindings[entry.key]) {
            await entry.value();
            return;
          }
        }
      }

      if (!isTextInputFocused && actionContext == ActionContext.playlist) {
        final playlistController = AlbumContentController.to;
        if (isCtrlPressed && !isAltPressed && !isShiftPressed) {
          if (currentKey == keyBindings['sort_playlist_ascending']) {
            playlistController.setSortDirection(true);
            return;
          }
          if (currentKey == keyBindings['sort_playlist_descending']) {
            playlistController.setSortDirection(false);
            return;
          }
          const sortShortcuts = <String, PlaylistSortCriterion>{
            'sort_playlist_by_name': PlaylistSortCriterion.name,
            'sort_playlist_by_extension': PlaylistSortCriterion.extension,
            'sort_playlist_by_size': PlaylistSortCriterion.size,
            'sort_playlist_by_duration': PlaylistSortCriterion.duration,
            'sort_playlist_by_modified_date': PlaylistSortCriterion.modified,
            'sort_playlist_randomly': PlaylistSortCriterion.random,
          };
          for (final entry in sortShortcuts.entries) {
            if (currentKey == keyBindings[entry.key]) {
              await playlistController.sortPlaylistContent(entry.value);
              return;
            }
          }
        }
        if (playlistController.isPlaylistSelectionMode.value) {
          if (currentKey == keyBindings['remove_selected_playlist_items'] &&
              !isCtrlPressed &&
              !isAltPressed &&
              !isShiftPressed) {
            playlistController.removeSelectedFromCurrentList();
            return;
          }
          if (currentKey == keyBindings['remove_unselected_playlist_items'] &&
              isCtrlPressed &&
              !isAltPressed &&
              !isShiftPressed) {
            playlistController.removeUnselectedFromCurrentList();
            return;
          }
          if (currentKey == keyBindings['remove_all_playlist_items'] &&
              isAltPressed &&
              !isCtrlPressed &&
              !isShiftPressed) {
            final context = Get.context;
            if (context != null &&
                playlistController.currentContent.isNotEmpty) {
              final confirmed = await RpDialog.showConfirmation(
                context: context,
                title: LocaleKeys.playlistRemoveAllConfirmTitle.tr,
                message: LocaleKeys.playlistRemoveAllConfirmMessage.tr,
                confirmText: LocaleKeys.playlistRemoveAll.tr,
              );
              if (confirmed == true) {
                playlistController.removeAllFromCurrentList();
              }
            }
            return;
          }
        }
      }

      if (!isTextInputFocused &&
          !isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed) {
        final videoColorActions = <String, Future<void> Function()>{
          'toggle_video_color_controls': () =>
              VideoProcessingController.to.toggleColorControls(),
          'decrease_video_brightness': () => VideoProcessingController.to
              .adjustColor(VideoColorControl.brightness, -1),
          'increase_video_brightness': () => VideoProcessingController.to
              .adjustColor(VideoColorControl.brightness, 1),
          'decrease_video_contrast': () => VideoProcessingController.to
              .adjustColor(VideoColorControl.contrast, -1),
          'increase_video_contrast': () => VideoProcessingController.to
              .adjustColor(VideoColorControl.contrast, 1),
          'decrease_video_saturation': () => VideoProcessingController.to
              .adjustColor(VideoColorControl.saturation, -1),
          'increase_video_saturation': () => VideoProcessingController.to
              .adjustColor(VideoColorControl.saturation, 1),
          'decrease_video_hue': () => VideoProcessingController.to.adjustColor(
                VideoColorControl.hue,
                -1,
              ),
          'increase_video_hue': () => VideoProcessingController.to.adjustColor(
                VideoColorControl.hue,
                1,
              ),
        };
        for (final entry in videoColorActions.entries) {
          if (currentKey == keyBindings[entry.key]) {
            await entry.value();
            return;
          }
        }
      }

      // Play/Pause (only in player context to avoid conflicts with playlist Space)
      if (currentKey == keyBindings['play_pause'] &&
          actionContext == ActionContext.player) {
        ControlsController.to.pauseOrPlay();
        return;
      }

      // Fullscreen (only in player context to avoid conflicts with playlist Enter)
      if (currentKey == keyBindings['toggle_maximize_window'] &&
          !WindowActionsController.to.isFullScreenMode.value &&
          actionContext == ActionContext.player) {
        WindowActionsController.to.toggleWindowSize();
        return;
      }

      // Seek operations (with modifier key support)
      if (currentKey == keyBindings['seek_backward'] ||
          currentKey == keyBindings['big_seek_backward']) {
        if (isShiftPressed && currentKey == keyBindings['big_seek_backward']) {
          await ControlsController.to.bigSeekBackward();
        } else if (!isShiftPressed &&
            currentKey == keyBindings['seek_backward']) {
          await ControlsController.to.seekBackward();
        }
        return;
      }

      if (currentKey == keyBindings['seek_forward'] ||
          currentKey == keyBindings['big_seek_forward']) {
        if (isShiftPressed && currentKey == keyBindings['big_seek_forward']) {
          await ControlsController.to.bigSeekForward();
        } else if (!isShiftPressed &&
            currentKey == keyBindings['seek_forward']) {
          await ControlsController.to.seekForward();
        }
        return;
      }

      // Volume controls / Playlist navigation (context-aware)
      if (currentKey == keyBindings['volume_up']) {
        if (actionContext == ActionContext.player) {
          final currentVolume = VolumeController.to.currentVolume.value;
          final volumeToSet = currentVolume + 0.1;
          if (volumeToSet > 1) {
            VolumeController.to.updateVolume(1);
          } else {
            VolumeController.to.updateVolume(volumeToSet);
          }
        } else if (actionContext == ActionContext.playlist) {
          AlbumContentController.to.selectPreviousItem();
        }
        return;
      }

      if (currentKey == keyBindings['volume_down']) {
        if (actionContext == ActionContext.player) {
          final currentVolume = VolumeController.to.currentVolume.value;
          final volumeToSet = currentVolume - 0.1;
          if (volumeToSet < 0) {
            VolumeController.to.updateVolume(0);
          } else {
            VolumeController.to.updateVolume(volumeToSet);
          }
        } else if (actionContext == ActionContext.playlist) {
          AlbumContentController.to.selectNextItem();
        }
        return;
      }

      // Play selected item in playlist context with Enter/Space
      if (actionContext == ActionContext.playlist &&
          (currentKey == LogicalKeyboardKey.enter ||
              currentKey == LogicalKeyboardKey.space)) {
        // If an item is highlighted, play it
        if (AlbumContentController.to.selectedIndex.value >= 0) {
          AlbumContentController.to.playSelectedItem();
        } else {
          // No highlight, replay current video from start
          await ControlsController.to.seekToStart();
        }
        return;
      }

      // Toggle mute
      if (currentKey == keyBindings['toggle_mute']) {
        VolumeController.to.toggleVolumeMuteState();
        return;
      }

      // Toggle subtitle
      if (currentKey == keyBindings['toggle_subtitle']) {
        SubtitleController.to.toggleSubtitle();
        return;
      }

      // Exit fullscreen
      if (currentKey == keyBindings['toggle_fullscreen']) {
        WindowActionsController.to.toggleFullScreenWindow();
        return;
      }

      // Bookmark operations (B key with various modifiers)
      if (currentKey == keyBindings['add_bookmark']) {
        // Ctrl+Shift+B: Toggle bookmark list
        if (isCtrlPressed && isShiftPressed) {
          BookmarkController.to.toggleBookmarkOverlay();
          return;
        }
        // Ctrl+B: Add bookmark (but not Shift, to avoid conflict with toggle playlist)
        if (isCtrlPressed && !isShiftPressed) {
          await BookmarkController.to.addBookmark();
          return;
        }
        // Shift+B: Previous bookmark
        if (isShiftPressed && !isCtrlPressed) {
          await BookmarkController.to.jumpToPreviousBookmark();
          return;
        }
        // B alone: Next bookmark
        if (!isCtrlPressed && !isShiftPressed) {
          await BookmarkController.to.jumpToNextBookmark();
          return;
        }
      }

      // A-B Loop operations (L key with various modifiers)
      if (currentKey == keyBindings['add_ab_loop_segment'] ||
          currentKey == keyBindings['toggle_ab_loop_overlay'] ||
          currentKey == keyBindings['toggle_ab_loop_playback']) {
        // Ctrl+Shift+L: Toggle A-B loop playback
        if (isCtrlPressed &&
            isShiftPressed &&
            currentKey == keyBindings['toggle_ab_loop_playback']) {
          ABLoopController.to.toggleABLoopPlayback();
          return;
        }
        // Ctrl+L: Add segment at current position
        if (isCtrlPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['add_ab_loop_segment']) {
          ABLoopController.to.addSegmentAtCurrentPosition();
          return;
        }
        // L alone: Toggle A-B loop overlay
        if (!isCtrlPressed &&
            !isShiftPressed &&
            currentKey == keyBindings['toggle_ab_loop_overlay']) {
          ABLoopController.to.toggleOverlay();
          return;
        }
      }

      // A-B Loop segment navigation
      if (currentKey == keyBindings['previous_ab_loop_segment']) {
        // [: Previous segment
        await ABLoopController.to.jumpToPreviousSegment();
        return;
      }

      if (currentKey == keyBindings['next_ab_loop_segment']) {
        // ]: Next segment
        await ABLoopController.to.jumpToNextSegment();
        return;
      }

      // Export A-B loops to PBF
      if (currentKey == keyBindings['export_ab_loops'] &&
          isCtrlPressed &&
          isShiftPressed) {
        await ABLoopController.to.exportToPBF();
        return;
      }

      // Toggle playlist (with Ctrl modifier)
      if (currentKey == keyBindings['toggle_playlist'] && isCtrlPressed) {
        _togglePlaylistWindow();
        return;
      }

      // Toggle developer log (with Ctrl modifier)
      if (currentKey == keyBindings['toggle_developer_log'] && isCtrlPressed) {
        DeveloperLogController.to.toggleVisibility();
        return;
      }

      // Toggle keyboard bindings (with Ctrl modifier)
      if (currentKey == keyBindings['toggle_keyboard_bindings'] &&
          isCtrlPressed) {
        Get.dialog(const KeyboardBindingsModal());
        return;
      }

      if (currentKey == keyBindings['remove_missing_playlist_items'] &&
          isCtrlPressed &&
          !isAltPressed &&
          !isShiftPressed) {
        await AlbumContentController.to
            .removeMissingLocalItemsFromCurrentList();
        return;
      }

      // Playback speed controls
      if (currentKey == keyBindings['decrease_speed']) {
        PlaybackSpeedController.to.decreaseSpeed();
        return;
      }

      if (currentKey == keyBindings['increase_speed']) {
        PlaybackSpeedController.to.increaseSpeed();
        return;
      }

      // Playlist navigation
      if (currentKey == keyBindings['next_track']) {
        await AlbumContentController.to.goNextItemInPlaylist();
        return;
      }

      if (currentKey == keyBindings['previous_track']) {
        AlbumContentController.to.goPreviousItemInPlaylist();
        return;
      }

      // Delete current item and skip to next (with Shift modifier)
      if (currentKey == keyBindings['delete_and_skip'] && isShiftPressed) {
        final success =
            await AlbumContentController.to.deleteCurrentItemAndSkip();
        if (success) {
          RpSnackbar.success(
            title: LocaleKeys.snackDeleted.tr,
            message: LocaleKeys.snackDeletedAndSkipped.tr,
          );
        } else {
          RpSnackbar.error(message: LocaleKeys.snackFailedDeleteFile.tr);
        }
        return;
      }

      // Shuffle playlist
      if (!isCtrlPressed && currentKey == keyBindings['shuffle_playlist']) {
        AlbumContentController.to.shufflePlaylistContent();
        RpSnackbar.success(
          title: LocaleKeys.snackPlaylistShuffled.tr,
          message: LocaleKeys.snackPlaylistShuffledMsg.tr,
        );
        return;
      }
    }
  }

  void _togglePlaylistWindow() {
    PlaylistController.to.togglePlaylistWindow();
    if (PlaylistController.to.isPlaylistWindowOpened.value) {
      NavigationContextController.to.switchToPlaylist();
    }
  }
}
