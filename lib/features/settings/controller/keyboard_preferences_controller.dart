import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

class KeyboardPreferencesController extends GetxController {
  static KeyboardPreferencesController get to => Get.find();

  final storage = RpLocalStorage();

  final RxMap<String, LogicalKeyboardKey> keyBindings =
      <String, LogicalKeyboardKey>{}.obs;

  final RxBool shortcutsEnabled = true.obs;

  // Default keyboard bindings
  static const Map<String, LogicalKeyboardKey> defaultBindings = {
    'play_pause': LogicalKeyboardKey.space,
    'toggle_fullscreen': LogicalKeyboardKey.escape,
    'toggle_fullscreen_stretch': LogicalKeyboardKey.enter,
    'toggle_maximize_window': LogicalKeyboardKey.enter,
    'seek_backward': LogicalKeyboardKey.arrowLeft,
    'seek_forward': LogicalKeyboardKey.arrowRight,
    'big_seek_backward': LogicalKeyboardKey.arrowLeft, // With Shift
    'big_seek_forward': LogicalKeyboardKey.arrowRight, // With Shift
    'volume_up': LogicalKeyboardKey.arrowUp,
    'volume_down': LogicalKeyboardKey.arrowDown,
    'toggle_mute': LogicalKeyboardKey.keyM,
    'toggle_subtitle': LogicalKeyboardKey.keyH,
    'toggle_playlist': LogicalKeyboardKey.keyP, // With Ctrl
    'toggle_developer_log': LogicalKeyboardKey.keyD, // With Ctrl
    'toggle_keyboard_bindings': LogicalKeyboardKey.keyK, // With Ctrl
    'decrease_speed': LogicalKeyboardKey.keyX,
    'increase_speed': LogicalKeyboardKey.keyC,
    'jump_to_time': LogicalKeyboardKey.keyG,
    'next_track': LogicalKeyboardKey.pageDown,
    'previous_track': LogicalKeyboardKey.pageUp,
    'remove_selected_playlist_items': LogicalKeyboardKey.delete,
    'remove_unselected_playlist_items': LogicalKeyboardKey.delete,
    'remove_all_playlist_items': LogicalKeyboardKey.delete,
    'sort_playlist_ascending': LogicalKeyboardKey.digit1, // With Ctrl
    'sort_playlist_descending': LogicalKeyboardKey.digit2, // With Ctrl
    'sort_playlist_by_name': LogicalKeyboardKey.digit4, // With Ctrl
    'sort_playlist_by_extension': LogicalKeyboardKey.digit5, // With Ctrl
    'sort_playlist_by_size': LogicalKeyboardKey.digit6, // With Ctrl
    'sort_playlist_by_duration': LogicalKeyboardKey.digit7, // With Ctrl
    'sort_playlist_by_modified_date': LogicalKeyboardKey.digit8, // With Ctrl
    'sort_playlist_randomly': LogicalKeyboardKey.digit9, // With Ctrl
    'delete_and_skip': LogicalKeyboardKey.delete, // With Shift
    'shuffle_playlist': LogicalKeyboardKey.keyS,
    'remove_missing_playlist_items': LogicalKeyboardKey.keyT, // With Ctrl
    'add_bookmark': LogicalKeyboardKey.keyB, // With Ctrl
    'next_bookmark': LogicalKeyboardKey.keyB,
    'previous_bookmark': LogicalKeyboardKey.keyB, // With Shift
    'toggle_bookmark_list': LogicalKeyboardKey.keyB, // With Ctrl+Shift
    'add_ab_loop_segment': LogicalKeyboardKey.keyL, // With Ctrl
    'toggle_ab_loop_overlay': LogicalKeyboardKey.keyL,
    'toggle_ab_loop_playback': LogicalKeyboardKey.keyL, // With Ctrl+Shift
    'previous_ab_loop_segment': LogicalKeyboardKey.bracketLeft,
    'next_ab_loop_segment': LogicalKeyboardKey.bracketRight,
    'export_ab_loops': LogicalKeyboardKey.keyE, // With Ctrl+Shift
    'open_file': LogicalKeyboardKey.keyO, // With Ctrl
    'add_current_item_to_favorites': LogicalKeyboardKey.insert, // With Alt
    'add_current_folder_to_favorites': LogicalKeyboardKey.insert, // With Ctrl
    'open_url': LogicalKeyboardKey.keyU, // With Ctrl
    'open_folder': LogicalKeyboardKey.f2,
    'open_remote': LogicalKeyboardKey.f12, // With Alt
    'open_clipboard': LogicalKeyboardKey.keyV, // With Ctrl
    'reopen_current_item': LogicalKeyboardKey.keyY, // With Ctrl
    'load_subtitle': LogicalKeyboardKey.keyO, // With Alt
    'cycle_subtitle_track': LogicalKeyboardKey.keyL, // With Alt
    'reload_subtitle': LogicalKeyboardKey.keyY, // With Ctrl+Alt
    'toggle_subtitle_bold': LogicalKeyboardKey.keyB, // With Alt
    'increase_subtitle_size': LogicalKeyboardKey.pageUp, // With Alt
    'decrease_subtitle_size': LogicalKeyboardKey.pageDown, // With Alt
    'open_screen_capture': LogicalKeyboardKey.keyS, // With Ctrl
    'open_browser_window': LogicalKeyboardKey.f9,
    'open_control_panel': LogicalKeyboardKey.f7,
    'toggle_audio_equalizer': LogicalKeyboardKey.keyE, // With Shift
    'increase_system_volume': LogicalKeyboardKey.arrowUp, // With Ctrl+Alt+Shift
    'close_playback': LogicalKeyboardKey.f4,
    'toggle_playlist_window': LogicalKeyboardKey.f6,
    'open_about': LogicalKeyboardKey.f1,
    'open_playback_system_info': LogicalKeyboardKey.f1,
    'open_preferences': LogicalKeyboardKey.f5,
    'open_screen_capture_settings': LogicalKeyboardKey.f5, // With Ctrl+Alt
    'open_menu_navigator': LogicalKeyboardKey.f12, // With Ctrl
    'open_subtitle_navigator': LogicalKeyboardKey.keyS, // With Ctrl+Shift
    'select_capture_area1': LogicalKeyboardKey.f1, // With Ctrl+Alt
    'select_capture_area2': LogicalKeyboardKey.f2, // With Ctrl+Alt
    'capture_pip_area1': LogicalKeyboardKey.f3, // With Ctrl+Alt
    'capture_pip_area2': LogicalKeyboardKey.f4, // With Ctrl+Alt
    'default_open_action': LogicalKeyboardKey.f12,
    'open_video_device': LogicalKeyboardKey.keyJ, // With Ctrl
    'open_analog_tv': LogicalKeyboardKey.keyW, // With Ctrl
    'open_dvb': LogicalKeyboardKey.keyK, // With Ctrl
    'open_device_settings': LogicalKeyboardKey.keyD, // With Alt
    'open_bluray': LogicalKeyboardKey.keyD, // With Ctrl+Alt
    'toggle_video_color_controls': LogicalKeyboardKey.keyQ,
    'decrease_video_brightness': LogicalKeyboardKey.keyW,
    'increase_video_brightness': LogicalKeyboardKey.keyE,
    'decrease_video_contrast': LogicalKeyboardKey.keyR,
    'increase_video_contrast': LogicalKeyboardKey.keyT,
    'decrease_video_saturation': LogicalKeyboardKey.keyY,
    'increase_video_saturation': LogicalKeyboardKey.keyU,
    'decrease_video_hue': LogicalKeyboardKey.keyI,
    'increase_video_hue': LogicalKeyboardKey.keyO,
    'cycle_video_bottom_margin': LogicalKeyboardKey.keyB,
    'toggle_video_deinterlace': LogicalKeyboardKey.keyI, // With Ctrl
    'cycle_frame_size_presets': LogicalKeyboardKey.numpad0,
    'frame_size_zoom_in': LogicalKeyboardKey.numpad9,
    'frame_size_zoom_out': LogicalKeyboardKey.numpad1,
    'frame_size_stretch_horizontal': LogicalKeyboardKey.numpad6,
    'frame_size_compress_horizontal': LogicalKeyboardKey.numpad4,
    'frame_size_stretch_vertical': LogicalKeyboardKey.numpad8,
    'frame_size_compress_vertical': LogicalKeyboardKey.numpad2,
    'frame_size_move_right': LogicalKeyboardKey.numpad6,
    'frame_size_move_left': LogicalKeyboardKey.numpad4,
    'frame_size_move_up': LogicalKeyboardKey.numpad8,
    'frame_size_move_down': LogicalKeyboardKey.numpad2,
    'frame_size_actual_position': LogicalKeyboardKey.numpad5,
    'cycle_aspect_ratio_mode': LogicalKeyboardKey.f5,
    'cycle_aspect_ratio_override': LogicalKeyboardKey.f6,
    'window_size_desktop_1': LogicalKeyboardKey.digit1,
    'window_size_desktop_2': LogicalKeyboardKey.digit2,
    'window_size_desktop_3': LogicalKeyboardKey.digit3,
    'window_size_desktop_4': LogicalKeyboardKey.digit4,
    'window_size_increase': LogicalKeyboardKey.numpadAdd,
    'window_size_decrease': LogicalKeyboardKey.numpadSubtract,
    'window_size_move_left': LogicalKeyboardKey.numpad4,
    'window_size_move_right': LogicalKeyboardKey.numpad6,
    'window_size_move_up': LogicalKeyboardKey.numpad8,
    'window_size_move_down': LogicalKeyboardKey.numpad2,
    'window_size_place_center': LogicalKeyboardKey.numpad5,
    'window_size_place_top_left': LogicalKeyboardKey.numpad7,
    'window_size_place_top_right': LogicalKeyboardKey.numpad9,
    'window_size_place_bottom_left': LogicalKeyboardKey.numpad1,
    'window_size_place_bottom_right': LogicalKeyboardKey.numpad3,
  };

