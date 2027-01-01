import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/player_frame/helpers/video_thumbnail_loader.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/helpers/bookmark_pbf_storage.dart';
import 'package:rein_player/features/playback/controller/playback_jump_policy.dart';
import 'package:rein_player/features/playback/models/video_bookmark.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class BookmarkEditorModal extends StatefulWidget {
  const BookmarkEditorModal({super.key});

  @override
  State<BookmarkEditorModal> createState() => _BookmarkEditorModalState();
}

class _BookmarkEditorModalState extends State<BookmarkEditorModal> {
  final _storage = RpLocalStorage();
  final _pbfStorage = const BookmarkPbfStorage();
  final _searchController = TextEditingController();
  final _selectedEntries = <_BookmarkEntry>{};
  final Map<String, Future<Uint8List>> _thumbnailLoads = {};
  List<_BookmarkEntry> _entries = [];
  bool _currentFileOnly = true;
  bool _loading = true;
  late bool _showThumbnailView;

  @override
  void initState() {
    super.initState();
    _showThumbnailView = SettingsController.to.settings.bookmarkThumbnailView;
    _loadEntries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    try {
      final currentLocation =
          VideoAndControlController.to.currentVideo.value?.location;
      final locations = <String>{};
      if (currentLocation != null) locations.add(currentLocation);
      if (!_currentFileOnly && Get.isRegistered<AlbumContentController>()) {
        locations.addAll(
          AlbumContentController.to.currentContent.map((item) => item.location),
        );
      }

      final stored =
          _storage.readData<Map>(RpKeysConstants.videoBookmarksKey) ?? {};
      final loaded = <_BookmarkEntry>[];
      for (final location in locations) {
        final pbfBookmarks = SettingsController.to.settings.bookmarkPbfStorage
            ? await _pbfStorage.read(location)
            : null;
        final storedValues = stored[location];
        final locationBookmarks =
            pbfBookmarks ??
            (storedValues is List
                ? storedValues
                      .whereType<Map>()
                      .map(
                        (value) => VideoBookmark.fromJson(
                          Map<String, dynamic>.from(value),
                        ),
                      )
                      .toList()
                : const <VideoBookmark>[]);
        for (final bookmark in locationBookmarks) {
          loaded.add(_BookmarkEntry(location, bookmark));
        }
      }
      loaded.sort((a, b) {
        final byLocation = a.location.compareTo(b.location);
        return byLocation != 0
            ? byLocation
            : a.bookmark.sortOrder.compareTo(b.bookmark.sortOrder);
      });
      if (!mounted) return;
      setState(() {
        _entries = loaded;
        _selectedEntries.clear();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      RpSnackbar.error(
        message: LocaleKeys.bookmarkLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
      setState(() => _loading = false);
    }
  }

  List<_BookmarkEntry> get _visibleEntries {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _entries;
    return _entries.where((entry) {
      return entry.bookmark.name.toLowerCase().contains(query) ||
          entry.bookmark.formattedTimestamp.toLowerCase().contains(query) ||
          entry.location.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _saveLocations(Set<String> locations) async {
    try {
      final allBookmarks =
          _storage.readData<Map>(RpKeysConstants.videoBookmarksKey) ?? {};
      for (final location in locations) {
        final bookmarks =
            _entries
                .where((entry) => entry.location == location)
                .map((entry) => entry.bookmark)
                .toList()
              ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        if (bookmarks.isEmpty) {
          allBookmarks.remove(location);
        } else {
          allBookmarks[location] = bookmarks
              .map((bookmark) => bookmark.toJson())
              .toList();
        }
        if (SettingsController.to.settings.bookmarkPbfStorage &&
            _pbfStorage.filePathForMedia(location) != null) {
          await _pbfStorage.write(location, bookmarks);
        }
      }
      await _storage.saveData(RpKeysConstants.videoBookmarksKey, allBookmarks);
      final currentLocation =
          VideoAndControlController.to.currentVideo.value?.location;
      if (currentLocation != null && locations.contains(currentLocation)) {
        await BookmarkController.to.loadBookmarksForVideo(currentLocation);
      }
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.bookmarkSaveFailed.trParams({
          'error': error.toString(),
        }),
      );
      await _loadEntries();
    }
  }

  Future<void> _editTime(_BookmarkEntry entry) async {
    final value = await _askForValue(
      title: LocaleKeys.bookmarkEditTime.tr,
      label: LocaleKeys.playbackJumpTimeLabel.tr,
      initialValue: entry.bookmark.formattedTimestamp,
      validator: (text) => parsePlaybackJumpTime(text) == null
          ? LocaleKeys.playbackJumpTimeInvalid.tr
          : null,
    );
    if (value == null) return;
    final timestamp = parsePlaybackJumpTime(value)!.inSeconds;
    final duplicate = _entries.any(
      (candidate) =>
          candidate != entry &&
          candidate.location == entry.location &&
          candidate.bookmark.timestampMilliseconds == timestamp * 1000,
    );
    if (duplicate) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkTimeAlreadyExists.tr);
      return;
    }
    final wasSelected = _selectedEntries.remove(entry);
    final updatedEntry = _BookmarkEntry(
      entry.location,
      entry.bookmark.copyWith(timestamp: timestamp),
    );
    setState(() {
      final index = _entries.indexOf(entry);
      _entries[index] = updatedEntry;
      _entries.sort((first, second) {
        final byLocation = first.location.compareTo(second.location);
        return byLocation != 0
            ? byLocation
            : first.bookmark.sortOrder.compareTo(second.bookmark.sortOrder);
      });
      if (wasSelected) _selectedEntries.add(updatedEntry);
    });
    await _saveLocations({entry.location});
  }

  Future<void> _editName(_BookmarkEntry entry) async {
    final value = await _askForValue(
      title: LocaleKeys.bookmarkEditNameTooltip.tr,
      label: LocaleKeys.bookmarkEnterName.tr,
      initialValue: entry.bookmark.name,
    );
    if (value == null) return;
    final wasSelected = _selectedEntries.remove(entry);
    final updatedEntry = _BookmarkEntry(
      entry.location,
      entry.bookmark.copyWith(name: value.trim()),
    );
    setState(() {
      final index = _entries.indexOf(entry);
      _entries[index] = updatedEntry;
      if (wasSelected) _selectedEntries.add(updatedEntry);
    });
    await _saveLocations({entry.location});
  }

  Future<void> _batchShiftTimes() async {
    if (_selectedEntries.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkSelectForBatch.tr);
      return;
    }
    final value = await _askForValue(
      title: LocaleKeys.bookmarkBatchChangeTime.tr,
      label: LocaleKeys.bookmarkBatchOffsetLabel.tr,
      initialValue: '0',
      validator: (text) {
        final offset = int.tryParse(text.trim());
        return offset == null || offset.abs() > 86400
            ? LocaleKeys.bookmarkBatchOffsetInvalid.tr
            : null;
      },
    );
    if (value == null) return;
    final offset = int.parse(value.trim());
    final selected = _entries
        .where(_selectedEntries.contains)
        .map(
          (entry) => _BookmarkEntry(
            entry.location,
            entry.bookmark.copyWith(
              timestamp: entry.bookmark.timestamp + offset,
              timestampMilliseconds:
                  entry.bookmark.timestampMilliseconds + offset * 1000,
            ),
          ),
        )
        .toList();
    if (selected.any((entry) => entry.bookmark.timestamp < 0)) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkBatchOffsetInvalid.tr);
      return;
    }
    final changedEntries =
        [
          ..._entries.where((entry) => !_selectedEntries.contains(entry)),
          ...selected,
        ]..sort((a, b) {
          final byLocation = a.location.compareTo(b.location);
          return byLocation != 0
              ? byLocation
              : a.bookmark.sortOrder.compareTo(b.bookmark.sortOrder);
        });
    final timestampKeys = changedEntries
        .map(
          (entry) =>
              '${entry.location}\u0000${entry.bookmark.timestampMilliseconds}',
        )
        .toList();
    if (timestampKeys.toSet().length != timestampKeys.length) {
      RpSnackbar.warning(message: LocaleKeys.bookmarkTimeAlreadyExists.tr);
      return;
    }

    final changedLocations = selected.map((entry) => entry.location).toSet();
    setState(() {
      _entries = changedEntries;
      _selectedEntries.clear();
    });
    await _saveLocations(changedLocations);
  }

