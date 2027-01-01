import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/playlist_type_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_sizes.dart';
import 'package:rein_player/utils/extensions/media_extensions.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/core/native_window_manager.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:path/path.dart' as p;

class WindowController extends GetxController {
  static WindowController get to => Get.find();

  final storage = RpLocalStorage();

  Rx<Size> currentWindowSize = Size.zero.obs;
  RxBool isWindowLoaded = false.obs;
  RxBool isDraggingOnWindow = false.obs;
  bool _pausedForWindowState = false;
  Timer? _windowStateSaveTimer;
  static const MethodChannel _nativeChannel = MethodChannel(
    'rein_player/native_playback',
  );

  @override
  void onInit() {
    _nativeChannel.setMethodCallHandler((call) async {
      if (call.method == 'onNativeDragDone') {
        final paths = (call.arguments as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList();
        if (paths.isNotEmpty) {
          await onWindowDrop(paths);
        }
      }
    });
    super.onInit();
  }

  Future<void> onWindowDrop(List<String> files) async {
    try {
      PlaylistTypeController.to.dropItems.value = files;
      List<PlaylistItem> mediaFiles = [];

      final PlaylistType playlistType =
          PlaylistTypeController.to.playlistType.value;

      for (final path in files) {
        if (!RpMediaHelper.isPlaylistItemSupportedAndNotSubtitle(path)) {
          continue;
        }
        final bool isDir = await FileSystemEntity.isDirectory(path);

        if (playlistType == PlaylistType.potPlayerPlaylistType && isDir) {
          final List<PlaylistItem> flattenPlaylistItem =
              await RpMediaHelper.flattenDropItemsFromDirectory(path);
          mediaFiles.addAll(flattenPlaylistItem);
        } else {
          mediaFiles.add(
            PlaylistItem(
              name: p.basename(path),
              location: path,
              isDirectory: isDir,
              type: RpMediaHelper.getPlaylistItemType(path),
            ),
          );
        }
      }

      final shouldClear =
          SettingsController.to.settings.playlistLoadBehavior ==
          PlaylistLoadBehavior.clearAndReplace;
      AlbumContentController.to.addItemsToPlaylistContent(
        mediaFiles,
        clearBefore: shouldClear,
      );

      /// load the first video
      final firstVideo = mediaFiles.firstWhereOrNull(
        (media) => !media.isDirectory,
      );
      final directory = mediaFiles.firstWhereOrNull(
        (media) => media.isDirectory,
      );
      if (firstVideo != null) {
        await VideoAndControlController.to.loadVideoFromUrl(
          firstVideo.toVideoOrAudioItem(),
        );
        await AlbumController.to.setDefaultAlbum(
          firstVideo.location,
          currentItemToPlay: firstVideo.location,
        );
        // WindowActionsController.to.maximizeWindow();
      } else if (directory != null) {
        await AlbumController.to.setDefaultAlbum(
          directory.location,
          makeDirectoryPath: false,
        );
        await AlbumContentController.to.loadDirectory(directory.location);
      }
    } catch (e) {
      //do nothing
    }
  }

  void onWindowResize() async {
    await checkIfWindowIsLoaded();
    _scheduleWindowStateSave();
  }

  void onWindowMaximize() {
    _scheduleWindowStateSave();
  }

  void onWindowUnmaximize() {
    _scheduleWindowStateSave();
  }

  void onWindowClose() {
    if (Platform.isLinux && SettingsController.to.settings.trayIconEnabled) {
      unawaited(windowManager.hide());
    }
  }

  Future<void> persistCurrentWindowState() async {
    if (!SettingsController.to.settings.restoreLastWindowState) return;
    final maximized = await windowManager.isMaximized();
    final size = maximized ? null : await windowManager.getSize();
    await SettingsController.to.updateLastWindowState(
      width: size?.width,
      height: size?.height,
      maximized: maximized,
    );
  }

  void _scheduleWindowStateSave() {
    if (!SettingsController.to.settings.restoreLastWindowState) return;
    _windowStateSaveTimer?.cancel();
    _windowStateSaveTimer = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(_persistWindowStateSafely()),
    );
  }

  Future<void> _persistWindowStateSafely() async {
    try {
      await persistCurrentWindowState();
    } on Exception catch (error) {
      DeveloperLogController.to.log(
        'Could not save the last window state: $error',
      );
    }
  }

  Future<void> checkIfWindowIsLoaded() async {
    currentWindowSize.value = await windowManager.getSize();

    final sizeToCompareWith = AlbumController.to.isMediaInDefaultAlbumLocation()
        ? RpSizes.initialVideoLoadedAppWidowSize
        : RpSizes.initialAppWindowSize;
    isWindowLoaded.value =
        currentWindowSize.value.width >= sizeToCompareWith.width;
  }

  Future<void> _pauseForWindowState({required bool enabled}) async {
    if (!enabled ||
        _pausedForWindowState ||
        !Get.isRegistered<VideoAndControlController>() ||
        !VideoAndControlController.to.isVideoPlaying.value) {
      return;
    }

    _pausedForWindowState = true;
    try {
      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        await VideoAndControlController.to.videoPlayerController.player.pause();
      } else {
        await NativePlaybackBackendController.to.pause();
      }
    } on Exception catch (error) {
      _pausedForWindowState = false;
      DeveloperLogController.to.log(
        'Could not pause playback for a window state change: $error',
      );
      RpSnackbar.error(
        message: LocaleKeys.preferencesWindowPauseFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  void onWindowMinimize() {
    unawaited(
      _pauseForWindowState(
        enabled: SettingsController.to.settings.pauseOnWindowMinimize,
      ),
    );
  }

  void onWindowBlur() {
    unawaited(
      _pauseForWindowState(
        enabled: SettingsController.to.settings.pauseOnWindowFocusLost,
      ),
    );
  }

  void onWindowRestore() {
    _pausedForWindowState = false;
  }

  void onWindowFocus() {
    _pausedForWindowState = false;
  }

  @override
  void onClose() {
    _windowStateSaveTimer?.cancel();
    super.onClose();
  }

  void onWindowEnterFullScreen() {
    WindowActionsController.to.isFullScreenMode.value = true;
  }

  void onWindowLeaveFullScreen() {
    WindowActionsController.to.isFullScreenMode.value = false;
  }
}