  // Action descriptions for UI
  static Map<String, String> get actionDescriptions => {
        'play_pause': LocaleKeys.kbdPlayPause.tr,
        'toggle_fullscreen': LocaleKeys.kbdEnterFullscreen.tr,
        'toggle_fullscreen_stretch': LocaleKeys.kbdFullscreenStretch.tr,
        'toggle_maximize_window': LocaleKeys.kbdToggleMaximize.tr,
        'seek_backward': LocaleKeys.kbdSeekBackward.tr,
        'seek_forward': LocaleKeys.kbdSeekForward.tr,
        'big_seek_backward': LocaleKeys.kbdBigSeekBackward.tr,
        'big_seek_forward': LocaleKeys.kbdBigSeekForward.tr,
        'volume_up': LocaleKeys.kbdVolumeUp.tr,
        'volume_down': LocaleKeys.kbdVolumeDown.tr,
        'toggle_mute': LocaleKeys.kbdToggleMute.tr,
        'toggle_subtitle': LocaleKeys.kbdToggleSubtitles.tr,
        'exit_fullscreen': LocaleKeys.kbdExitFullscreen.tr,
        'toggle_playlist': LocaleKeys.kbdTogglePlaylist.tr,
        'toggle_developer_log': LocaleKeys.kbdToggleDeveloperLog.tr,
        'toggle_keyboard_bindings': LocaleKeys.kbdToggleKeyboardBindings.tr,
        'decrease_speed': LocaleKeys.kbdDecreaseSpeed.tr,
        'increase_speed': LocaleKeys.kbdIncreaseSpeed.tr,
        'jump_to_time': LocaleKeys.playbackJumpToTime.tr,
        'next_track': LocaleKeys.kbdNextTrack.tr,
        'previous_track': LocaleKeys.kbdPreviousTrack.tr,
        'remove_selected_playlist_items': LocaleKeys.playlistRemoveSelected.tr,
        'remove_unselected_playlist_items':
            LocaleKeys.playlistRemoveUnselected.tr,
        'remove_all_playlist_items': LocaleKeys.playlistRemoveAll.tr,
        'sort_playlist_ascending': LocaleKeys.playlistSortAscending.tr,
        'sort_playlist_descending': LocaleKeys.playlistSortDescending.tr,
        'sort_playlist_by_name': LocaleKeys.playlistSortByName.tr,
        'sort_playlist_by_extension': LocaleKeys.playlistSortByExtension.tr,
        'sort_playlist_by_size': LocaleKeys.playlistSortBySize.tr,
        'sort_playlist_by_duration': LocaleKeys.playlistSortByDuration.tr,
        'sort_playlist_by_modified_date':
            LocaleKeys.playlistSortByModifiedDate.tr,
        'sort_playlist_randomly': LocaleKeys.playlistSortRandomly.tr,
        'delete_and_skip': LocaleKeys.kbdDeleteAndSkip.tr,
        'shuffle_playlist': LocaleKeys.kbdShufflePlaylist.tr,
        'remove_missing_playlist_items':
            LocaleKeys.kbdRemoveUnavailablePlaylistItems.tr,
        'add_bookmark': LocaleKeys.kbdAddBookmark.tr,
        'next_bookmark': LocaleKeys.kbdNextBookmark.tr,
        'previous_bookmark': LocaleKeys.kbdPreviousBookmark.tr,
        'toggle_bookmark_list': LocaleKeys.kbdToggleBookmarkList.tr,
        'add_ab_loop_segment': LocaleKeys.kbdAddAbLoopSegment.tr,
        'toggle_ab_loop_overlay': LocaleKeys.kbdToggleAbLoopOverlay.tr,
        'toggle_ab_loop_playback': LocaleKeys.kbdToggleAbLoopPlayback.tr,
        'previous_ab_loop_segment': LocaleKeys.kbdPreviousAbLoopSegment.tr,
        'next_ab_loop_segment': LocaleKeys.kbdNextAbLoopSegment.tr,
        'export_ab_loops': LocaleKeys.kbdExportAbLoops.tr,
        'open_file': LocaleKeys.kbdOpenFile.tr,
        'add_current_item_to_favorites':
            LocaleKeys.kbdAddCurrentItemToFavorites.tr,
        'add_current_folder_to_favorites':
            LocaleKeys.kbdAddCurrentFolderToFavorites.tr,
        'open_url': LocaleKeys.kbdOpenUrl.tr,
        'open_folder': LocaleKeys.kbdOpenFolder.tr,
        'open_remote': LocaleKeys.kbdOpenRemote.tr,
        'open_clipboard': LocaleKeys.kbdOpenClipboard.tr,
        'reopen_current_item': LocaleKeys.kbdReopenCurrentItem.tr,
        'load_subtitle': LocaleKeys.kbdLoadSubtitle.tr,
        'cycle_subtitle_track': LocaleKeys.kbdCycleSubtitleTrack.tr,
        'reload_subtitle': LocaleKeys.kbdReloadSubtitle.tr,
        'toggle_subtitle_bold': LocaleKeys.kbdToggleSubtitleBold.tr,
        'increase_subtitle_size': LocaleKeys.kbdIncreaseSubtitleSize.tr,
        'decrease_subtitle_size': LocaleKeys.kbdDecreaseSubtitleSize.tr,
        'open_screen_capture': LocaleKeys.kbdOpenScreenCapture.tr,
        'open_browser_window': LocaleKeys.kbdBrowserWindow.tr,
        'open_control_panel': LocaleKeys.kbdOpenControlPanel.tr,
        'toggle_audio_equalizer': LocaleKeys.kbdToggleAudioEqualizer.tr,
        'increase_system_volume': LocaleKeys.kbdIncreaseSystemVolume.tr,
        'close_playback': LocaleKeys.menuClosePlayback.tr,
        'toggle_playlist_window': LocaleKeys.menuPlaylist.tr,
        'open_about': LocaleKeys.menuAbout.tr,
        'open_playback_system_info': LocaleKeys.menuPlaybackSystemInfo.tr,
        'open_preferences': LocaleKeys.kbdOpenPreferences.tr,
        'open_screen_capture_settings': LocaleKeys.kbdScreenCaptureSettings.tr,
        'open_menu_navigator': LocaleKeys.kbdOpenMenuNavigator.tr,
        'open_subtitle_navigator': LocaleKeys.kbdOpenSubtitleNavigator.tr,
        'select_capture_area1': LocaleKeys.kbdSelectCaptureArea1.tr,
        'select_capture_area2': LocaleKeys.kbdSelectCaptureArea2.tr,
        'capture_pip_area1': LocaleKeys.kbdCapturePipArea1.tr,
        'capture_pip_area2': LocaleKeys.kbdCapturePipArea2.tr,
        'default_open_action': LocaleKeys.kbdDefaultOpenAction.tr,
        'open_video_device': LocaleKeys.kbdOpenVideoDevice.tr,
        'open_analog_tv': LocaleKeys.kbdOpenAnalogTv.tr,
        'open_dvb': LocaleKeys.kbdOpenDigitalTv.tr,
        'open_device_settings': LocaleKeys.kbdOpenDeviceSettings.tr,
        'open_bluray': LocaleKeys.kbdOpenBluRay.tr,
        'toggle_video_color_controls':
            LocaleKeys.kbdToggleVideoColorControls.tr,
        'decrease_video_brightness': LocaleKeys.kbdDecreaseVideoBrightness.tr,
        'increase_video_brightness': LocaleKeys.kbdIncreaseVideoBrightness.tr,
        'decrease_video_contrast': LocaleKeys.kbdDecreaseVideoContrast.tr,
        'increase_video_contrast': LocaleKeys.kbdIncreaseVideoContrast.tr,
        'decrease_video_saturation': LocaleKeys.kbdDecreaseVideoSaturation.tr,
        'increase_video_saturation': LocaleKeys.kbdIncreaseVideoSaturation.tr,
        'decrease_video_hue': LocaleKeys.kbdDecreaseVideoHue.tr,
        'increase_video_hue': LocaleKeys.kbdIncreaseVideoHue.tr,
        'cycle_video_bottom_margin': LocaleKeys.kbdCycleVideoBottomMargin.tr,
        'toggle_video_deinterlace': LocaleKeys.kbdToggleVideoDeinterlace.tr,
        'cycle_frame_size_presets': LocaleKeys.kbdFrameSizeCyclePresets.tr,
        'frame_size_zoom_in': LocaleKeys.kbdFrameSizeZoomIn.tr,
        'frame_size_zoom_out': LocaleKeys.kbdFrameSizeZoomOut.tr,
        'frame_size_stretch_horizontal':
            LocaleKeys.kbdFrameSizeStretchHorizontal.tr,
        'frame_size_compress_horizontal':
            LocaleKeys.kbdFrameSizeCompressHorizontal.tr,
        'frame_size_stretch_vertical':
            LocaleKeys.kbdFrameSizeStretchVertical.tr,
        'frame_size_compress_vertical':
            LocaleKeys.kbdFrameSizeCompressVertical.tr,
        'frame_size_move_right': LocaleKeys.kbdFrameSizeMoveRight.tr,
        'frame_size_move_left': LocaleKeys.kbdFrameSizeMoveLeft.tr,
        'frame_size_move_up': LocaleKeys.kbdFrameSizeMoveUp.tr,
        'frame_size_move_down': LocaleKeys.kbdFrameSizeMoveDown.tr,
        'frame_size_actual_position': LocaleKeys.kbdFrameSizeActualPosition.tr,
        'cycle_aspect_ratio_mode': LocaleKeys.kbdAspectRatioCycleMode.tr,
        'cycle_aspect_ratio_override':
            LocaleKeys.kbdAspectRatioCycleOverride.tr,
        'window_size_desktop_1': LocaleKeys.kbdWindowSizeDesktop1.tr,
        'window_size_desktop_2': LocaleKeys.kbdWindowSizeDesktop2.tr,
        'window_size_desktop_3': LocaleKeys.kbdWindowSizeDesktop3.tr,
        'window_size_desktop_4': LocaleKeys.kbdWindowSizeDesktop4.tr,
        'window_size_increase': LocaleKeys.kbdWindowSizeIncrease.tr,
        'window_size_decrease': LocaleKeys.kbdWindowSizeDecrease.tr,
        'window_size_move_left': LocaleKeys.kbdWindowSizeMoveLeft.tr,
        'window_size_move_right': LocaleKeys.kbdWindowSizeMoveRight.tr,
        'window_size_move_up': LocaleKeys.kbdWindowSizeMoveUp.tr,
        'window_size_move_down': LocaleKeys.kbdWindowSizeMoveDown.tr,
        'window_size_place_center': LocaleKeys.kbdWindowSizePlaceCenter.tr,
        'window_size_place_top_left': LocaleKeys.kbdWindowSizePlaceTopLeft.tr,
        'window_size_place_top_right': LocaleKeys.kbdWindowSizePlaceTopRight.tr,
        'window_size_place_bottom_left':
            LocaleKeys.kbdWindowSizePlaceBottomLeft.tr,
        'window_size_place_bottom_right':
            LocaleKeys.kbdWindowSizePlaceBottomRight.tr,
      };