  Future<void> _deleteEntry(_BookmarkEntry entry) async {
    setState(() {
      _entries.remove(entry);
      _selectedEntries.remove(entry);
    });
    await _saveLocations({entry.location});
  }

  Future<void> _moveEntry(_BookmarkEntry entry, int offset) async {
    final siblings =
        _entries
            .where((candidate) => candidate.location == entry.location)
            .toList()
          ..sort(
            (a, b) => a.bookmark.sortOrder.compareTo(b.bookmark.sortOrder),
          );
    final index = siblings.indexOf(entry);
    final target = index + offset;
    if (index < 0 || target < 0 || target >= siblings.length) return;
    final moved = List<_BookmarkEntry>.of(siblings);
    final item = moved.removeAt(index);
    moved.insert(target, item);
    final ordered = [
      for (var order = 0; order < moved.length; order++)
        _BookmarkEntry(
          entry.location,
          moved[order].bookmark.copyWith(sortOrder: order),
        ),
    ];
    setState(() {
      _entries.removeWhere((candidate) => candidate.location == entry.location);
      _entries.addAll(ordered);
      _entries.sort((first, second) {
        final byLocation = first.location.compareTo(second.location);
        return byLocation != 0
            ? byLocation
            : first.bookmark.sortOrder.compareTo(second.bookmark.sortOrder);
      });
      _selectedEntries.clear();
    });
    await _saveLocations({entry.location});
  }

