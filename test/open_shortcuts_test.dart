import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/utils/constants/app_info.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/localization/app_translations.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storageDirectory;

  setUpAll(() async {
    storageDirectory =
        await Directory.systemTemp.createTemp('rein-player-open-tests-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => storageDirectory.path,
    );
    await GetStorage.init();
  });

  tearDownAll(() async {
    await GetStorage().erase();
    await storageDirectory.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
  });

  test('Open and Tools actions use the PotPlayer shortcut defaults', () {
    const bindings = KeyboardPreferencesController.defaultBindings;

    expect(bindings['open_file'], LogicalKeyboardKey.keyO);
    expect(
      bindings['add_current_item_to_favorites'],
      LogicalKeyboardKey.insert,
    );
    expect(
      bindings['add_current_folder_to_favorites'],
      LogicalKeyboardKey.insert,
    );
    expect(bindings['open_url'], LogicalKeyboardKey.keyU);
    expect(bindings['open_folder'], LogicalKeyboardKey.f2);
    expect(bindings['open_remote'], LogicalKeyboardKey.f12);
    expect(bindings['open_clipboard'], LogicalKeyboardKey.keyV);
    expect(bindings['reopen_current_item'], LogicalKeyboardKey.keyY);
    expect(bindings['load_subtitle'], LogicalKeyboardKey.keyO);
    expect(bindings['cycle_subtitle_track'], LogicalKeyboardKey.keyL);
    expect(bindings['reload_subtitle'], LogicalKeyboardKey.keyY);
    expect(bindings['toggle_subtitle_bold'], LogicalKeyboardKey.keyB);
    expect(bindings['increase_subtitle_size'], LogicalKeyboardKey.pageUp);
    expect(bindings['decrease_subtitle_size'], LogicalKeyboardKey.pageDown);
    expect(bindings['open_screen_capture'], LogicalKeyboardKey.keyS);
    expect(bindings['open_browser_window'], LogicalKeyboardKey.f9);
    expect(bindings['open_control_panel'], LogicalKeyboardKey.f7);
    expect(bindings['toggle_audio_equalizer'], LogicalKeyboardKey.keyE);
    expect(
      bindings['increase_system_volume'],
      LogicalKeyboardKey.arrowUp,
    );
    expect(bindings['open_menu_navigator'], LogicalKeyboardKey.f12);
    expect(bindings['open_subtitle_navigator'], LogicalKeyboardKey.keyS);
    expect(
      bindings['open_screen_capture_settings'],
      LogicalKeyboardKey.f5,
    );
    expect(bindings['select_capture_area1'], LogicalKeyboardKey.f1);
    expect(bindings['select_capture_area2'], LogicalKeyboardKey.f2);
    expect(bindings['capture_pip_area1'], LogicalKeyboardKey.f3);
    expect(bindings['capture_pip_area2'], LogicalKeyboardKey.f4);
    expect(bindings['default_open_action'], LogicalKeyboardKey.f12);
    expect(bindings['open_video_device'], LogicalKeyboardKey.keyJ);
    expect(bindings['open_analog_tv'], LogicalKeyboardKey.keyW);
    expect(bindings['open_dvb'], LogicalKeyboardKey.keyK);
    expect(bindings['open_device_settings'], LogicalKeyboardKey.keyD);
    expect(bindings['open_bluray'], LogicalKeyboardKey.keyD);
    expect(bindings['toggle_video_color_controls'], LogicalKeyboardKey.keyQ);
    expect(bindings['decrease_video_brightness'], LogicalKeyboardKey.keyW);
    expect(bindings['increase_video_brightness'], LogicalKeyboardKey.keyE);
    expect(bindings['decrease_video_contrast'], LogicalKeyboardKey.keyR);
    expect(bindings['increase_video_contrast'], LogicalKeyboardKey.keyT);
    expect(bindings['decrease_video_saturation'], LogicalKeyboardKey.keyY);
    expect(bindings['increase_video_saturation'], LogicalKeyboardKey.keyU);
    expect(bindings['decrease_video_hue'], LogicalKeyboardKey.keyI);
    expect(bindings['increase_video_hue'], LogicalKeyboardKey.keyO);
    expect(
      bindings['cycle_video_bottom_margin'],
      LogicalKeyboardKey.keyB,
    );
    expect(
      bindings['toggle_video_deinterlace'],
      LogicalKeyboardKey.keyI,
    );
    expect(bindings['sort_playlist_ascending'], LogicalKeyboardKey.digit1);
    expect(bindings['sort_playlist_descending'], LogicalKeyboardKey.digit2);
    expect(bindings['sort_playlist_by_name'], LogicalKeyboardKey.digit4);
    expect(bindings['sort_playlist_by_extension'], LogicalKeyboardKey.digit5);
    expect(bindings['sort_playlist_by_size'], LogicalKeyboardKey.digit6);
    expect(bindings['sort_playlist_by_duration'], LogicalKeyboardKey.digit7);
    expect(
      bindings['sort_playlist_by_modified_date'],
      LogicalKeyboardKey.digit8,
    );
    expect(bindings['sort_playlist_randomly'], LogicalKeyboardKey.digit9);
    expect(
      bindings['remove_missing_playlist_items'],
      LogicalKeyboardKey.keyT,
    );
  });

  test('Frame Size shortcuts use remappable numpad bindings', () {
    const bindings = KeyboardPreferencesController.defaultBindings;
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(bindings);

    expect(bindings['cycle_frame_size_presets'], LogicalKeyboardKey.numpad0);
    expect(bindings['frame_size_zoom_in'], LogicalKeyboardKey.numpad9);
    expect(bindings['frame_size_zoom_out'], LogicalKeyboardKey.numpad1);
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.numpad6,
        action: 'frame_size_stretch_horizontal',
      ),
      'frame_size_stretch_horizontal',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.numpad6,
        action: 'frame_size_move_right',
      ),
      'frame_size_move_right',
    );
    expect(
      controller.getKeyDisplayName(LogicalKeyboardKey.numpad0),
      'Numpad 0',
    );
  });

  test('Aspect Ratio shortcuts use distinct remappable Ctrl+F5/F6 bindings',
      () {
    const bindings = KeyboardPreferencesController.defaultBindings;
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(bindings);

    expect(bindings['cycle_aspect_ratio_mode'], LogicalKeyboardKey.f5);
    expect(bindings['cycle_aspect_ratio_override'], LogicalKeyboardKey.f6);
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f5,
        action: 'cycle_aspect_ratio_mode',
      ),
      'cycle_aspect_ratio_mode',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f6,
        action: 'cycle_aspect_ratio_override',
      ),
      'cycle_aspect_ratio_override',
    );
  });

  test('Window Size shortcuts expose remappable Alt and Ctrl+Alt bindings', () {
    const bindings = KeyboardPreferencesController.defaultBindings;
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(bindings);

    expect(bindings['window_size_desktop_1'], LogicalKeyboardKey.digit1);
    expect(bindings['window_size_desktop_4'], LogicalKeyboardKey.digit4);
    expect(bindings['window_size_increase'], LogicalKeyboardKey.numpadAdd);
    expect(bindings['window_size_decrease'], LogicalKeyboardKey.numpadSubtract);
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.digit1,
        action: 'window_size_desktop_1',
      ),
      'window_size_desktop_1',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.numpad5,
        action: 'window_size_place_center',
      ),
      'window_size_place_center',
    );
  });

  test('custom filter enablement changes without clearing the saved graph',
      () async {
    final controller = SettingsController()
      ..settings = Settings(
        mpvCustomVideoFilter: 'eq=contrast=1.1',
        mpvCustomAudioFilter: 'volume=0.8',
      );

    await controller.updateMpvCustomFilters(
      videoFilterEnabled: false,
      audioFilterEnabled: false,
    );

    expect(controller.settings.mpvCustomVideoFilter, 'eq=contrast=1.1');
    expect(controller.settings.mpvCustomAudioFilter, 'volume=0.8');
    expect(controller.settings.mpvCustomVideoFilterEnabled, isFalse);
    expect(controller.settings.mpvCustomAudioFilterEnabled, isFalse);
  });

  test('deleting a URL history entry preserves the other URLs', () async {
    final controller = SettingsController()
      ..settings = Settings(
        urlHistory: [
          'https://example.test/first',
          'https://example.test/selected',
          'https://example.test/last',
        ],
      );

    await controller.removeUrlFromHistory('https://example.test/selected');

    expect(
      controller.settings.urlHistory,
      [
        'https://example.test/first',
        'https://example.test/last',
      ],
    );
    final persistedSettings = Settings.fromJson(
      GetStorage().read<Map<String, dynamic>>(RpKeysConstants.settingsKey)!,
    );
    expect(persistedSettings.urlHistory, controller.settings.urlHistory);
  });

  test('URL history can restrict recording to user-entered URLs', () async {
    final defaults = Settings.fromJson({});
    expect(defaults.storeOnlyEnteredUrls, isFalse);

    final controller = SettingsController()
      ..settings = Settings(storeOnlyEnteredUrls: true);
    expect(
      controller.shouldRecordUrlHistory(enteredByUser: false),
      isFalse,
    );
    expect(controller.shouldRecordUrlHistory(enteredByUser: true), isTrue);

    await controller.updateUrlHistoryOptions(
      rememberHistory: true,
      autoPasteFromClipboard: false,
      storeOnlyEnteredUrls: true,
    );
    final persistedSettings = Settings.fromJson(
      GetStorage().read<Map<String, dynamic>>(RpKeysConstants.settingsKey)!,
    );
    expect(persistedSettings.storeOnlyEnteredUrls, isTrue);

    await controller.updateUrlHistoryOptions(
      rememberHistory: true,
      autoPasteFromClipboard: false,
      storeOnlyEnteredUrls: false,
    );
    expect(
      controller.shouldRecordUrlHistory(enteredByUser: false),
      isTrue,
    );
  });

  test('navigator home folder defaults to system home and persists', () async {
    final defaults = Settings.fromJson({});
    expect(defaults.navigatorHomeDirectory, isEmpty);
    expect(
        defaults.navigatorSidebarWidth, Settings.defaultNavigatorSidebarWidth);
    expect(
      defaults.navigatorOpacityPercent,
      Settings.defaultNavigatorOpacityPercent,
    );
    expect(
      defaults.navigatorFontScalePercent,
      Settings.defaultNavigatorFontScalePercent,
    );
    expect(defaults.navigatorShowDesktop, isTrue);
    expect(defaults.navigatorShowDownloads, isTrue);
    expect(defaults.navigatorShowVideos, isTrue);
    expect(defaults.navigatorShowMusic, isTrue);
    expect(defaults.navigatorShowPictures, isTrue);
    expect(defaults.navigatorShowDocuments, isTrue);
    expect(defaults.navigatorShowSearch, isTrue);
    expect(defaults.navigatorShowMountedLocations, isTrue);
    expect(defaults.navigatorShowAlbumSection, isTrue);
    expect(defaults.navigatorShowUrlSection, isTrue);
    expect(defaults.navigatorShowMenuSection, isTrue);
    expect(defaults.navigatorShowSubtitleSection, isTrue);
    expect(defaults.navigatorShowRemoteSection, isTrue);
    expect(defaults.navigatorShowBookmarkSection, isTrue);
    expect(defaults.navigatorShowCurrentFileSection, isTrue);
    expect(defaults.navigatorShowChapterSection, isTrue);
    expect(defaults.navigatorImagePreviewOnHover, isFalse);
    expect(defaults.navigatorAutoSkipMatchingChapters, isFalse);
    expect(
      defaults.navigatorChapterSkipKeywords,
      Settings.defaultNavigatorChapterSkipKeywords,
    );
    expect(defaults.navigatorTileView, isFalse);
    expect(defaults.navigatorDetailsView, isFalse);
    expect(defaults.navigatorThumbnailView, isFalse);
    expect(
      defaults.navigatorWindowSizePreset,
      NavigatorWindowSizePreset.automatic,
    );
    expect(
      defaults.navigatorCustomSizePercent,
      Settings.defaultNavigatorCustomSizePercent,
    );
    expect(
      defaults.navigatorBackgroundColor,
      Settings.defaultNavigatorBackgroundColor,
    );
    expect(
      defaults.navigatorSidebarColor,
      Settings.defaultNavigatorSidebarColor,
    );
    expect(
      defaults.navigatorTextColor,
      Settings.defaultNavigatorTextColor,
    );
    expect(
      defaults.navigatorSecondaryTextColor,
      Settings.defaultNavigatorSecondaryTextColor,
    );
    expect(defaults.navigatorFontFamily, isEmpty);
    expect(
      Settings.fromJson(defaults.toJson()).navigatorHomeDirectory,
      isEmpty,
    );

    final controller = SettingsController()..settings = defaults;
    await controller.updateNavigatorHomeDirectory(storageDirectory.path);
    expect(
      controller.settings.navigatorHomeDirectory,
      Directory(storageDirectory.path).absolute.path,
    );
    expect(
      Settings.fromJson(
        GetStorage().read<Map<String, dynamic>>(RpKeysConstants.settingsKey)!,
      ).navigatorHomeDirectory,
      Directory(storageDirectory.path).absolute.path,
    );

    await expectLater(
      controller.updateNavigatorHomeDirectory(
        '${storageDirectory.path}/missing',
      ),
      throwsArgumentError,
    );
    expect(
      controller.settings.navigatorHomeDirectory,
      Directory(storageDirectory.path).absolute.path,
    );

    await controller.updateNavigatorHomeDirectory('');
    expect(controller.settings.navigatorHomeDirectory, isEmpty);
  });

  test('navigator appearance settings persist and reject invalid values',
      () async {
    final controller = SettingsController()..settings = Settings();
    await controller.updateNavigatorPreferences(
      homeDirectory: '',
      sidebarWidth: 320,
      opacityPercent: 75,
      fontScalePercent: 125,
      showDesktop: false,
      showDownloads: true,
      showVideos: false,
      showMusic: true,
      showPictures: false,
      showDocuments: false,
      showSearch: false,
      showMountedLocations: false,
      showAlbumSection: false,
      showUrlSection: true,
      showMenuSection: false,
      showSubtitleSection: false,
      showRemoteSection: true,
      showBookmarkSection: false,
      showCurrentFileSection: true,
      showChapterSection: false,
      imagePreviewOnHover: true,
      autoSkipMatchingChapters: true,
      chapterSkipKeywords: '  recap\nnews  ',
      tileView: false,
      detailsView: false,
      thumbnailView: true,
      windowSizePreset: NavigatorWindowSizePreset.custom,
      customSizePercent: 90,
      backgroundColor: 0xFF345678,
      sidebarColor: 0xFF654321,
      textColor: 0xFF00FF00,
      secondaryTextColor: 0xFF112233,
      fontFamily: '  DejaVu Sans  ',
    );

    expect(controller.settings.navigatorSidebarWidth, 320);
    expect(controller.settings.navigatorOpacityPercent, 75);
    expect(controller.settings.navigatorFontScalePercent, 125);
    expect(controller.settings.navigatorShowDesktop, isFalse);
    expect(controller.settings.navigatorShowDownloads, isTrue);
    expect(controller.settings.navigatorShowVideos, isFalse);
    expect(controller.settings.navigatorShowMusic, isTrue);
    expect(controller.settings.navigatorShowPictures, isFalse);
    expect(controller.settings.navigatorShowDocuments, isFalse);
    expect(controller.settings.navigatorShowSearch, isFalse);
    expect(controller.settings.navigatorShowMountedLocations, isFalse);
    expect(controller.settings.navigatorShowAlbumSection, isFalse);
    expect(controller.settings.navigatorShowUrlSection, isTrue);
    expect(controller.settings.navigatorShowMenuSection, isFalse);
    expect(controller.settings.navigatorShowSubtitleSection, isFalse);
    expect(controller.settings.navigatorShowRemoteSection, isTrue);
    expect(controller.settings.navigatorShowBookmarkSection, isFalse);
    expect(controller.settings.navigatorShowCurrentFileSection, isTrue);
    expect(controller.settings.navigatorShowChapterSection, isFalse);
    expect(controller.settings.navigatorImagePreviewOnHover, isTrue);
    expect(controller.settings.navigatorAutoSkipMatchingChapters, isTrue);
    expect(controller.settings.navigatorChapterSkipKeywords, 'recap\nnews');
    expect(controller.settings.navigatorTileView, isFalse);
    expect(controller.settings.navigatorDetailsView, isFalse);
    expect(controller.settings.navigatorThumbnailView, isTrue);
    expect(
      controller.settings.navigatorWindowSizePreset,
      NavigatorWindowSizePreset.custom,
    );
    expect(controller.settings.navigatorCustomSizePercent, 90);
    expect(controller.settings.navigatorBackgroundColor, 0xFF345678);
    expect(controller.settings.navigatorSidebarColor, 0xFF654321);
    expect(controller.settings.navigatorTextColor, 0xFF00FF00);
    expect(controller.settings.navigatorSecondaryTextColor, 0xFF112233);
    expect(controller.settings.navigatorFontFamily, 'DejaVu Sans');

    final restored = Settings.fromJson(
      GetStorage().read<Map<String, dynamic>>(RpKeysConstants.settingsKey)!,
    );
    expect(restored.navigatorSidebarWidth, 320);
    expect(restored.navigatorOpacityPercent, 75);
    expect(restored.navigatorFontScalePercent, 125);
    expect(restored.navigatorShowDesktop, isFalse);
    expect(restored.navigatorShowDownloads, isTrue);
    expect(restored.navigatorShowVideos, isFalse);
    expect(restored.navigatorShowMusic, isTrue);
    expect(restored.navigatorShowPictures, isFalse);
    expect(restored.navigatorShowDocuments, isFalse);
    expect(restored.navigatorShowSearch, isFalse);
    expect(restored.navigatorShowMountedLocations, isFalse);
    expect(restored.navigatorShowAlbumSection, isFalse);
    expect(restored.navigatorShowUrlSection, isTrue);
    expect(restored.navigatorShowMenuSection, isFalse);
    expect(restored.navigatorShowSubtitleSection, isFalse);
    expect(restored.navigatorShowRemoteSection, isTrue);
    expect(restored.navigatorShowBookmarkSection, isFalse);
    expect(restored.navigatorShowCurrentFileSection, isTrue);
    expect(restored.navigatorShowChapterSection, isFalse);
    expect(restored.navigatorImagePreviewOnHover, isTrue);
    expect(restored.navigatorAutoSkipMatchingChapters, isTrue);
    expect(restored.navigatorChapterSkipKeywords, 'recap\nnews');
    expect(restored.navigatorTileView, isFalse);
    expect(restored.navigatorDetailsView, isFalse);
    expect(restored.navigatorThumbnailView, isTrue);
    expect(
      restored.navigatorWindowSizePreset,
      NavigatorWindowSizePreset.custom,
    );
    expect(restored.navigatorCustomSizePercent, 90);
    expect(restored.navigatorBackgroundColor, 0xFF345678);
    expect(restored.navigatorSidebarColor, 0xFF654321);
    expect(restored.navigatorTextColor, 0xFF00FF00);
    expect(restored.navigatorSecondaryTextColor, 0xFF112233);
    expect(restored.navigatorFontFamily, 'DejaVu Sans');

    await expectLater(
      controller.updateNavigatorPreferences(
        homeDirectory: '',
        sidebarWidth: Settings.maxNavigatorSidebarWidth + 1,
        opacityPercent: 75,
        fontScalePercent: 125,
        showDesktop: false,
        showDownloads: true,
        showVideos: false,
        showMusic: true,
        showPictures: false,
        showDocuments: false,
        showSearch: false,
        showMountedLocations: false,
        showAlbumSection: false,
        showUrlSection: true,
        showMenuSection: false,
        showSubtitleSection: false,
        showRemoteSection: true,
        showBookmarkSection: false,
        showCurrentFileSection: true,
        showChapterSection: false,
        imagePreviewOnHover: true,
        autoSkipMatchingChapters: false,
        chapterSkipKeywords: Settings.defaultNavigatorChapterSkipKeywords,
        tileView: false,
        detailsView: true,
        thumbnailView: false,
        windowSizePreset: NavigatorWindowSizePreset.custom,
        customSizePercent: 90,
        backgroundColor: 0xFF345678,
        sidebarColor: 0xFF654321,
        textColor: 0xFF00FF00,
        secondaryTextColor: 0xFF112233,
        fontFamily: 'DejaVu Sans',
      ),
      throwsRangeError,
    );
    expect(controller.settings.navigatorSidebarWidth, 320);
    await expectLater(
      controller.updateNavigatorPreferences(
        homeDirectory: '',
        sidebarWidth: 320,
        opacityPercent: 75,
        fontScalePercent: 125,
        showDesktop: false,
        showDownloads: true,
        showVideos: false,
        showMusic: true,
        showPictures: false,
        showDocuments: false,
        showSearch: false,
        showMountedLocations: false,
        showAlbumSection: false,
        showUrlSection: true,
        showMenuSection: false,
        showSubtitleSection: false,
        showRemoteSection: true,
        showBookmarkSection: false,
        showCurrentFileSection: true,
        showChapterSection: false,
        imagePreviewOnHover: true,
        autoSkipMatchingChapters: false,
        chapterSkipKeywords: Settings.defaultNavigatorChapterSkipKeywords,
        tileView: false,
        detailsView: true,
        thumbnailView: false,
        windowSizePreset: NavigatorWindowSizePreset.custom,
        customSizePercent: Settings.maxNavigatorCustomSizePercent + 1,
        backgroundColor: 0xFF345678,
        sidebarColor: 0xFF654321,
        textColor: 0xFF00FF00,
        secondaryTextColor: 0xFF112233,
        fontFamily: 'DejaVu Sans',
      ),
      throwsRangeError,
    );
    await expectLater(
      controller.updateNavigatorPreferences(
        homeDirectory: '',
        sidebarWidth: 320,
        opacityPercent: 75,
        fontScalePercent: 125,
        showDesktop: false,
        showDownloads: true,
        showVideos: false,
        showMusic: true,
        showPictures: false,
        showDocuments: false,
        showSearch: false,
        showMountedLocations: false,
        showAlbumSection: false,
        showUrlSection: true,
        showMenuSection: false,
        showSubtitleSection: false,
        showRemoteSection: true,
        showBookmarkSection: false,
        showCurrentFileSection: true,
        showChapterSection: false,
        imagePreviewOnHover: true,
        autoSkipMatchingChapters: false,
        chapterSkipKeywords: Settings.defaultNavigatorChapterSkipKeywords,
        tileView: false,
        detailsView: true,
        thumbnailView: false,
        windowSizePreset: NavigatorWindowSizePreset.custom,
        customSizePercent: 90,
        backgroundColor: 0xFF345678,
        sidebarColor: 0xFF654321,
        textColor: 0xFF00FF00,
        secondaryTextColor: 0xFF112233,
        fontFamily: List.filled(
          Settings.maxNavigatorFontFamilyLength + 1,
          'x',
        ).join(),
      ),
      throwsRangeError,
    );

    final invalid = Settings.fromJson({
      RpKeysConstants.navigatorSidebarWidthKey:
          Settings.minNavigatorSidebarWidth - 1,
      RpKeysConstants.navigatorOpacityPercentKey: 'invalid',
      RpKeysConstants.navigatorFontScalePercentKey:
          Settings.maxNavigatorFontScalePercent + 1,
    });
    expect(
      invalid.navigatorSidebarWidth,
      Settings.minNavigatorSidebarWidth,
    );
    expect(
      invalid.navigatorOpacityPercent,
      Settings.defaultNavigatorOpacityPercent,
    );
    expect(
      invalid.navigatorFontScalePercent,
      Settings.maxNavigatorFontScalePercent,
    );
  });

  test('video shortcuts do not collide with existing modified shortcuts', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyW,
        action: 'decrease_video_brightness',
      ),
      'decrease_video_brightness',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyW,
        action: 'open_analog_tv',
      ),
      'open_analog_tv',
    );
    controller.keyBindings.remove('open_device_settings');
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyD,
        action: 'open_device_settings',
      ),
      isNull,
    );
  });

  test('subtitle cycling uses its remappable Alt+L binding', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyL,
        action: 'cycle_subtitle_track',
      ),
      'cycle_subtitle_track',
    );
  });

  test('video deinterlacing uses a distinct remappable Ctrl+I binding', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyI,
        action: 'toggle_video_deinterlace',
      ),
      'toggle_video_deinterlace',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyI,
        action: 'decrease_video_hue',
      ),
      'decrease_video_hue',
    );
  });

  test(
    'system volume increase keeps a distinct remappable Ctrl+Alt+Shift chord',
    () {
      final controller = KeyboardPreferencesController()
        ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

      expect(
        controller.getActionForKey(
          LogicalKeyboardKey.arrowUp,
          action: 'increase_system_volume',
        ),
        'increase_system_volume',
      );
      expect(
        controller.getActionForKey(
          LogicalKeyboardKey.arrowUp,
          action: 'volume_up',
        ),
        'volume_up',
      );
    },
  );

  test('Ctrl+F12 is the remappable Menu Navigator shortcut', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f12,
        action: 'open_menu_navigator',
      ),
      'open_menu_navigator',
    );
  });

  test('main menu shortcuts keep their modifier-specific bindings', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f4,
        action: 'close_playback',
      ),
      'close_playback',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f4,
        action: 'capture_pip_area2',
      ),
      'capture_pip_area2',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f6,
        action: 'toggle_playlist_window',
      ),
      'toggle_playlist_window',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f1,
        action: 'open_about',
      ),
      'open_about',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f1,
        action: 'select_capture_area1',
      ),
      'select_capture_area1',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.f1,
        action: 'open_playback_system_info',
      ),
      'open_playback_system_info',
    );
  });

  test('playlist removal shortcuts keep Delete modifiers distinct', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.delete,
        action: 'remove_selected_playlist_items',
      ),
      'remove_selected_playlist_items',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.delete,
        action: 'remove_unselected_playlist_items',
      ),
      'remove_unselected_playlist_items',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.delete,
        action: 'remove_all_playlist_items',
      ),
      'remove_all_playlist_items',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.delete,
        action: 'delete_and_skip',
      ),
      'delete_and_skip',
    );
  });

  test('Ctrl+T cleanup is remappable without colliding with plain T', () {
    final controller = KeyboardPreferencesController()
      ..keyBindings.addAll(KeyboardPreferencesController.defaultBindings);

    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyT,
        action: 'remove_missing_playlist_items',
      ),
      'remove_missing_playlist_items',
    );
    expect(
      controller.getActionForKey(
        LogicalKeyboardKey.keyT,
        action: 'increase_video_contrast',
      ),
      'increase_video_contrast',
    );
  });

  test('capture and PIP settings persist with usable defaults', () {
    final defaults = Settings.fromJson({});
    expect(defaults.capturePipEnabled, isFalse);
    expect(defaults.capturePipPrimaryArea, 1);
    expect(defaults.capturePipSizePercent, 50);
    expect(defaults.capturePipHorizontalPosition, 50);
    expect(defaults.capturePipVerticalPosition, 50);

    final restored = Settings.fromJson(
      Settings(
        captureArea1X: 10,
        captureArea1Y: 20,
        captureArea1Width: 300,
        captureArea1Height: 200,
        captureArea2X: 400,
        captureArea2Y: 50,
        captureArea2Width: 100,
        captureArea2Height: 80,
        captureOutputDirectory: '/tmp/captures',
        capturePipEnabled: true,
        capturePipPrimaryArea: 2,
        capturePipSizePercent: 40,
        capturePipHorizontalPosition: 75,
        capturePipVerticalPosition: 25,
      ).toJson(),
    );
    expect(restored.captureArea1X, 10);
    expect(restored.captureArea1Y, 20);
    expect(restored.captureArea1Width, 300);
    expect(restored.captureArea1Height, 200);
    expect(restored.captureArea2X, 400);
    expect(restored.captureArea2Y, 50);
    expect(restored.captureArea2Width, 100);
    expect(restored.captureArea2Height, 80);
    expect(restored.captureOutputDirectory, '/tmp/captures');
    expect(restored.capturePipEnabled, isTrue);
    expect(restored.capturePipPrimaryArea, 2);
    expect(restored.capturePipSizePercent, 40);
    expect(restored.capturePipHorizontalPosition, 75);
    expect(restored.capturePipVerticalPosition, 25);
  });

  test('video frame sequence settings default, persist, and validate', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoFrameSequenceCount, 5);
    expect(defaults.videoFrameSequenceIntervalMs, 700);
    expect(
      defaults.videoFrameSequenceIntervalMode,
      VideoFrameSequenceIntervalMode.milliseconds,
    );
    expect(defaults.videoFrameSequenceIntervalFrames, 30);
    expect(defaults.videoFrameSequenceFilenameTemplate, '');

    final restored = Settings.fromJson(
      Settings(
        videoFrameSequenceCount: 10,
        videoFrameSequenceIntervalMs: 250,
        videoFrameSequenceIntervalMode: VideoFrameSequenceIntervalMode.frames,
        videoFrameSequenceIntervalFrames: 12,
        videoFrameSequenceFilenameTemplate: '{media}-{index}',
      ).toJson(),
    );
    expect(restored.videoFrameSequenceCount, 10);
    expect(restored.videoFrameSequenceIntervalMs, 250);
    expect(
      restored.videoFrameSequenceIntervalMode,
      VideoFrameSequenceIntervalMode.frames,
    );
    expect(restored.videoFrameSequenceIntervalFrames, 12);
    expect(restored.videoFrameSequenceFilenameTemplate, '{media}-{index}');

    final invalid = Settings.fromJson({
      RpKeysConstants.videoFrameSequenceCountKey: 4.5,
      RpKeysConstants.videoFrameSequenceIntervalMsKey: 'invalid',
      RpKeysConstants.videoFrameSequenceIntervalModeKey: 'unsupported',
      RpKeysConstants.videoFrameSequenceIntervalFramesKey: 0,
      RpKeysConstants.videoFrameSequenceFilenameTemplateKey: '{unknown}',
    });

    expect(invalid.videoFrameSequenceCount, 5);
    expect(invalid.videoFrameSequenceIntervalMs, 700);
    expect(
      invalid.videoFrameSequenceIntervalMode,
      VideoFrameSequenceIntervalMode.milliseconds,
    );
    expect(invalid.videoFrameSequenceIntervalFrames, 1);
    expect(invalid.videoFrameSequenceFilenameTemplate, '');
  });

  test('thumbnail sheet layout defaults and persists with validation', () {
    final defaults = Settings.fromJson({});
    expect(defaults.videoThumbnailSheetWidth, 1472);
    expect(defaults.videoThumbnailSheetColumns, 3);
    expect(defaults.videoThumbnailSheetMargin, 8);
    expect(defaults.videoThumbnailSheetShowTimestamps, isTrue);

    final restored = Settings.fromJson(
      Settings(
        videoThumbnailSheetWidth: 1200,
        videoThumbnailSheetColumns: 4,
        videoThumbnailSheetMargin: 12,
        videoThumbnailSheetShowTimestamps: false,
      ).toJson(),
    );
    expect(restored.videoThumbnailSheetWidth, 1200);
    expect(restored.videoThumbnailSheetColumns, 4);
    expect(restored.videoThumbnailSheetMargin, 12);
    expect(restored.videoThumbnailSheetShowTimestamps, isFalse);

    final invalid = Settings.fromJson({
      RpKeysConstants.videoThumbnailSheetWidthKey: 320,
      RpKeysConstants.videoThumbnailSheetColumnsKey: 6,
      RpKeysConstants.videoThumbnailSheetMarginKey: 64,
    });
    expect(invalid.videoThumbnailSheetWidth, 1472);
    expect(invalid.videoThumbnailSheetColumns, 3);
    expect(invalid.videoThumbnailSheetMargin, 8);
  });

  test('video frame image format defaults and persists safely', () {
    expect(
      Settings.fromJson({}).videoFrameImageFormat,
      VideoFrameImageFormat.png,
    );
    final restored = Settings(
      videoFrameImageFormat: VideoFrameImageFormat.webp,
    ).toJson();
    expect(
      Settings.fromJson(restored).videoFrameImageFormat,
      VideoFrameImageFormat.webp,
    );
    expect(
      Settings.fromJson({
        RpKeysConstants.videoFrameImageFormatKey: 'unsupported',
      }).videoFrameImageFormat,
      VideoFrameImageFormat.png,
    );
    expect(VideoFrameImageFormat.jpeg.fileExtension, 'jpg');
    expect(VideoFrameImageFormat.bmp.fileExtension, 'bmp');
    expect(VideoFrameImageFormat.webp.fileExtension, 'webp');
  });

  test('remote connection port defaults track protocol and SSL settings', () {
    final controller = PlaylistController();
    addTearDown(controller.onClose);

    controller.updateRemoteProtocol('webdav');
    expect(controller.remotePort.value, 80);

    controller.updateRemoteUseSsl(true);
    expect(controller.remotePort.value, 443);

    controller.remotePort.value = 8443;
    controller.remotePortController.text = '8443';
    controller.updateRemoteUseSsl(false);
    expect(controller.remotePort.value, 8443);
  });

  test('About dialog exposes application metadata and localized actions', () {
    final translations = AppTranslations().keys;
    expect(AppInfo.appName, 'ReinPlayer');
    expect(AppInfo.version, '1.1.0');
    expect(AppInfo.repository, startsWith('https://github.com/'));
    expect(
      translations['en_US']![LocaleKeys.aboutViewLicense],
      'License',
    );
    expect(
      translations['id']![LocaleKeys.aboutCopyInfo],
      'Salin info aplikasi',
    );
  });

  test('Open, Tools, and Control Panel labels are localized', () {
    final translations = AppTranslations().keys;

    expect(
      translations['en_US']![LocaleKeys.menuControlPanel],
      'Control Panel',
    );
    expect(
      translations['id']![LocaleKeys.menuControlPanel],
      'Panel Kontrol',
    );
    expect(
      translations['en_US']![LocaleKeys.controlPanelVolume],
      'Volume',
    );
    expect(
      translations['id']![LocaleKeys.controlPanelPlaybackSpeed],
      'Kecepatan pemutaran',
    );
    expect(
      translations['en_US']![LocaleKeys.controlPanelMoveSubtitleUp],
      'Move subtitle up',
    );
    expect(
      translations['id']![LocaleKeys.controlPanelMoveSubtitleRight],
      'Geser subtitle ke kanan',
    );
    expect(
      translations['en_US']![LocaleKeys.menuCopyVideoFrameToClipboard],
      'Copy Video Frame to Clipboard',
    );
    expect(
      translations['id']![LocaleKeys.menuCopyVideoFrameToClipboard],
      'Salin Bingkai Video ke Clipboard',
    );
    expect(
      translations['en_US']![LocaleKeys.menuVideoFrameImageFormat],
      'Video Frame Image Format',
    );
    expect(
      translations['id']![LocaleKeys.videoFrameImageFormatWebp],
      'WebP (FFmpeg)',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenRemote],
      'Open Remote Storage',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenRemote],
      'Buka Penyimpanan Jarak Jauh',
    );
    expect(
      translations['id']![LocaleKeys.remotePort],
      'Port',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenDigitalTv],
      'Open Digital TV (DVB)',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenDigitalTv],
      'Buka TV Digital (DVB)',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdBrowserWindow],
      'Browser Window',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdOpenControlPanel],
      'Open Control Panel',
    );
    expect(
      translations['id']![LocaleKeys.kbdOpenControlPanel],
      'Buka Panel Kontrol',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdAddCurrentItemToFavorites],
      'Add Current Item to Favorites',
    );
    expect(
      translations['id']![LocaleKeys.kbdAddCurrentFolderToFavorites],
      'Tambahkan Folder Saat Ini ke Favorit',
    );
    expect(
      translations['id']![LocaleKeys.kbdBrowserWindow],
      'Jendela Browser',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdScreenCaptureSettings],
      'Screen Capture Settings',
    );
    expect(
      translations['id']![LocaleKeys.kbdScreenCaptureSettings],
      'Pengaturan Tangkapan Layar',
    );
    expect(
      translations['id']![LocaleKeys.menuBrowserWindow],
      'Jendela Browser',
    );
    expect(
      translations['id']![LocaleKeys.menuScreenCaptureSettings],
      'Pengaturan Tangkapan Layar',
    );
    expect(
      translations['en_US']![LocaleKeys.menuSelectCaptureArea1],
      'Set Capture 1 Area...',
    );
    expect(
      translations['id']![LocaleKeys.menuCapturePipArea2],
      'PIP Layar Utama: Area Tangkapan 2',
    );
    expect(
      translations['en_US']![LocaleKeys.kbdCapturePipArea1],
      'Set PIP Primary to Capture Area 1',
    );
    expect(
      translations['id']![LocaleKeys.kbdCapturePipArea2],
      'Atur Area Tangkapan 2 sebagai Utama PIP',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenIptv],
      'Open IPTV',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenIptv],
      'Buka IPTV',
    );
    expect(
      translations['en_US']![LocaleKeys.menuOpenDvdIso],
      'Open DVD ISO...',
    );
    expect(
      translations['id']![LocaleKeys.menuOpenBluRayIso],
      'Buka ISO Blu-ray...',
    );
    expect(translations['en_US']![LocaleKeys.menuVideo], 'Video');
    expect(
      translations['id']![LocaleKeys.menuDecreaseBrightness],
      'Kurangi Kecerahan 1%',
    );
    expect(
      translations['id']![LocaleKeys.kbdToggleVideoColorControls],
      'Nonaktifkan/Pulihkan Kontrol Warna',
    );
    expect(
      translations['en_US']![LocaleKeys.openUrlStoreOnlyEntered],
      'Store only URLs entered here (not URLs played from playlists)',
    );
    expect(
      translations['id']![LocaleKeys.openUrlStoreOnlyEntered],
      'Simpan hanya URL yang dimasukkan di sini (bukan dari daftar putar)',
    );
    expect(
      translations['en_US']![LocaleKeys.navigatorSettings],
      'Navigator Settings',
    );
    expect(
      translations['id']![LocaleKeys.navigatorSettings],
      'Pengaturan Penjelajah',
    );
  });
}