  @override
  void onInit() {
    super.onInit();
    loadKeyBindings();
  }

  Future<void> loadKeyBindings() async {
    try {
      final savedBindings = storage.readData<Map>(
        RpKeysConstants.keyboardBindingsKey,
      );

      // Load shortcuts enabled state
      final savedEnabled = storage.readData<bool>(
        RpKeysConstants.keyboardShortcutsEnabledKey,
      );
      shortcutsEnabled.value = savedEnabled ?? true;

      if (savedBindings != null) {
        // Convert saved data back to LogicalKeyboardKey objects
        for (String action in defaultBindings.keys) {
          final keyCode = savedBindings[action];
          if (keyCode != null) {
            final key = LogicalKeyboardKey.findKeyByKeyId(keyCode);
            if (key != null) {
              keyBindings[action] = key;
            } else {
              keyBindings[action] = defaultBindings[action]!;
            }
          } else {
            keyBindings[action] = defaultBindings[action]!;
          }
        }
      } else {
        keyBindings.addAll(defaultBindings);
      }
      update();
    } catch (e) {
      keyBindings.addAll(defaultBindings);
      update();
    }
  }

  Future<void> saveKeyBindings() async {
    try {
      final Map<String, int> saveData = {};
      for (String action in keyBindings.keys) {
        saveData[action] = keyBindings[action]!.keyId;
      }
      await storage.saveData(RpKeysConstants.keyboardBindingsKey, saveData);
    } catch (e) {
      // do nothing
    }
  }