  Future<Uint8List> _loadThumbnail(_BookmarkEntry entry) {
    final key =
        '${entry.location}\u0000'
        '${entry.bookmark.timestampMilliseconds}';
    return _thumbnailLoads.putIfAbsent(
      key,
      () => const VideoThumbnailLoader().load(
        entry.location,
        timestamp: Duration(milliseconds: entry.bookmark.timestampMilliseconds),
      ),
    );
  }

  Widget _buildThumbnailCard(_BookmarkEntry entry) {
    return Card(
      color: RpColors.black_600,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _jumpToEntry(entry),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: FutureBuilder<Uint8List>(
                future: _loadThumbnail(entry),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: RpColors.white_300,
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  return Image.memory(snapshot.data!, fit: BoxFit.contain);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                '${entry.bookmark.name.isEmpty ? entry.bookmark.formattedTimestamp : entry.bookmark.name}\n'
                '${path.basename(entry.location)} · ${entry.bookmark.formattedTimestamp}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: RpColors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _jumpToEntry(_BookmarkEntry entry) async {
    final videoController = VideoAndControlController.to;
    if (videoController.currentVideo.value?.location != entry.location) {
      await videoController.loadVideoFromUrl(
        VideoOrAudioItem(path.basename(entry.location), entry.location),
      );
    }
    final index = BookmarkController.to.bookmarks.indexWhere(
      (bookmark) =>
          bookmark.timestampMilliseconds ==
              entry.bookmark.timestampMilliseconds &&
          bookmark.sortOrder == entry.bookmark.sortOrder,
    );
    if (index >= 0) {
      await BookmarkController.to.jumpToBookmark(index);
    }
  }

  Future<String?> _askForValue({
    required String title,
    required String label,
    required String initialValue,
    String? Function(String)? validator,
  }) async {
    final controller = TextEditingController(text: initialValue);
    final formKey = GlobalKey<FormState>();
    final result = await Get.dialog<String>(
      AlertDialog(
        backgroundColor: RpColors.gray_900,
        title: Text(title, style: const TextStyle(color: RpColors.white)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: RpColors.white),
            decoration: InputDecoration(labelText: label),
            validator: (value) => validator?.call(value ?? ''),
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Get.back(result: controller.text);
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(LocaleKeys.cancel.tr),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Get.back(result: controller.text);
              }
            },
            child: Text(LocaleKeys.save.tr),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final visibleEntries = _visibleEntries;
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: SizedBox(
        width: 720,
        height: 520,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.bookmarkEditorTitle.tr,
                      style: const TextStyle(
                        color: RpColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: LocaleKeys.playbackBookmarkThumbnailView.tr,
                    onPressed: () async {
                      final next = !_showThumbnailView;
                      setState(() => _showThumbnailView = next);
                      await SettingsController.to.updateBookmarkThumbnailView(
                        next,
                      );
                    },
                    icon: Icon(
                      _showThumbnailView ? Icons.view_list : Icons.grid_view,
                      color: RpColors.white,
                    ),
                  ),
                  DropdownButton<bool>(
                    value: _currentFileOnly,
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _currentFileOnly = value;
                        _loading = true;
                      });
                      _loadEntries();
                    },
                    items: [
                      DropdownMenuItem(
                        value: true,
                        child: Text(LocaleKeys.bookmarkCurrentFile.tr),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text(LocaleKeys.bookmarkCurrentPlaylist.tr),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: LocaleKeys.bookmarkSearch.tr,
                  suffixIcon: IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.clear),
                  ),
                ),
                onChanged: (_) {
                  setState(() {
                    _selectedEntries.removeWhere(
                      (entry) => !_visibleEntries.contains(entry),
                    );
                  });
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _batchShiftTimes,
                  icon: const Icon(Icons.schedule),
                  label: Text(LocaleKeys.bookmarkBatchChangeTime.tr),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : visibleEntries.isEmpty
                    ? Center(
                        child: Text(
                          LocaleKeys.bookmarkNoResults.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                      )
                    : _showThumbnailView
                    ? GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 1.4,
                            ),
                        itemCount: visibleEntries.length,
                        itemBuilder: (context, index) =>
                            _buildThumbnailCard(visibleEntries[index]),
                      )
                    : ListView.builder(
                        itemCount: visibleEntries.length,
                        itemBuilder: (context, index) {
                          final entry = visibleEntries[index];
                          final key =
                              '${entry.location}\u0000${entry.bookmark.timestampMilliseconds}';
                          return CheckboxListTile(
                            value: _selectedEntries.any(
                              (selected) =>
                                  '${selected.location}\u0000${selected.bookmark.timestampMilliseconds}' ==
                                  key,
                            ),
                            onChanged: (selected) {
                              setState(() {
                                if (selected == true) {
                                  _selectedEntries.add(entry);
                                } else {
                                  _selectedEntries.removeWhere(
                                    (candidate) =>
                                        candidate.location == entry.location &&
                                        candidate
                                                .bookmark
                                                .timestampMilliseconds ==
                                            entry
                                                .bookmark
                                                .timestampMilliseconds,
                                  );
                                }
                              });
                            },
                            title: Text(
                              entry.bookmark.name.isEmpty
                                  ? entry.bookmark.formattedTimestamp
                                  : entry.bookmark.name,
                              style: const TextStyle(color: RpColors.white),
                            ),
                            subtitle: Text(
                              '${path.basename(entry.location)} · ${entry.bookmark.formattedTimestamp}',
                              style: const TextStyle(color: RpColors.white_300),
                            ),
                            secondary: PopupMenuButton<String>(
                              onSelected: (action) async {
                                switch (action) {
                                  case 'name':
                                    await _editName(entry);
                                    break;
                                  case 'time':
                                    await _editTime(entry);
                                    break;
                                  case 'delete':
                                    await _deleteEntry(entry);
                                    break;
                                  case 'up':
                                    await _moveEntry(entry, -1);
                                    break;
                                  case 'down':
                                    await _moveEntry(entry, 1);
                                    break;
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'name',
                                  child: Text(
                                    LocaleKeys.bookmarkEditNameTooltip.tr,
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'time',
                                  child: Text(LocaleKeys.bookmarkEditTime.tr),
                                ),
                                PopupMenuItem(
                                  value: 'up',
                                  child: Text(LocaleKeys.bookmarkMoveUp.tr),
                                ),
                                PopupMenuItem(
                                  value: 'down',
                                  child: Text(LocaleKeys.bookmarkMoveDown.tr),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(LocaleKeys.delete.tr),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: Text(LocaleKeys.close.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkEntry {
  final String location;
  final VideoBookmark bookmark;

  const _BookmarkEntry(this.location, this.bookmark);
}
