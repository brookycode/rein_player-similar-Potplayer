import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_bookmark.dart';
import 'package:rein_player/features/playback/helpers/bookmark_pbf_storage.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

class BookmarkController extends GetxController {
  static BookmarkController get to => Get.find();

  final storage = RpLocalStorage();
  final _pbfStorage = const BookmarkPbfStorage();

  // Current video's bookmarks
  final RxList<VideoBookmark> bookmarks = <VideoBookmark>[].obs;

  // UI visibility
  final isBookmarkOverlayVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Load bookmarks when controller initializes
    final currentVideo = VideoAndControlController.to.currentVideo.value;
    if (currentVideo != null) {
      unawaited(loadBookmarksForVideo(currentVideo.location));
    }
  }

  /// Add a bookmark at the current playback position
  Future<void> addBookmark({String? customName}) async {
    try {
      final video = VideoAndControlController.to.currentVideo.value;
      final position = ControlsController.to.videoPosition.value;

      if (video == null) {
        RpSnackbar.warning(message: LocaleKeys.noVideoPlaying.tr);
        return;
      }

      if (position == null) {
        RpSnackbar.warning(message: LocaleKeys.snackUnableGetPosition.tr);
        return;
      }

      final timestamp = position.inSeconds;

      // Check if bookmark already exists at this exact timestamp
      final existingBookmark = bookmarks.firstWhereOrNull(
        (b) => b.timestampMilliseconds == position.inMilliseconds,
      );

      if (existingBookmark != null) {
        RpSnackbar.info(
          message: LocaleKeys.snackBookmarkExists.trArgsFmt([
            existingBookmark.formattedTimestamp,
          ]),
        );
        return;
      }

      if (customName == null &&
          SettingsController.to.settings.promptBeforeAddingBookmark) {
        customName = await _promptForBookmarkName();
        if (customName == null) return;
      }

      // Create new bookmark
      final bookmark = VideoBookmark(
        timestamp: timestamp,
        timestampMilliseconds: position.inMilliseconds,
        name: customName ?? '',
        sortOrder: bookmarks.isEmpty
            ? 0
            : bookmarks
                      .map((bookmark) => bookmark.sortOrder)
                      .reduce(
                        (first, second) => first > second ? first : second,
                      ) +
                  1,
      );

      // Add to current list
      bookmarks.add(bookmark);

      bookmarks.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      await _saveBookmarksToStorage(video.location);

      RpSnackbar.success(
        title: LocaleKeys.snackBookmarkAdded.tr,
        message: LocaleKeys.snackBookmarkAddedMsg.trArgsFmt([
          bookmark.formattedTimestamp,
        ]),
      );
    } catch (e) {
      RpSnackbar.error(message: LocaleKeys.snackFailedAddBookmark.tr);
    }
  }

  /// Delete a bookmark by index
  Future<void> deleteBookmark(int index) async {
    try {
      if (index < 0 || index >= bookmarks.length) return;

      final bookmark = bookmarks[index];
      bookmarks.removeAt(index);

      final video = VideoAndControlController.to.currentVideo.value;
      if (video != null) {
        await _saveBookmarksToStorage(video.location);
      }

      RpSnackbar.success(
        title: LocaleKeys.snackBookmarkDeleted.tr,
        message: LocaleKeys.snackBookmarkDeletedMsg.trArgsFmt([
          bookmark.formattedTimestamp,
        ]),
      );
    } catch (e) {
      RpSnackbar.error(message: LocaleKeys.snackFailedDeleteBookmark.tr);
    }
  }

  /// Update bookmark name
  Future<void> updateBookmarkName(int index, String name) async {
    try {
      if (index < 0 || index >= bookmarks.length) return;

      final oldBookmark = bookmarks[index];
      bookmarks[index] = oldBookmark.copyWith(name: name);

      final video = VideoAndControlController.to.currentVideo.value;
      if (video != null) {
        await _saveBookmarksToStorage(video.location);
      }
    } catch (e) {
      RpSnackbar.error(message: LocaleKeys.snackFailedUpdateBookmarkName.tr);
    }
  }

  /// Load bookmarks for a specific video
  Future<void> loadBookmarksForVideo(String videoPath) async {
    try {
      if (SettingsController.to.settings.bookmarkPbfStorage) {
        final pbfBookmarks = await _pbfStorage.read(videoPath);
        if (pbfBookmarks != null) {
          bookmarks.assignAll(pbfBookmarks);
          return;
        }
      }
      final allBookmarks = storage.readData<Map>(
        RpKeysConstants.videoBookmarksKey,
      );
      if (allBookmarks == null) {
        bookmarks.clear();
        return;
      }

      final videoBookmarks = allBookmarks[videoPath] as List?;
      if (videoBookmarks == null || videoBookmarks.isEmpty) {
        bookmarks.clear();
        return;
      }

      // Parse bookmarks from JSON
      final parsedBookmarks = videoBookmarks
          .map((json) => VideoBookmark.fromJson(json as Map<String, dynamic>))
          .toList();

      parsedBookmarks.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      bookmarks.value = parsedBookmarks;
    } catch (error) {
      bookmarks.clear();
      RpSnackbar.error(
        message: LocaleKeys.bookmarkLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  /// Jump to the next bookmark
  Future<void> jumpToNextBookmark() async {
    if (bookmarks.isEmpty) {
      RpSnackbar.info(message: LocaleKeys.snackNoBookmarksAvailable.tr);
      return;
    }

    final currentPosition =
        ControlsController.to.videoPosition.value?.inMilliseconds ?? 0;
    final chronologicalBookmarks = List<VideoBookmark>.of(bookmarks)
      ..sort(
        (first, second) =>
            first.timestampMilliseconds.compareTo(second.timestampMilliseconds),
      );

    // Find the next bookmark after current position
    VideoBookmark? nextBookmark;

    for (final bookmark in chronologicalBookmarks) {
      if (bookmark.timestampMilliseconds > currentPosition) {
        nextBookmark = bookmark;
        break;
      }
    }

    // If no bookmark found after current position, wrap to first
    if (nextBookmark == null) {
      nextBookmark = chronologicalBookmarks.first;
      RpSnackbar.info(
        message: LocaleKeys.snackJumpedFirstBookmark.trArgsFmt([
          nextBookmark.formattedTimestamp,
        ]),
      );
    } else {
      RpSnackbar.info(
        message: LocaleKeys.snackJumpedBookmark.trArgsFmt([
          nextBookmark.formattedTimestamp,
        ]),
      );
    }

    await _jumpToBookmark(nextBookmark);
  }

  /// Jump to the previous bookmark
  Future<void> jumpToPreviousBookmark() async {
    if (bookmarks.isEmpty) {
      RpSnackbar.info(message: LocaleKeys.snackNoBookmarksAvailable.tr);
      return;
    }

    final currentPosition =
        ControlsController.to.videoPosition.value?.inSeconds ?? 0;
    final chronologicalBookmarks = List<VideoBookmark>.of(bookmarks)
      ..sort((first, second) => first.timestamp.compareTo(second.timestamp));

    // Find the previous bookmark before current position
    VideoBookmark? prevBookmark;

    for (int i = chronologicalBookmarks.length - 1; i >= 0; i--) {
      if (chronologicalBookmarks[i].timestamp < currentPosition - 2) {
        prevBookmark = chronologicalBookmarks[i];
        break;
      }
    }

    // If no bookmark found before current position, wrap to last
    if (prevBookmark == null) {
      prevBookmark = chronologicalBookmarks.last;
      RpSnackbar.info(
        message: LocaleKeys.snackJumpedLastBookmark.trArgsFmt([
          prevBookmark.formattedTimestamp,
        ]),
      );
    } else {
      RpSnackbar.info(
        message: LocaleKeys.snackJumpedBookmark.trArgsFmt([
          prevBookmark.formattedTimestamp,
        ]),
      );
    }

    await _jumpToBookmark(prevBookmark);
  }

  /// Jump to a specific bookmark by index
  Future<void> jumpToBookmark(int index) async {
    if (index < 0 || index >= bookmarks.length) return;

    final bookmark = bookmarks[index];
    await _jumpToBookmark(bookmark);

    RpSnackbar.info(
      message: LocaleKeys.snackJumpedToTime.trArgsFmt([
        bookmark.formattedTimestamp,
      ]),
    );
  }

  /// Toggle bookmark overlay visibility
  void toggleBookmarkOverlay() {
    isBookmarkOverlayVisible.value = !isBookmarkOverlayVisible.value;
  }

  /// Clear all bookmarks for a video
  Future<void> clearBookmarksForVideo(String videoPath) async {
    try {
      final allBookmarks =
          storage.readData<Map>(RpKeysConstants.videoBookmarksKey) ?? {};
      allBookmarks.remove(videoPath);
      await storage.saveData(RpKeysConstants.videoBookmarksKey, allBookmarks);

      // If it's the current video, clear the list
      final currentVideo = VideoAndControlController.to.currentVideo.value;
      if (currentVideo?.location == videoPath) {
        bookmarks.clear();
      }
      if (SettingsController.to.settings.bookmarkPbfStorage &&
          _pbfStorage.filePathForMedia(videoPath) != null) {
        await _pbfStorage.write(videoPath, const []);
      }

      RpSnackbar.success(
        title: LocaleKeys.snackBookmarksCleared.tr,
        message: LocaleKeys.snackBookmarksClearedMsg.tr,
      );
    } catch (e) {
      RpSnackbar.error(message: LocaleKeys.snackFailedClearBookmarks.tr);
    }
  }

  /// Save bookmarks to storage
  Future<void> _saveBookmarksToStorage(String videoPath) async {
    try {
      final allBookmarks =
          storage.readData<Map>(RpKeysConstants.videoBookmarksKey) ?? {};

      // Convert bookmarks to JSON
      final bookmarksJson = bookmarks.map((b) => b.toJson()).toList();

      allBookmarks[videoPath] = bookmarksJson;
      await storage.saveData(RpKeysConstants.videoBookmarksKey, allBookmarks);
      if (SettingsController.to.settings.bookmarkPbfStorage &&
          _pbfStorage.filePathForMedia(videoPath) != null) {
        await _pbfStorage.write(videoPath, bookmarks);
      }
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.bookmarkSaveFailed.trParams({
          'error': error.toString(),
        }),
      );
      rethrow;
    }
  }

  Future<void> _jumpToBookmark(VideoBookmark bookmark) async {
    await ControlsController.to.seekTo(
      Duration(milliseconds: bookmark.timestampMilliseconds),
    );
    if (!SettingsController.to.settings.deleteBookmarkAfterJump) return;
    final index = bookmarks.indexOf(bookmark);
    if (index < 0) return;
    bookmarks.removeAt(index);
    final location = VideoAndControlController.to.currentVideo.value?.location;
    if (location != null) await _saveBookmarksToStorage(location);
  }

  Future<String?> _promptForBookmarkName() async {
    final controller = TextEditingController();
    final result = await Get.dialog<String>(
      AlertDialog(
        title: Text(LocaleKeys.bookmarkEnterName.tr),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: LocaleKeys.bookmarkEnterName.tr,
          ),
          onSubmitted: (_) => Get.back(result: controller.text),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: Text(LocaleKeys.cancel.tr)),
          FilledButton(
            onPressed: () => Get.back(result: controller.text),
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    controller.dispose();
    return result?.trim();
  }
}