  Future<void> updateKeyBinding(String action, LogicalKeyboardKey key) async {
    final existingAction = getActionForKey(key, action: action);
    if (existingAction != null && existingAction != action) {
      // Swap the keys
      final oldKey = keyBindings[action];
      if (oldKey != null) {
        keyBindings[action] = key;
        keyBindings[existingAction] = oldKey;

        update();

        RpSnackbar.info(
          title: LocaleKeys.snackKeyBindingUpdated.tr,
          message: LocaleKeys.snackSwappedKeys.trArgsFmt([
            actionDescriptions[action] ?? '',
            actionDescriptions[existingAction] ?? '',
          ]),
        );
      }
    } else {
      keyBindings[action] = key;

      update();

      RpSnackbar.success(
        title: LocaleKeys.snackKeyBindingUpdated.tr,
        message: LocaleKeys.snackKeyAssignedTo.trArgsFmt([
          actionDescriptions[action] ?? '',
          getKeyDisplayName(key),
        ]),
      );
    }

    await saveKeyBindings();
  }

  String? getActionForKey(LogicalKeyboardKey key, {String? action}) {
    for (final candidateAction in keyBindings.keys) {
      if (keyBindings[candidateAction] == key &&
          (action == null ||
              _modifierMask(candidateAction) == _modifierMask(action))) {
        return candidateAction;
      }
    }
    return null;
  }

