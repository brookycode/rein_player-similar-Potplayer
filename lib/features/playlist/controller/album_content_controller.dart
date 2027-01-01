import 'dart:async';
import 'dart:io';

import 'package:rein_player/core/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/controller/remote_playlist_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_filter.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/playlist/models/playlist_sort.dart';
import 'package:rein_player/utils/constants/rp_extensions.dart';
import 'package:rein_player/utils/extensions/media_extensions.dart';
import 'package:rein_player/utils/helpers/duration_helper.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class AlbumContentController extends GetxController {
  static AlbumContentController get to => Get.find();

  final RxList<PlaylistItem> currentContent = <PlaylistItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool canNavigateBack = false.obs;
  final RxBool isReadOnly = false.obs;
  final Rx<PlaylistSortCriterion> sortCriterion =
      PlaylistSortCriterion.name.obs;
  final RxBool sortAscending = true.obs;
  final RxBool isPlaylistSearchVisible = false.obs;
  final RxString playlistSearchQuery = ''.obs;
  final RxBool isPlaylistSelectionMode = false.obs;
  final RxSet<String> selectedLocations = <String>{}.obs;
  final TextEditingController playlistSearchController =
      TextEditingController();

  final List<String> _navigationStack = [];

  // Keyboard navigation properties
  // -1 means no selection
  final RxInt selectedIndex = (-1).obs;
  final RxInt lastNavigationIndex = (-1).obs;
  final RxBool isKeyboardNavigating = false.obs;
  final ScrollController scrollController = ScrollController();
  Timer? _selectionTimer;
  int _sortRequestId = 0;

  List<PlaylistItem> get visibleContent =>
      filterPlaylistItems(currentContent, playlistSearchQuery.value);

  void togglePlaylistSearch() {
    if (isPlaylistSearchVisible.value) {
      clearPlaylistSearch();
      isPlaylistSearchVisible.value = false;
    } else {
      isPlaylistSearchVisible.value = true;
    }
  }

  void updatePlaylistSearch(String query) {
    playlistSearchQuery.value = query;
  }

  void clearPlaylistSearch() {
    playlistSearchController.clear();
    playlistSearchQuery.value = '';
  }

  void togglePlaylistSelectionMode() {
    isPlaylistSelectionMode.toggle();
    clearPlaylistSelection();
  }

  void toggleItemSelection(String location) {
    if (!isPlaylistSelectionMode.value) return;
    if (!selectedLocations.add(location)) {
      selectedLocations.remove(location);
    }
  }

  void selectAllVisibleItems() {
    selectedLocations.addAll(visibleContent.map((item) => item.location));
  }

  void invertVisibleItemSelection() {
    for (final item in visibleContent) {
      if (!selectedLocations.add(item.location)) {
        selectedLocations.remove(item.location);
      }
    }
  }

  void clearPlaylistSelection() {
    selectedLocations.clear();
  }

  void _syncInternalPlaylistSafely() {
    if (Get.isRegistered<AlbumController>()) {
      unawaited(AlbumController.to.syncInternalPlaylistItems());
    }
  }

  Future<void> _syncInternalPlaylistSafelyAsync() async {
    if (Get.isRegistered<AlbumController>()) {
      await _syncInternalPlaylistSafelyAsync();
    }
  }

  Future<int> addLocalFilesToCurrentPlaylist() async {
    final result = await FilePicker.pickFiles(type: FileType.any);
    final items = result
        .map((file) => file.path)
        .whereType<String>()
        .where(RpMediaHelper.isPlaylistItemSupportedAndNotSubtitle)
        .map(
          (location) => PlaylistItem(
            name: path.basename(location),
            location: location,
            isDirectory: false,
            type: RpMediaHelper.getPlaylistItemType(location),
          ),
        )
        .toList();
    final before = currentContent.length;
    addItemsToPlaylistContent(items);
    if (currentContent.length != before) {
      await _syncInternalPlaylistSafelyAsync();
    }
    return currentContent.length - before;
  }

  Future<int> addLocalFolderToCurrentPlaylist() async {
    final folder = await FilePicker.getDirectoryPath();
    if (folder == null || folder.isEmpty) return 0;
    final before = currentContent.length;
    await loadDirectory(folder);
    await _syncInternalPlaylistSafelyAsync();
    return currentContent.length - before;
  }

  int copySelectedLocationsToClipboard() {
    final locations = selectedLocations.isEmpty
        ? (selectedIndex.value >= 0 &&
                  selectedIndex.value < currentContent.length
              ? [currentContent[selectedIndex.value].location]
              : const <String>[])
        : currentContent
              .where((item) => selectedLocations.contains(item.location))
              .map((item) => item.location)
              .toList();
    if (locations.isEmpty) return 0;
    Clipboard.setData(ClipboardData(text: locations.join('\n')));
    return locations.length;
  }

  Future<bool> moveSelectedInCustomOrder(int direction) async {
    if (direction == 0 || currentContent.isEmpty) return false;
    var indices = selectedLocations.isEmpty
        ? (selectedIndex.value >= 0 &&
                  selectedIndex.value < currentContent.length
              ? [selectedIndex.value]
              : const <int>[])
        : currentContent.indexed
              .where((entry) => selectedLocations.contains(entry.$2.location))
              .map((entry) => entry.$1)
              .toList();
    indices = indices.toList()..sort();
    if (indices.isEmpty) return false;
    if (direction < 0 && indices.first == 0) return false;
    if (direction > 0 && indices.last == currentContent.length - 1) {
      return false;
    }

    final selectedLocationsAtStart = indices
        .map((index) => currentContent[index].location)
        .toSet();
    final block = indices
        .map((index) => currentContent[index])
        .toList(growable: false);
    for (final index in indices.reversed) {
      currentContent.removeAt(index);
    }
    final insertIndex = direction < 0 ? indices.first - 1 : indices.first + 1;
    currentContent.insertAll(
      insertIndex.clamp(0, currentContent.length),
      block,
    );
    selectedLocations
      ..clear()
      ..addAll(selectedLocationsAtStart);
    selectedIndex.value = currentContent.indexWhere(
      (item) => selectedLocations.contains(item.location),
    );
    if (selectedIndex.value >= 0) _scrollToSelected();
    await _syncInternalPlaylistSafelyAsync();
    return true;
  }

  int removeSelectedFromCurrentList() {
    final selected = selectedLocations.toSet();
    if (selected.isEmpty) return 0;

    final selectedLocation = _locationAt(selectedIndex.value);
    final lastNavigationLocation = _locationAt(lastNavigationIndex.value);
    final oldLastNavigationIndex = lastNavigationIndex.value;
    final removedCount = currentContent
        .where((item) => selected.contains(item.location))
        .length;
    currentContent.removeWhere((item) => selected.contains(item.location));
    clearPlaylistSelection();

    selectedIndex.value =
        selectedLocation == null || selected.contains(selectedLocation)
        ? -1
        : currentContent.indexWhere(
            (item) => item.location == selectedLocation,
          );
    if (lastNavigationLocation == null) {
      lastNavigationIndex.value = -1;
    } else if (selected.contains(lastNavigationLocation)) {
      lastNavigationIndex.value = currentContent.isEmpty
          ? -1
          : oldLastNavigationIndex.clamp(0, currentContent.length - 1).toInt();
    } else {
      lastNavigationIndex.value = currentContent.indexWhere(
        (item) => item.location == lastNavigationLocation,
      );
    }
    if (selectedIndex.value >= 0) _scrollToSelected();
    _syncInternalPlaylistSafely();
    return removedCount;
  }

  int removeUnselectedFromCurrentList() {
    final selected = selectedLocations.toSet();
    if (selected.isEmpty ||
        !currentContent.any((item) => selected.contains(item.location))) {
      return 0;
    }

    final selectedLocation = _locationAt(selectedIndex.value);
    final lastNavigationLocation = _locationAt(lastNavigationIndex.value);
    final originalLength = currentContent.length;
    currentContent.removeWhere((item) => !selected.contains(item.location));
    final remainingLocations = currentContent
        .map((item) => item.location)
        .toSet();
    selectedLocations.removeWhere(
      (location) => !remainingLocations.contains(location),
    );
    _restoreNavigationPosition(selectedLocation, lastNavigationLocation);
    _syncInternalPlaylistSafely();
    return originalLength - currentContent.length;
  }

  int removeAllFromCurrentList() {
    final removedCount = currentContent.length;
    if (removedCount == 0) return 0;

    currentContent.clear();
    clearPlaylistSelection();
    selectedIndex.value = -1;
    lastNavigationIndex.value = -1;
    _syncInternalPlaylistSafely();
    return removedCount;
  }

  int removeDuplicateEntriesFromCurrentList() {
    final selectedLocation = _locationAt(selectedIndex.value);
    final lastNavigationLocation = _locationAt(lastNavigationIndex.value);
    final originalLength = currentContent.length;
    final seenLocations = <String>{};
    currentContent.removeWhere((item) => !seenLocations.add(item.location));
    final currentLocations = currentContent
        .map((item) => item.location)
        .toSet();
    selectedLocations.removeWhere(
      (location) => !currentLocations.contains(location),
    );
    _restoreNavigationPosition(selectedLocation, lastNavigationLocation);
    _syncInternalPlaylistSafely();
    return originalLength - currentContent.length;
  }

  Future<int> removeMissingLocalItemsFromCurrentList() async {
    final items = List<PlaylistItem>.of(currentContent);
    final missingLocations = <String>{};
    for (var start = 0; start < items.length; start += 64) {
      final batch = items.skip(start).take(64);
      final results = await Future.wait(batch.map(_isMissingLocalItem));
      for (var index = 0; index < results.length; index++) {
        if (results[index]) {
          missingLocations.add(items[start + index].location);
        }
      }
    }

    if (items.length != currentContent.length ||
        items.asMap().entries.any(
          (entry) => currentContent[entry.key] != entry.value,
        ) ||
        missingLocations.isEmpty) {
      return 0;
    }

    final selectedLocation = _locationAt(selectedIndex.value);
    final lastNavigationLocation = _locationAt(lastNavigationIndex.value);
    final originalLength = currentContent.length;
    currentContent.removeWhere(
      (item) => missingLocations.contains(item.location),
    );
    selectedLocations.removeWhere(missingLocations.contains);
    _restoreNavigationPosition(selectedLocation, lastNavigationLocation);
    _syncInternalPlaylistSafely();
    return originalLength - currentContent.length;
  }

  Future<bool> _isMissingLocalItem(PlaylistItem item) async {
    if (Uri.tryParse(item.location)?.hasScheme == true ||
        !path.isAbsolute(item.location)) {
      return false;
    }
    try {
      return await FileSystemEntity.type(item.location) ==
          FileSystemEntityType.notFound;
    } on FileSystemException {
      return false;
    }
  }

  Future<void> loadDirectory(String dirPath, {navDirection = "down"}) async {
    try {
      final List<PlaylistItem> mediaFiles =
          await RpMediaHelper.getMediaFilesInDirectory(dirPath);

      if (navDirection == "down") {
        _navigationStack.add(dirPath);
      }

      currentContent.value = mediaFiles;
      clearPlaylistSelection();

      loadDurationsInBackground();
      _initializeNavigationPosition();
    } finally {
      canNavigateBack.value = canNavigationStackBack();
    }
  }

  void clearContent() {
    currentContent.clear();
    clearPlaylistSelection();
    _syncInternalPlaylistSafely();
  }

  void addToCurrentPlaylistContent(PlaylistItem item) {
    if (currentContent.any((el) => el.location.trim() == item.location)) return;
    currentContent.add(item);
    _syncInternalPlaylistSafely();
  }

  void addItemsToPlaylistContent(
    List<PlaylistItem> items, {
    clearBefore = false,
  }) {
    if (items.isEmpty) return;
    if (clearBefore) {
      currentContent.clear();
      clearPlaylistSelection();
      // Reset navigation when clearing content
      lastNavigationIndex.value = -1;
      selectedIndex.value = -1;
    }
    currentContent.addAll(items);

    loadDurationsInBackground();

    // Initialize position after adding items
    _initializeNavigationPosition();
    _syncInternalPlaylistSafely();
  }

  void navigateBack() {
    if (_navigationStack.length > 1) {
      _navigationStack.removeLast();
      canNavigateBack.value = canNavigationStackBack();
      loadDirectory(_navigationStack.last, navDirection: "up");
    }
  }

  bool canNavigationStackBack() {
    return _navigationStack.length > 1;
  }

  void addToNavigationStack(String path) {
    if (path.isEmpty) return;
    _navigationStack.add(path);
  }

  void clearNavigationStack() {
    _navigationStack.clear();
  }

  bool isMediaFile(String filePath) {
    final extension = path.extension(filePath).toLowerCase().trim();
    return RpFileExtensions.mediaFileExtensions.contains(extension);
  }

  bool isPlayableItem(PlaylistItem item) =>
      !item.isDirectory &&
      (isMediaFile(item.location) ||
          Uri.tryParse(item.location)?.hasScheme == true);

  void handleItemOnTap(PlaylistItem media) async {
    if (media.isDirectory &&
        RemotePlaylistController.to.currentAlbum != null &&
        Uri.tryParse(media.location)?.hasScheme == true) {
      await RemotePlaylistController.to.loadRemoteDirectory(media.location);
      return;
    }

    if (isReadOnly.value) {
      if (RemotePlaylistController.to.currentAlbum != null) {
        await RemotePlaylistController.to.openRemoteItem(media);
      } else {
        await VideoAndControlController.to.loadVideoFromUrl(
          media.toVideoOrAudioItem(),
        );
      }
      return;
    }

    if (media.isDirectory) {
      loadDirectory(media.location);
    } else if (isPlayableItem(media)) {
      AlbumController.to.updateAlbumCurrentItemToPlay(media.location);
      await AlbumController.to.dumpAllAlbumsToStorage();
      await VideoAndControlController.to.loadVideoFromUrl(
        media.toVideoOrAudioItem(),
      );
    }
  }

  //TODO: complete it to show time on watched videos
  void updatePlaylistItemDuration(String url) {
    for (var item in currentContent) {
      if (item.location == url) {
        item.duration.value = RpDurationHelper.formatDurationAuto(
          ControlsController.to.videoDuration.value,
        );
        break;
      }
    }
  }

  Future<Duration?> _extractVideoDuration(String filePath) async {
    try {
      // Create a temporary player instance to extract metadata
      final tempPlayer = Player();
      await tempPlayer.open(Media(filePath));

      // Wait for duration to be available (with timeout)
      Duration? duration;
      final completer = Completer<Duration?>();

      final subscription = tempPlayer.stream.duration.listen((d) {
        if (d != Duration.zero) {
          completer.complete(d);
        }
      });

      // Timeout after 2 seconds
      duration = await completer.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );

      subscription.cancel();
      await tempPlayer.dispose();

      return duration;
    } catch (e) {
      return null;
    }
  }

  String adjustTitleOnPlaylistSidebarSize(String title) {
    final sidebarWidth = PlaylistController.to.playlistWindowWidth.value;
    final adjustedWidth = (sidebarWidth * 1).round();
    const averageCharWidth = 8;
    final maxChars = (adjustedWidth / averageCharWidth).floor();
    if (title.length > maxChars) {
      return '${title.substring(0, maxChars)}...';
    }
    return title;
  }

  int getIndexOfCurrentItemInPlaylist() {
    final currentVideo = VideoAndControlController.to.currentVideo.value;
    if (currentContent.isEmpty || currentVideo == null) return -1;
    return currentContent.indexWhere(
      (item) => item.location == currentVideo.location,
    );
  }

  String getPlaylistPlayingProgress() {
    if (AlbumContentController.to.currentContent.length == 1) return "";
    final currentVideoIndex = getIndexOfCurrentItemInPlaylist();
    if (currentVideoIndex == -1) return "";
    return "[${currentVideoIndex + 1}/${currentContent.length}]";
  }

  Future<void> goNextItemInPlaylist() async {
    final currentVideoIndex = getIndexOfCurrentItemInPlaylist();
    if (currentVideoIndex == -1 || currentContent.isEmpty) return;
    if (currentVideoIndex + 1 == currentContent.length) return;
    final media = currentContent[currentVideoIndex + 1];
    await VideoAndControlController.to.loadVideoFromUrl(
      media.toVideoOrAudioItem(),
    );
    AlbumController.to.updateAlbumCurrentItemToPlay(media.location);
    await AlbumController.to.dumpAllAlbumsToStorage();
  }

  void goPreviousItemInPlaylist() async {
    final currentVideoIndex = getIndexOfCurrentItemInPlaylist();
    if (currentVideoIndex == -1 ||
        currentContent.isEmpty ||
        currentVideoIndex == 0) {
      return;
    }
    final media = currentContent[currentVideoIndex - 1];
    VideoAndControlController.to.loadVideoFromUrl(media.toVideoOrAudioItem());
    AlbumController.to.updateAlbumCurrentItemToPlay(media.location);
    await AlbumController.to.dumpAllAlbumsToStorage();
  }

  Future<void> sortPlaylistContent(PlaylistSortCriterion criterion) async {
    final requestId = ++_sortRequestId;
    sortCriterion.value = criterion;
    if (criterion == PlaylistSortCriterion.random) {
      final selectedLocation = _locationAt(selectedIndex.value);
      final lastNavigationLocation = _locationAt(lastNavigationIndex.value);
      currentContent.shuffle();
      _restoreNavigationPosition(selectedLocation, lastNavigationLocation);
      _syncInternalPlaylistSafely();
      return;
    }

    final items = List<PlaylistItem>.of(currentContent);
    final stats = <PlaylistItem, FileStat>{};
    if (criterion == PlaylistSortCriterion.size ||
        criterion == PlaylistSortCriterion.modified) {
      for (var start = 0; start < items.length; start += 64) {
        final batch = items.skip(start).take(64);
        final results = await Future.wait(batch.map(_statForItem));
        for (var index = 0; index < results.length; index++) {
          final stat = results[index];
          if (stat != null) stats[items[start + index]] = stat;
        }
      }
    }

    if (requestId != _sortRequestId ||
        items.length != currentContent.length ||
        items.asMap().entries.any(
          (entry) => currentContent[entry.key] != entry.value,
        )) {
      return;
    }

    final selectedLocation = _locationAt(selectedIndex.value, items: items);
    final lastNavigationLocation = _locationAt(
      lastNavigationIndex.value,
      items: items,
    );
    final ordered = items.indexed.toList()
      ..sort((first, second) {
        final result = comparePlaylistItems(
          first.$2,
          second.$2,
          criterion: criterion,
          ascending: sortAscending.value,
          firstStat: stats[first.$2],
          secondStat: stats[second.$2],
        );
        return result != 0 ? result : first.$1.compareTo(second.$1);
      });
    currentContent.assignAll(ordered.map((entry) => entry.$2));
    _restoreNavigationPosition(selectedLocation, lastNavigationLocation);
    await _syncInternalPlaylistSafelyAsync();
  }

  Future<FileStat?> _statForItem(PlaylistItem item) async {
    if (item.isDirectory || Uri.tryParse(item.location)?.hasScheme == true) {
      return null;
    }
    try {
      return await FileStat.stat(item.location);
    } on FileSystemException {
      return null;
    }
  }

  void toggleSortDirection() {
    if (sortCriterion.value == PlaylistSortCriterion.random) return;
    sortAscending.toggle();
    sortPlaylistContent(sortCriterion.value);
  }

  void setSortDirection(bool ascending) {
    sortAscending.value = ascending;
    sortPlaylistContent(sortCriterion.value);
  }

  String? _locationAt(int index, {List<PlaylistItem>? items}) {
    final content = items ?? currentContent;
    return index >= 0 && index < content.length
        ? content[index].location
        : null;
  }

  void _restoreNavigationPosition(
    String? selectedLocation,
    String? lastNavigationLocation,
  ) {
    if (selectedLocation != null) {
      selectedIndex.value = currentContent.indexWhere(
        (item) => item.location == selectedLocation,
      );
      _scrollToSelected();
    }
    if (lastNavigationLocation != null) {
      lastNavigationIndex.value = currentContent.indexWhere(
        (item) => item.location == lastNavigationLocation,
      );
    }
  }

  void shufflePlaylistContent() {
    currentContent.shuffle();
    _syncInternalPlaylistSafely();
  }

  Future<void> loadDurationsInBackground() async {
    for (var item in currentContent) {
      if (item.isDirectory || item.duration.value.isNotEmpty) continue;

      if (isMediaFile(item.location)) {
        final duration = await _extractVideoDuration(item.location);
        if (duration != null) {
          item.duration.value = RpDurationHelper.formatDurationAuto(duration);
        }
      }
    }
  }

  Future<void> loadSimilarContentInDefaultAlbum(
    String filename,
    String dirPath, {
    excludeCurrentFile = true,
  }) async {
    final List<PlaylistItem> mediaFiles =
        await RpMediaHelper.getMediaFilesInDirectory(dirPath);
    String fileNameWithoutExtension = filename.split('.').first;

    String substringToMatch;
    if (fileNameWithoutExtension.length > 3) {
      int lengthToTake = (fileNameWithoutExtension.length * 0.3).floor();
      substringToMatch = fileNameWithoutExtension.substring(
        3,
        3 + lengthToTake,
      );
    } else {
      substringToMatch = fileNameWithoutExtension.substring(0, 1);
    }

    final relatedMedia = mediaFiles.where((file) {
      String otherFileNameWithoutExtension = file.name.split('.').first;
      if (excludeCurrentFile) {
        return otherFileNameWithoutExtension.contains(substringToMatch) &&
            file.name != filename;
      }
      return otherFileNameWithoutExtension.contains(substringToMatch);
    }).toList();
    addItemsToPlaylistContent(relatedMedia);
  }

  bool isDirectoryInCurrentVideoPath(String directoryPath) {
    final currentVideo = VideoAndControlController.to.currentVideo.value;
    if (currentVideo == null || currentVideo.location.isEmpty) {
      return false;
    }

    final videoDirectoryPath = path.dirname(currentVideo.location);
    final normalizedDirectoryPath = path.normalize(directoryPath);
    final normalizedVideoPath = path.normalize(videoDirectoryPath);

    final isInPath =
        normalizedVideoPath.startsWith(normalizedDirectoryPath) ||
        normalizedVideoPath == normalizedDirectoryPath;
    return isInPath;
  }

  bool isDirectoryContainsAlbumCurrentItem(String directoryPath) {
    final selectedAlbumIndex = AlbumController.to.selectedAlbumIndex.value;
    if (selectedAlbumIndex >= AlbumController.to.albums.length) return false;

    final currentItemToPlay =
        AlbumController.to.albums[selectedAlbumIndex].currentItemToPlay;

    if (currentItemToPlay.isEmpty) {
      return false;
    }

    final itemDirectoryPath = path.dirname(currentItemToPlay);
    final normalizedDirectoryPath = path.normalize(directoryPath);
    final normalizedItemPath = path.normalize(itemDirectoryPath);

    final isInPath =
        normalizedItemPath.startsWith(normalizedDirectoryPath) ||
        normalizedItemPath == normalizedDirectoryPath;
    return isInPath;
  }

  // Context menu actions
  void removeItemFromPlaylist(PlaylistItem item) {
    currentContent.removeWhere((media) => media.location == item.location);
    selectedLocations.remove(item.location);
    _syncInternalPlaylistSafely();
  }

  Future<bool> deleteItemFromDisk(PlaylistItem item) async {
    try {
      final file = File(item.location);
      if (await file.exists()) {
        await file.delete();
        // Also remove from playlist after deletion
        removeItemFromPlaylist(item);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> playItem(PlaylistItem item) async {
    if (item.isDirectory) {
      loadDirectory(item.location);
    } else if (isMediaFile(item.location)) {
      AlbumController.to.updateAlbumCurrentItemToPlay(item.location);
      await AlbumController.to.dumpAllAlbumsToStorage();
      await VideoAndControlController.to.loadVideoFromUrl(
        item.toVideoOrAudioItem(),
      );
    }
  }

  Future<Map<String, dynamic>> getFileProperties(PlaylistItem item) async {
    try {
      final file = File(item.location);
      if (!await file.exists()) {
        return {'error': LocaleKeys.albumFileNotFound.tr};
      }

      final stat = await file.stat();
      final fileSize = stat.size;
      final modified = stat.modified;
      final extension = path
          .extension(item.location)
          .toUpperCase()
          .replaceAll('.', '');

      // Format file size
      String formatFileSize(int bytes) {
        if (bytes < 1024) return '$bytes B';
        if (bytes < 1024 * 1024) {
          return '${(bytes / 1024).toStringAsFixed(2)} KB';
        }
        if (bytes < 1024 * 1024 * 1024) {
          return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
        }
        return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
      }

      return {
        'name': item.name,
        'path': item.location,
        'size': formatFileSize(fileSize),
        'format': extension,
        'modified': modified.toString().split('.')[0],
        'directory': path.dirname(item.location),
      };
    } catch (e) {
      return {'error': LocaleKeys.albumFailedGetProperties.tr};
    }
  }

  void showInFileExplorer(String filePath) async {
    try {
      final directory = path.dirname(filePath);
      // Use platform-specific commands
      if (Platform.isMacOS) {
        await Process.run('open', ['-R', filePath]);
      } else if (Platform.isWindows) {
        await Process.run('explorer', ['/select,', filePath]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [directory]);
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<bool> deleteCurrentItemAndSkip() async {
    try {
      final currentVideo = VideoAndControlController.to.currentVideo.value;
      if (currentVideo == null) return false;

      final currentIndex = currentContent.indexWhere(
        (item) => item.location == currentVideo.location,
      );

      if (currentIndex == -1) return false;

      final itemToDelete = currentContent[currentIndex];

      final hasNext = currentIndex + 1 < currentContent.length;

      if (hasNext) {
        final nextItem = currentContent[currentIndex + 1];
        await VideoAndControlController.to.loadVideoFromUrl(
          nextItem.toVideoOrAudioItem(),
        );
        AlbumController.to.updateAlbumCurrentItemToPlay(nextItem.location);
        await AlbumController.to.dumpAllAlbumsToStorage();
      }

      final file = File(itemToDelete.location);
      if (await file.exists()) {
        await file.delete();
        removeItemFromPlaylist(itemToDelete);
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Keyboard navigation methods
  void selectNextItem() {
    final visible = visibleContent;
    if (visible.isEmpty) return;

    if (playlistSearchQuery.value.trim().isNotEmpty) {
      final selectedLocation = _locationAt(selectedIndex.value);
      final lastLocation = _locationAt(lastNavigationIndex.value);
      var index = visible.indexWhere(
        (item) => item.location == (selectedLocation ?? lastLocation),
      );
      if (index < 0) {
        index = 0;
      } else if (index < visible.length - 1) {
        index++;
      } else {
        return;
      }
      _selectVisibleItem(visible[index]);
      return;
    }

    // If no current selection, start from last known position
    if (selectedIndex.value == -1) {
      selectedIndex.value = lastNavigationIndex.value >= 0
          ? lastNavigationIndex.value
          : 0;
    }

    if (selectedIndex.value < (currentContent.length - 1)) {
      selectedIndex.value++;
      lastNavigationIndex.value = selectedIndex.value;
      isKeyboardNavigating.value = true;
      _scrollToSelected();
      _resetSelectionTimer();
    }
  }

  void selectPreviousItem() {
    final visible = visibleContent;
    if (visible.isEmpty) return;

    if (playlistSearchQuery.value.trim().isNotEmpty) {
      final selectedLocation = _locationAt(selectedIndex.value);
      final lastLocation = _locationAt(lastNavigationIndex.value);
      var index = visible.indexWhere(
        (item) => item.location == (selectedLocation ?? lastLocation),
      );
      if (index < 0) {
        index = visible.length;
      }
      if (index > 0) {
        _selectVisibleItem(visible[index - 1]);
      }
      return;
    }

    // If no current selection, start from last known position
    if (selectedIndex.value == -1) {
      selectedIndex.value = lastNavigationIndex.value >= 0
          ? lastNavigationIndex.value
          : 0;
    }

    if (selectedIndex.value > 0) {
      selectedIndex.value--;
      lastNavigationIndex.value = selectedIndex.value;
      isKeyboardNavigating.value = true;
      _scrollToSelected();
      _resetSelectionTimer();
    }
  }

  void _selectVisibleItem(PlaylistItem item) {
    final index = currentContent.indexOf(item);
    if (index < 0) return;
    selectedIndex.value = index;
    lastNavigationIndex.value = index;
    isKeyboardNavigating.value = true;
    _scrollToSelected();
    _resetSelectionTimer();
  }

  void playSelectedItem() {
    if (selectedIndex.value >= 0 &&
        selectedIndex.value < currentContent.length) {
      handleItemOnTap(currentContent[selectedIndex.value]);
      _cancelSelectionTimer();
    }
  }

  void selectCurrentPlayingItem() {
    // Find and select the currently playing video
    final currentUrl = VideoAndControlController.to.currentVideoUrl.value;
    if (currentUrl.isNotEmpty) {
      final index = currentContent.indexWhere(
        (item) => item.location == currentUrl,
      );
      if (index >= 0) {
        selectedIndex.value = index;
        _scrollToSelected();
        _resetSelectionTimer();
      } else {
        // Fallback to first item if current video not found in list
        if (currentContent.isNotEmpty) {
          selectedIndex.value = 0;
          _resetSelectionTimer();
        }
      }
    } else if (currentContent.isNotEmpty) {
      selectedIndex.value = 0;
      _resetSelectionTimer();
    }
  }

  void _initializeNavigationPosition() {
    // Find current playing video index
    final currentUrl = VideoAndControlController.to.currentVideoUrl.value;
    if (currentUrl.isNotEmpty) {
      final index = currentContent.indexWhere(
        (item) => item.location == currentUrl,
      );
      if (index >= 0) {
        lastNavigationIndex.value = index;
      } else if (currentContent.isNotEmpty) {
        lastNavigationIndex.value = 0;
      }
    } else if (currentContent.isNotEmpty) {
      lastNavigationIndex.value = 0;
    }
  }

  void _resetSelectionTimer() {
    _cancelSelectionTimer();
    _selectionTimer = Timer(const Duration(seconds: 3), () {
      selectedIndex.value = -1;
      isKeyboardNavigating.value = false;
    });
  }

  void _cancelSelectionTimer() {
    _selectionTimer?.cancel();
    _selectionTimer = null;
  }

  void _scrollToSelected() {
    if (selectedIndex.value < 0 || !scrollController.hasClients) return;

    final selectedLocation = _locationAt(selectedIndex.value);
    final visibleIndex = visibleContent.indexWhere(
      (item) => item.location == selectedLocation,
    );
    if (visibleIndex < 0) return;

    const double itemHeight = 30.0;
    final double targetOffset = visibleIndex * itemHeight;

    // Get viewport dimensions
    final double viewportHeight = scrollController.position.viewportDimension;
    final double currentOffset = scrollController.offset;

    // Check if item is already visible
    if (targetOffset < currentOffset ||
        targetOffset > currentOffset + viewportHeight - itemHeight) {
      // Scroll to make the item visible with some padding
      scrollController.animateTo(
        targetOffset - (viewportHeight / 2) + (itemHeight / 2),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void onClose() {
    _cancelSelectionTimer();
    scrollController.dispose();
    playlistSearchController.dispose();
    super.onClose();
  }
}