  static const Map<String, int> _modifierMasks = {
    'big_seek_backward': 2,
    'big_seek_forward': 2,
    'toggle_audio_equalizer': 2,
    'increase_system_volume': 7,
    'toggle_playlist': 1,
    'toggle_fullscreen_stretch': 1,
    'cycle_aspect_ratio_mode': 1,
    'cycle_aspect_ratio_override': 1,
    'window_size_desktop_1': 4,
    'window_size_desktop_2': 4,
    'window_size_desktop_3': 4,
    'window_size_desktop_4': 4,
    'window_size_increase': 3,
    'window_size_decrease': 3,
    'window_size_move_left': 3,
    'window_size_move_right': 3,
    'window_size_move_up': 3,
    'window_size_move_down': 3,
    'window_size_place_center': 3,
    'window_size_place_top_left': 3,
    'window_size_place_top_right': 3,
    'window_size_place_bottom_left': 3,
    'window_size_place_bottom_right': 3,
    'open_playback_system_info': 1,
    'toggle_developer_log': 1,
    'toggle_keyboard_bindings': 1,
    'remove_missing_playlist_items': 1,
    'remove_unselected_playlist_items': 1,
    'remove_all_playlist_items': 4,
    'sort_playlist_ascending': 1,
    'sort_playlist_descending': 1,
    'sort_playlist_by_name': 1,
    'sort_playlist_by_extension': 1,
    'sort_playlist_by_size': 1,
    'sort_playlist_by_duration': 1,
    'sort_playlist_by_modified_date': 1,
    'sort_playlist_randomly': 1,
    'toggle_video_deinterlace': 1,
    'frame_size_move_right': 1,
    'frame_size_move_left': 1,
    'frame_size_move_up': 1,
    'frame_size_move_down': 1,
    'frame_size_actual_position': 1,
    'add_bookmark': 1,
    'add_ab_loop_segment': 1,
    'open_file': 1,
    'add_current_folder_to_favorites': 1,
    'open_url': 1,
    'open_clipboard': 1,
    'reopen_current_item': 1,
    'open_screen_capture': 1,
    'open_menu_navigator': 1,
    'open_video_device': 1,
    'open_analog_tv': 1,
    'open_dvb': 1,
    'open_device_settings': 4,
    'delete_and_skip': 2,
    'previous_bookmark': 2,
    'toggle_bookmark_list': 3,
    'toggle_ab_loop_playback': 3,
    'export_ab_loops': 3,
    'reload_subtitle': 5,
    'open_bluray': 5,
    'open_screen_capture_settings': 5,
    'select_capture_area1': 5,
    'select_capture_area2': 5,
    'capture_pip_area1': 5,
    'capture_pip_area2': 5,
    'open_remote': 4,
    'load_subtitle': 4,
    'cycle_subtitle_track': 4,
    'add_current_item_to_favorites': 4,
    'toggle_subtitle_bold': 4,
    'increase_subtitle_size': 4,
    'decrease_subtitle_size': 4,
  };

  int _modifierMask(String action) => _modifierMasks[action] ?? 0;

  Future<void> resetToDefaults() async {
    keyBindings.clear();
    keyBindings.addAll(defaultBindings);

    update();

    await saveKeyBindings();

    RpSnackbar.success(
      title: LocaleKeys.snackResetComplete.tr,
      message: LocaleKeys.snackResetCompleteMsg.tr,
    );
  }

  String getKeyDisplayName(LogicalKeyboardKey key) {
    // Handle special keys
    if (key == LogicalKeyboardKey.space) return 'Space';
    if (key == LogicalKeyboardKey.enter) return 'Enter';
    if (key == LogicalKeyboardKey.escape) return 'Escape';
    if (key == LogicalKeyboardKey.arrowUp) return 'Arrow Up';
    if (key == LogicalKeyboardKey.arrowDown) return 'Arrow Down';
    if (key == LogicalKeyboardKey.arrowLeft) return 'Arrow Left';
    if (key == LogicalKeyboardKey.arrowRight) return 'Arrow Right';
    if (key == LogicalKeyboardKey.pageUp) return 'Page Up';
    if (key == LogicalKeyboardKey.pageDown) return 'Page Down';
    if (key == LogicalKeyboardKey.numpad0) return 'Numpad 0';
    if (key == LogicalKeyboardKey.numpad1) return 'Numpad 1';
    if (key == LogicalKeyboardKey.numpad2) return 'Numpad 2';
    if (key == LogicalKeyboardKey.numpad3) return 'Numpad 3';
    if (key == LogicalKeyboardKey.numpad4) return 'Numpad 4';
    if (key == LogicalKeyboardKey.numpad5) return 'Numpad 5';
    if (key == LogicalKeyboardKey.numpad6) return 'Numpad 6';
    if (key == LogicalKeyboardKey.numpad7) return 'Numpad 7';
    if (key == LogicalKeyboardKey.numpad8) return 'Numpad 8';
    if (key == LogicalKeyboardKey.numpad9) return 'Numpad 9';

    // Handle bracket keys
    if (key == LogicalKeyboardKey.bracketLeft) return '[';
    if (key == LogicalKeyboardKey.bracketRight) return ']';
    if (key == LogicalKeyboardKey.delete) return 'Delete';

    // Handle letter keys
    if (key.keyLabel.length == 1) {
      return key.keyLabel.toUpperCase();
    }

    return key.keyLabel;
  }

  LogicalKeyboardKey? getKeyForAction(String action) {
    return keyBindings[action];
  }

  Future<void> toggleShortcuts(bool enabled) async {
    shortcutsEnabled.value = enabled;
    await storage.saveData(
      RpKeysConstants.keyboardShortcutsEnabledKey,
      enabled,
    );
    update();
  }
}
