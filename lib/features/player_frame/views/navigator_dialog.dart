import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/keyframe_navigation_controller.dart';
import 'package:rein_player/features/playback/controller/playback_section_repeat_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/album.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/playlist/models/playlist_item_type.dart';
import 'package:rein_player/features/player_frame/helpers/video_thumbnail_loader.dart';
import 'package:rein_player/features/player_frame/views/navigator_settings_dialog.dart';
import 'package:rein_player/features/player_frame/views/subtitle_navigator_dialog.dart';
import 'package:rein_player/features/player_frame/helpers/linux_mounted_locations.dart';
import 'package:rein_player/features/player_frame/helpers/linux_user_directories.dart';
import 'package:rein_player/features/player_frame/helpers/navigator_preview_policy.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';
import 'package:rein_player/features/settings/views/menu/menu_items.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/helpers/subtitle_cue_browser.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

enum _NavigatorSection {
  file(LocaleKeys.navigatorFile, Icons.folder_open),
  scenes(LocaleKeys.navigatorScenes, Icons.movie_outlined),
  subtitles(LocaleKeys.navigatorSubtitles, Icons.subtitles),
  album(LocaleKeys.navigatorAlbum, Icons.video_library),
  url(LocaleKeys.navigatorUrl, Icons.language),
  remote(LocaleKeys.navigatorRemoteServers, Icons.cloud_outlined),
  bookmarks(LocaleKeys.navigatorBookmarks, Icons.bookmark_outline),
  currentFile(LocaleKeys.navigatorCurrentFile, Icons.play_circle_outline),
  chapters(LocaleKeys.navigatorChapters, Icons.list_alt),
  menu(LocaleKeys.navigatorMenu, Icons.menu_book);

  const _NavigatorSection(this.localeKey, this.icon);

  final String localeKey;
  final IconData icon;
}

enum _SceneCategory {
  timeBased,
  markerBased,
  subtitleBased,
  keyframeBased,
}

typedef NavigatorSubtitleLoadResult = ({
  String path,
  SubtitleDocument document,
});

typedef NavigatorSubtitleLoader = Future<NavigatorSubtitleLoadResult?>
    Function();

class NavigatorChapter {
  const NavigatorChapter({
    required this.index,
    required this.title,
    required this.position,
  });

  final int index;
  final String title;
  final Duration position;
}

class _VideoThumbnailPreview extends StatefulWidget {
  const _VideoThumbnailPreview({
    required this.filePath,
    required this.loader,
    required this.secondaryTextColor,
  });

  final String filePath;
  final Future<Uint8List> Function(String filePath) loader;
  final int secondaryTextColor;

  @override
  State<_VideoThumbnailPreview> createState() => _VideoThumbnailPreviewState();
}

class _VideoThumbnailPreviewState extends State<_VideoThumbnailPreview> {
  late final Future<Uint8List> _thumbnail;

  @override
  void initState() {
    super.initState();
    _thumbnail = widget.loader(widget.filePath);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
        future: _thumbnail,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(
              LocaleKeys.navigatorThumbnailFailed.trParams({
                'error': snapshot.error.toString(),
              }),
              style: TextStyle(color: Color(widget.secondaryTextColor)),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Image.memory(
            snapshot.data!,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Text(
              LocaleKeys.navigatorThumbnailFailed.trParams({
                'error': error.toString(),
              }),
              style: TextStyle(color: Color(widget.secondaryTextColor)),
            ),
          );
        },
      );
}

class NavigatorDialog extends StatefulWidget {
  const NavigatorDialog({
    super.key,
    this.openMenu = false,
    this.openScenes = false,
    this.initialDirectory,
    this.homeDirectory,
    this.sidebarWidth = Settings.defaultNavigatorSidebarWidth,
    this.opacityPercent = Settings.defaultNavigatorOpacityPercent,
    this.fontScalePercent = Settings.defaultNavigatorFontScalePercent,
    this.showDesktop = true,
    this.showDownloads = true,
    this.showVideos = true,
    this.showMusic = true,
    this.showPictures = true,
    this.showDocuments = true,
    this.showSearch = true,
    this.showMountedLocations = true,
    this.showAlbumSection = true,
    this.showUrlSection = true,
    this.showMenuSection = true,
    this.showSubtitleSection = true,
    this.showRemoteSection = true,
    this.showBookmarkSection = true,
    this.showCurrentFileSection = true,
    this.showChapterSection = true,
    this.imagePreviewOnHover = false,
    this.tileView = false,
    this.detailsView = false,
    this.thumbnailView = false,
    this.windowSizePreset = NavigatorWindowSizePreset.automatic,
    this.customSizePercent = Settings.defaultNavigatorCustomSizePercent,
    this.backgroundColor = Settings.defaultNavigatorBackgroundColor,
    this.sidebarColor = Settings.defaultNavigatorSidebarColor,
    this.textColor = Settings.defaultNavigatorTextColor,
    this.secondaryTextColor = Settings.defaultNavigatorSecondaryTextColor,
    this.fontFamily = '',
    this.directoryLoader,
    this.userDirectoryLoader,
    this.mountedLocationsLoader,
    this.videoThumbnailLoader,
    this.chapterLoader,
    this.chapterSeeker,
    this.sceneSubtitleLoader,
    this.sceneSubtitleSeeker,
  });

  factory NavigatorDialog.fromSettings({
    bool openMenu = false,
    bool openScenes = false,
  }) {
    final settings = SettingsController.to.settings;
    final homeDirectory = settings.navigatorHomeDirectory;
    return NavigatorDialog(
      openMenu: openMenu,
      openScenes: openScenes,
      initialDirectory: homeDirectory.isEmpty ? null : homeDirectory,
      homeDirectory: homeDirectory.isEmpty ? null : homeDirectory,
      sidebarWidth: settings.navigatorSidebarWidth,
      opacityPercent: settings.navigatorOpacityPercent,
      fontScalePercent: settings.navigatorFontScalePercent,
      showDesktop: settings.navigatorShowDesktop,
      showDownloads: settings.navigatorShowDownloads,
      showVideos: settings.navigatorShowVideos,
      showMusic: settings.navigatorShowMusic,
      showPictures: settings.navigatorShowPictures,
      showDocuments: settings.navigatorShowDocuments,
      showSearch: settings.navigatorShowSearch,
      showMountedLocations: settings.navigatorShowMountedLocations,
      showAlbumSection: settings.navigatorShowAlbumSection,
      showUrlSection: settings.navigatorShowUrlSection,
      showMenuSection: settings.navigatorShowMenuSection,
      showSubtitleSection: settings.navigatorShowSubtitleSection,
      showRemoteSection: settings.navigatorShowRemoteSection,
      showBookmarkSection: settings.navigatorShowBookmarkSection,
      showCurrentFileSection: settings.navigatorShowCurrentFileSection,
      showChapterSection: settings.navigatorShowChapterSection,
      imagePreviewOnHover: settings.navigatorImagePreviewOnHover,
      tileView: settings.navigatorTileView,
      detailsView: settings.navigatorDetailsView,
      thumbnailView: settings.navigatorThumbnailView,
      windowSizePreset: settings.navigatorWindowSizePreset,
      customSizePercent: settings.navigatorCustomSizePercent,
      backgroundColor: settings.navigatorBackgroundColor,
      sidebarColor: settings.navigatorSidebarColor,
      textColor: settings.navigatorTextColor,
      secondaryTextColor: settings.navigatorSecondaryTextColor,
      fontFamily: settings.navigatorFontFamily,
    );
  }

  final bool openMenu;
  final bool openScenes;
  final String? initialDirectory;
  final String? homeDirectory;
  final int sidebarWidth;
  final int opacityPercent;
  final int fontScalePercent;
  final bool showDesktop;
  final bool showDownloads;
  final bool showVideos;
  final bool showMusic;
  final bool showPictures;
  final bool showDocuments;
  final bool showSearch;
  final bool showMountedLocations;
  final bool showAlbumSection;
  final bool showUrlSection;
  final bool showMenuSection;
  final bool showSubtitleSection;
  final bool showRemoteSection;
  final bool showBookmarkSection;
  final bool showCurrentFileSection;
  final bool showChapterSection;
  final bool imagePreviewOnHover;
  final bool tileView;
  final bool detailsView;
  final bool thumbnailView;
  final NavigatorWindowSizePreset windowSizePreset;
  final int customSizePercent;
  final int backgroundColor;
  final int sidebarColor;
  final int textColor;
  final int secondaryTextColor;
  final String fontFamily;
  final Future<List<FileSystemEntity>> Function(String path)? directoryLoader;
  final Future<Map<String, String>> Function(String homeDirectory)?
      userDirectoryLoader;
  final Future<List<LinuxMountedLocation>> Function()? mountedLocationsLoader;
  final Future<Uint8List> Function(String filePath)? videoThumbnailLoader;
  final Future<List<NavigatorChapter>> Function()? chapterLoader;
  final Future<void> Function(Duration position)? chapterSeeker;
  final NavigatorSubtitleLoader? sceneSubtitleLoader;
  final Future<void> Function(Duration position)? sceneSubtitleSeeker;

  @override
  State<NavigatorDialog> createState() => _NavigatorDialogState();
}

class _NavigatorDialogState extends State<NavigatorDialog> {
  final _searchController = TextEditingController();
  final _pathController = TextEditingController();
  final _urlController = TextEditingController();
  final _sceneSubtitleSearchController = TextEditingController();
  late String _directoryPath;
  late String _homeDirectory;
  late int _sidebarWidth;
  late int _opacityPercent;
  late int _fontScalePercent;
  late bool _showDesktop;
  late bool _showDownloads;
  late bool _showVideos;
  late bool _showMusic;
  late bool _showPictures;
  late bool _showDocuments;
  late bool _showSearch;
  late bool _showMountedLocations;
  late bool _showAlbumSection;
  late bool _showUrlSection;
  late bool _showMenuSection;
  late bool _showSubtitleSection;
  late bool _showRemoteSection;
  late bool _showBookmarkSection;
  late bool _showCurrentFileSection;
  late bool _showChapterSection;
  late bool _imagePreviewOnHover;
  late bool _tileView;
  late bool _detailsView;
  late bool _thumbnailView;
  late NavigatorWindowSizePreset _windowSizePreset;
  late int _customSizePercent;
  late int _backgroundColor;
  late int _sidebarColor;
  late int _textColor;
  late int _secondaryTextColor;
  late String _fontFamily;
  late Future<List<FileSystemEntity>> _directoryContents;
  late Future<List<LinuxMountedLocation>> _mountedLocations;
  late Map<String, String> _quickLocationPaths;
  final Map<String, Future<FileStat>> _fileStats = {};
  final Map<String, Future<Uint8List>> _videoThumbnails = {};
  Future<List<NavigatorChapter>>? _chapterLoadFuture;
  String? _chapterSource;
  _NavigatorSection _section = _NavigatorSection.file;
  _SceneCategory _sceneCategory = _SceneCategory.timeBased;
  SubtitleDocument? _sceneSubtitleDocument;
  String? _sceneSubtitlePath;
  String _sceneSubtitleSearchQuery = '';

  @override
  void initState() {
    super.initState();
    if (widget.openScenes) {
      _section = _NavigatorSection.scenes;
    } else if (widget.openMenu) {
      _section = _NavigatorSection.menu;
    }
    _homeDirectory = widget.homeDirectory ?? _systemHomeDirectory;
    _directoryPath = widget.initialDirectory ?? _homeDirectory;
    _sidebarWidth = widget.sidebarWidth;
    _opacityPercent = widget.opacityPercent;
    _fontScalePercent = widget.fontScalePercent;
    _showDesktop = widget.showDesktop;
    _showDownloads = widget.showDownloads;
    _showVideos = widget.showVideos;
    _showMusic = widget.showMusic;
    _showPictures = widget.showPictures;
    _showDocuments = widget.showDocuments;
    _showSearch = widget.showSearch;
    _showMountedLocations = widget.showMountedLocations;
    _showAlbumSection = widget.showAlbumSection;
    _showUrlSection = widget.showUrlSection;
    _showMenuSection = widget.showMenuSection;
    _showSubtitleSection = widget.showSubtitleSection;
    _showRemoteSection = widget.showRemoteSection;
    _showBookmarkSection = widget.showBookmarkSection;
    _showCurrentFileSection = widget.showCurrentFileSection;
    _showChapterSection = widget.showChapterSection;
    _imagePreviewOnHover = widget.imagePreviewOnHover;
    _tileView = widget.tileView;
    _detailsView = widget.detailsView;
    _thumbnailView = widget.thumbnailView;
    _windowSizePreset = widget.windowSizePreset;
    _customSizePercent = widget.customSizePercent;
    _backgroundColor = widget.backgroundColor;
    _sidebarColor = widget.sidebarColor;
    _textColor = widget.textColor;
    _secondaryTextColor = widget.secondaryTextColor;
    _fontFamily = widget.fontFamily;
    _pathController.text = _directoryPath;
    _directoryContents = _loadDirectory(_directoryPath);
    _mountedLocations =
        widget.mountedLocationsLoader?.call() ?? LinuxMountedLocations.load();
    _quickLocationPaths = LinuxUserDirectories.defaults(_homeDirectory);
    _loadQuickLocationPaths();
  }

  Future<void> _loadQuickLocationPaths() async {
    final homeDirectory = _homeDirectory;
    final locations = widget.userDirectoryLoader == null
        ? await LinuxUserDirectories.load(homeDirectory)
        : await widget.userDirectoryLoader!(homeDirectory);
    if (!mounted || _homeDirectory != homeDirectory) return;
    setState(() => _quickLocationPaths = locations);
  }

  String get _systemHomeDirectory =>
      Platform.environment['HOME']?.trim().isNotEmpty == true
          ? Platform.environment['HOME']!
          : Directory.current.path;

  Future<List<FileSystemEntity>> _loadDirectory(String directoryPath) async {
    final loadedEntities = widget.directoryLoader == null
        ? await Directory(directoryPath).list(followLinks: false).toList()
        : await widget.directoryLoader!(directoryPath);
    final entities = loadedEntities.where((entity) {
      if (entity is Directory) return true;
      if (entity is! File) return false;
      return RpMediaHelper.isMediaFile(entity.path) ||
          ((_imagePreviewOnHover || _thumbnailView) &&
              _isPreviewableImage(entity.path));
    }).toList();
    entities.sort((first, second) {
      if ((first is Directory) != (second is Directory)) {
        return first is Directory ? -1 : 1;
      }
      return path
          .basename(first.path)
          .toLowerCase()
          .compareTo(path.basename(second.path).toLowerCase());
    });
    return entities;
  }

  void _navigateTo(String directoryPath) {
    final trimmedPath = directoryPath.trim();
    if (trimmedPath.isEmpty) return;
    setState(() {
      _directoryPath = path.normalize(trimmedPath);
      _pathController.text = _directoryPath;
      _directoryContents = _loadDirectory(_directoryPath);
      _fileStats.clear();
      _videoThumbnails.clear();
    });
  }

  Future<void> _openFile(FileSystemEntity entity) async {
    if (entity is Directory) {
      _navigateTo(entity.path);
      return;
    }
    if (entity is! File) return;

    try {
      await ControlsController.to.openFilePath(entity.path);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenFile.trParams({
          'file': path.basename(entity.path),
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> _addDirectoryFiles(List<FileSystemEntity> entities) async {
    final files = entities.whereType<File>().toList();
    if (files.isEmpty) {
      RpSnackbar.info(message: LocaleKeys.navigatorNoMediaInFolder.tr);
      return;
    }
    AlbumContentController.to.addItemsToPlaylistContent(
      files
          .map(
            (file) => PlaylistItem(
              name: path.basename(file.path),
              location: file.path,
              isDirectory: false,
              type: RpMediaHelper.getPlaylistItemType(file.path),
            ),
          )
          .toList(),
    );
    RpSnackbar.success(
      message: LocaleKeys.navigatorAddedFilesToPlaylist
          .trParams({'count': files.length.toString()}),
    );
  }

  Future<void> _openUrlNavigatorEntry(Album album) async {
    final albums = AlbumController.to.albums;
    final index = albums.indexWhere((candidate) => candidate.id == album.id);
    if (index < 0) return;
    await AlbumController.to.updateSelectedAlbumIndex(index);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _openEnteredUrl() async {
    try {
      await ControlsController.to.openUrl(_urlController.text.trim());
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotOpenUrl
            .trParams({'error': error.toString()}),
      );
    }
  }

  Future<void> _openSettings() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const NavigatorSettingsDialog(),
    );
    if (saved != true || !mounted) return;
    final settings = SettingsController.to.settings;
    final configuredHome = settings.navigatorHomeDirectory;
    setState(() {
      _homeDirectory =
          configuredHome.isEmpty ? _systemHomeDirectory : configuredHome;
      _sidebarWidth = settings.navigatorSidebarWidth;
      _opacityPercent = settings.navigatorOpacityPercent;
      _fontScalePercent = settings.navigatorFontScalePercent;
      _showDesktop = settings.navigatorShowDesktop;
      _showDownloads = settings.navigatorShowDownloads;
      _showVideos = settings.navigatorShowVideos;
      _showMusic = settings.navigatorShowMusic;
      _showPictures = settings.navigatorShowPictures;
      _showDocuments = settings.navigatorShowDocuments;
      _showSearch = settings.navigatorShowSearch;
      _showMountedLocations = settings.navigatorShowMountedLocations;
      _showAlbumSection = settings.navigatorShowAlbumSection;
      _showUrlSection = settings.navigatorShowUrlSection;
      _showMenuSection = settings.navigatorShowMenuSection;
      _showSubtitleSection = settings.navigatorShowSubtitleSection;
      _showRemoteSection = settings.navigatorShowRemoteSection;
      _showBookmarkSection = settings.navigatorShowBookmarkSection;
      _showCurrentFileSection = settings.navigatorShowCurrentFileSection;
      _showChapterSection = settings.navigatorShowChapterSection;
      _imagePreviewOnHover = settings.navigatorImagePreviewOnHover;
      _tileView = settings.navigatorTileView;
      _detailsView = settings.navigatorDetailsView;
      _thumbnailView = settings.navigatorThumbnailView;
      _windowSizePreset = settings.navigatorWindowSizePreset;
      _customSizePercent = settings.navigatorCustomSizePercent;
      _backgroundColor = settings.navigatorBackgroundColor;
      _sidebarColor = settings.navigatorSidebarColor;
      _textColor = settings.navigatorTextColor;
      _secondaryTextColor = settings.navigatorSecondaryTextColor;
      _fontFamily = settings.navigatorFontFamily;
      if (!_isSectionVisible(_section)) _section = _NavigatorSection.file;
    });
    if (!_showSearch) _searchController.clear();
    _loadQuickLocationPaths();
    _navigateTo(_homeDirectory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pathController.dispose();
    _urlController.dispose();
    _sceneSubtitleSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final automaticSize =
        _windowSizePreset == NavigatorWindowSizePreset.automatic;
    final fullscreen =
        _windowSizePreset == NavigatorWindowSizePreset.fullscreen;
    final targetSize = switch (_windowSizePreset) {
      NavigatorWindowSizePreset.automatic => Size(
          (screenSize.width - 40).clamp(280.0, 1100.0),
          (screenSize.height - 60).clamp(300.0, 720.0),
        ),
      NavigatorWindowSizePreset.size640x480 => const Size(640, 480),
      NavigatorWindowSizePreset.size800x600 => const Size(800, 600),
      NavigatorWindowSizePreset.size1024x768 => const Size(1024, 768),
      NavigatorWindowSizePreset.size1280x1024 => const Size(1280, 1024),
      NavigatorWindowSizePreset.size1920x1080 => const Size(1920, 1080),
      NavigatorWindowSizePreset.fullscreen =>
        Size(screenSize.width, screenSize.height),
      NavigatorWindowSizePreset.custom => Size(
          screenSize.width * _customSizePercent / 100,
          screenSize.height * _customSizePercent / 100,
        ),
    };
    final dialogWidth = automaticSize || fullscreen
        ? targetSize.width
        : _fitDimension(targetSize.width, screenSize.width - 80, 280);
    final dialogHeight = automaticSize || fullscreen
        ? targetSize.height
        : _fitDimension(targetSize.height, screenSize.height - 48, 300);
    final sidebarWidth = _sidebarWidth
        .toDouble()
        .clamp(120.0, (dialogWidth - 180).clamp(120.0, 440.0).toDouble())
        .toDouble();
    final textScale = _fontScalePercent / 100;
    final fontFamily = _fontFamily.isEmpty ? null : _fontFamily;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme
            .apply(fontSizeFactor: textScale, fontFamily: fontFamily),
        primaryTextTheme: theme.primaryTextTheme
            .apply(fontSizeFactor: textScale, fontFamily: fontFamily),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: Color(_secondaryTextColor),
          fontSize: 14 * textScale,
          fontFamily: fontFamily,
        ),
        child: Opacity(
          opacity: _opacityPercent / 100,
          child: Dialog(
            insetPadding: fullscreen ? EdgeInsets.zero : null,
            backgroundColor: Color(_backgroundColor),
            child: SizedBox(
              width: dialogWidth,
              height: dialogHeight,
              child: Column(
                children: [
                  _buildTitleBar(),
                  Expanded(
                    child: Row(
                      children: [
                        SizedBox(
                          width: sidebarWidth,
                          child: Material(
                            key: const ValueKey('navigator-sidebar'),
                            color: Color(_sidebarColor),
                            child: _buildSectionList(),
                          ),
                        ),
                        const VerticalDivider(
                          width: 1,
                          color: RpColors.black_600,
                        ),
                        Expanded(child: _buildSelectedSection()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _fitDimension(double desired, double available, double minimum) {
    final maximum = available > 0 ? available : minimum;
    final lowerBound = maximum < minimum ? maximum : minimum;
    return desired.clamp(lowerBound, maximum).toDouble();
  }

  Widget _buildTitleBar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: RpColors.gray_800,
        border: Border(bottom: BorderSide(color: RpColors.black_600)),
      ),
      child: Row(
        children: [
          Text(
            _section.localeKey.tr,
            style: TextStyle(
              color: Color(_textColor),
              fontSize: 16 * _fontScalePercent / 100,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: LocaleKeys.navigatorSettings.tr,
            onPressed: _openSettings,
            icon: Icon(
              Icons.settings_outlined,
              color: Color(_secondaryTextColor),
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.close,
              color: Color(_secondaryTextColor),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionList() {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      children: [
        for (final section in _NavigatorSection.values)
          if (_isSectionVisible(section))
            ListTile(
              selected: _section == section,
              selectedTileColor: RpColors.black_600,
              leading: Icon(section.icon, color: Color(_secondaryTextColor)),
              title: Text(
                section.localeKey.tr,
                style: TextStyle(color: Color(_textColor)),
              ),
              onTap: () => _selectSection(section),
            ),
      ],
    );
  }

  bool _isSectionVisible(_NavigatorSection section) => switch (section) {
        _NavigatorSection.file => true,
        _NavigatorSection.scenes => Platform.isLinux,
        _NavigatorSection.subtitles => _showSubtitleSection,
        _NavigatorSection.album => _showAlbumSection,
        _NavigatorSection.url => _showUrlSection,
        _NavigatorSection.remote => _showRemoteSection,
        _NavigatorSection.bookmarks => _showBookmarkSection,
        _NavigatorSection.currentFile => _showCurrentFileSection,
        _NavigatorSection.chapters => _showChapterSection,
        _NavigatorSection.menu => _showMenuSection,
      };

  void _selectSection(_NavigatorSection section) {
    setState(() {
      _section = section;
      if (section == _NavigatorSection.chapters) {
        _chapterLoadFuture = null;
      }
    });
  }

  Widget _buildSelectedSection() {
    return switch (_section) {
      _NavigatorSection.file => _buildFileNavigator(),
      _NavigatorSection.scenes => _buildScenesNavigator(),
      _NavigatorSection.subtitles => _buildSubtitleNavigator(),
      _NavigatorSection.album => _buildAlbumNavigator(),
      _NavigatorSection.url => _buildUrlNavigator(),
      _NavigatorSection.remote => _buildRemoteServersNavigator(),
      _NavigatorSection.bookmarks => _buildBookmarksNavigator(),
      _NavigatorSection.currentFile => _buildCurrentFileNavigator(),
      _NavigatorSection.chapters => _buildChapterNavigator(),
      _NavigatorSection.menu => _buildMenuNavigator(),
    };
  }

  Widget _buildScenesNavigator() {
    final theme = Theme.of(context);
    final labels = {
      _SceneCategory.timeBased: LocaleKeys.navigatorScenesTimeBased.tr,
      _SceneCategory.markerBased: LocaleKeys.navigatorScenesMarkerBased.tr,
      _SceneCategory.subtitleBased: LocaleKeys.navigatorScenesSubtitleBased.tr,
      _SceneCategory.keyframeBased: LocaleKeys.navigatorScenesKeyframeBased.tr,
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<_SceneCategory>(
            segments: [
              for (final category in _SceneCategory.values)
                if (category != _SceneCategory.keyframeBased ||
                    Platform.isLinux)
                  ButtonSegment(
                    value: category,
                    label: Text(labels[category]!),
                  ),
            ],
            selected: {_sceneCategory},
            showSelectedIcon: false,
            style: theme.segmentedButtonTheme.style,
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                setState(() => _sceneCategory = selection.first);
              }
            },
          ),
        ),
        const Divider(height: 1, color: RpColors.black_600),
        Expanded(
          child: switch (_sceneCategory) {
            _SceneCategory.timeBased => _buildChapterNavigator(),
            _SceneCategory.markerBased => _buildBookmarksNavigator(),
            _SceneCategory.subtitleBased => _buildSubtitleScenes(),
            _SceneCategory.keyframeBased => _buildKeyframeScenes(),
          },
        ),
      ],
    );
  }

  Widget _buildKeyframeScenes() {
    return FutureBuilder<List<Duration>>(
      future: KeyframeNavigationController.to.loadCurrentKeyframes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                LocaleKeys.keyframeIndexFailed.trParams({
                  'error': snapshot.error.toString(),
                }),
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(_secondaryTextColor)),
              ),
            ),
          );
        }
        final keyframes = snapshot.data ?? const <Duration>[];
        if (keyframes.isEmpty) {
          return Center(
            child: Text(
              LocaleKeys.keyframeIndexEmpty.tr,
              style: TextStyle(color: Color(_secondaryTextColor)),
            ),
          );
        }
        return ListView.builder(
          itemCount: keyframes.length,
          itemBuilder: (context, index) {
            final position = keyframes[index];
            return ListTile(
              key: ValueKey('navigator-keyframe-$index'),
              dense: true,
              leading: const Icon(Icons.key),
              title: Text(
                formatSubtitleCueTimestamp(position.inMilliseconds),
                style: TextStyle(color: Color(_textColor)),
              ),
              subtitle: Text(
                LocaleKeys.navigatorKeyframeIndex.trParams({
                  'index': (index + 1).toString(),
                  'count': keyframes.length.toString(),
                }),
                style: TextStyle(color: Color(_secondaryTextColor)),
              ),
              onTap: () => _seekToScene(position),
            );
          },
        );
      },
    );
  }

  Widget _buildSubtitleScenes() {
    final document = _sceneSubtitleDocument;
    final cues = document?.cues ?? const <SubtitleCue>[];
    final filteredCues = cues.where((cue) {
      if (_sceneSubtitleSearchQuery.isEmpty) return true;
      return cue.text.toLowerCase().contains(_sceneSubtitleSearchQuery) ||
          formatSubtitleCueTimestamp(cue.startMilliseconds)
              .contains(_sceneSubtitleSearchQuery);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _sceneSubtitlePath ?? LocaleKeys.navigatorScenesNoSubtitle.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Color(_secondaryTextColor)),
                ),
              ),
              TextButton.icon(
                onPressed: _openSceneSubtitle,
                icon: const Icon(Icons.folder_open),
                label: Text(LocaleKeys.navigatorScenesChooseSubtitle.tr),
              ),
            ],
          ),
        ),
        if (document != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: TextField(
              controller: _sceneSubtitleSearchController,
              style: TextStyle(color: Color(_textColor)),
              decoration: InputDecoration(
                isDense: true,
                hintText: LocaleKeys.navigatorSearchSubtitleCues.tr,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) => setState(
                () => _sceneSubtitleSearchQuery = value.trim().toLowerCase(),
              ),
            ),
          ),
        Expanded(
          child: document == null
              ? Center(
                  child: Text(
                    LocaleKeys.navigatorScenesChooseSubtitleHelp.tr,
                    style: TextStyle(color: Color(_secondaryTextColor)),
                    textAlign: TextAlign.center,
                  ),
                )
              : filteredCues.isEmpty
                  ? Center(
                      child: Text(
                        LocaleKeys.navigatorScenesNoSubtitleCues.tr,
                        style: TextStyle(color: Color(_secondaryTextColor)),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredCues.length,
                      itemBuilder: (context, index) {
                        final cue = filteredCues[index];
                        final timestamp = formatSubtitleCueTimestamp(
                          cue.startMilliseconds,
                        );
                        return ListTile(
                          key: ValueKey('navigator-scene-cue-$index'),
                          dense: true,
                          leading: const Icon(Icons.subtitles_outlined),
                          title: Text(
                            cue.text.replaceAll('\n', ' ').trim(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Color(_textColor)),
                          ),
                          subtitle: Text(
                            timestamp,
                            style: TextStyle(color: Color(_secondaryTextColor)),
                          ),
                          onTap: () => _seekToScene(
                            Duration(milliseconds: cue.startMilliseconds),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Future<void> _openSceneSubtitle() async {
    try {
      final subtitle = widget.sceneSubtitleLoader == null
          ? await _pickSceneSubtitle()
          : await widget.sceneSubtitleLoader!();
      if (subtitle == null) return;
      if (!mounted) return;
      setState(() {
        _sceneSubtitleDocument = subtitle.document;
        _sceneSubtitlePath = subtitle.path;
        _sceneSubtitleSearchController.clear();
        _sceneSubtitleSearchQuery = '';
      });
      if (Get.isRegistered<PlaybackSectionRepeatController>()) {
        PlaybackSectionRepeatController.to.setSubtitleCues(
          subtitle.document.cues,
          source: subtitle.path,
        );
      }
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.subtitleEditorOpenFailed.trParams({
            'error': error.toString(),
          }),
        );
      }
    }
  }

  Future<NavigatorSubtitleLoadResult?> _pickSceneSubtitle() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );
    final subtitlePath = result?.files.single.path;
    if (subtitlePath == null) return null;
    final document = SubtitleDocument.parse(
      await File(subtitlePath).readAsString(),
      format: SubtitleDocumentFormatFromPath.fromPath(subtitlePath),
    );
    return (path: subtitlePath, document: document);
  }

  Future<void> _seekToScene(Duration position) async {
    try {
      if (widget.sceneSubtitleSeeker != null) {
        await widget.sceneSubtitleSeeker!(position);
      } else {
        await ControlsController.to.seekTo(position);
      }
    } catch (error) {
      if (mounted) {
        RpSnackbar.error(
          message: LocaleKeys.navigatorCouldNotSeekScene.trParams({
            'error': error.toString(),
          }),
        );
      }
    }
  }

  Widget _buildSubtitleNavigator() {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: LocaleKeys.navigatorOpenSubtitleNavigator.tr,
            onPressed: () => Get.dialog(const SubtitleNavigatorDialog()),
            icon: const Icon(Icons.open_in_new),
          ),
        ),
        Expanded(
          child: SubtitleNavigatorPanel(
            textColor: _textColor,
            secondaryTextColor: _secondaryTextColor,
            previewOnHover: _imagePreviewOnHover,
          ),
        ),
      ],
    );
  }

  Widget _buildRemoteServersNavigator() {
    return Obx(() {
      final albums = AlbumController.to.albums
          .where((album) => album.type == AlbumType.remoteFileNavigator)
          .toList();
      if (albums.isEmpty) {
        return Center(
          child: Text(
            LocaleKeys.navigatorNoSavedNavigators.tr,
            style: TextStyle(color: Color(_secondaryTextColor)),
          ),
        );
      }
      return ListView.builder(
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];
          final location = '${album.remoteProtocol}://${album.remoteHost}';
          return _withMetadataPreview(
            title: album.name,
            details: location,
            child: ListTile(
              leading: Icon(
                Icons.cloud_outlined,
                color: Color(_secondaryTextColor),
              ),
              title: Text(
                album.name,
                style: TextStyle(color: Color(_textColor)),
              ),
              subtitle: Text(
                location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(_secondaryTextColor)),
              ),
              onTap: () => _openUrlNavigatorEntry(album),
            ),
          );
        },
      );
    });
  }

  Widget _buildBookmarksNavigator() {
    final bookmarkController = BookmarkController.to;
    final playbackController = VideoAndControlController.to;
    return Obx(() {
      final video = playbackController.currentVideo.value;
      final bookmarks = bookmarkController.bookmarks;
      if (video == null || bookmarks.isEmpty) {
        return Center(
          child: Text(
            video == null
                ? LocaleKeys.navigatorNoCurrentFile.tr
                : LocaleKeys.navigatorNoBookmarks.tr,
            style: TextStyle(color: Color(_secondaryTextColor)),
          ),
        );
      }
      return ListView.builder(
        itemCount: bookmarks.length,
        itemBuilder: (context, index) {
          final bookmark = bookmarks[index];
          final title = bookmark.name.trim().isEmpty
              ? bookmark.formattedTimestamp
              : bookmark.name;
          return _withMetadataPreview(
            title: title,
            details: bookmark.formattedTimestamp,
            child: ListTile(
              dense: true,
              leading: Icon(
                Icons.bookmark_outline,
                color: Color(_secondaryTextColor),
              ),
              title: Text(
                title,
                style: TextStyle(color: Color(_textColor)),
              ),
              subtitle: Text(
                bookmark.formattedTimestamp,
                style: TextStyle(color: Color(_secondaryTextColor)),
              ),
              onTap: () => bookmarkController.jumpToBookmark(index),
            ),
          );
        },
      );
    });
  }

  Widget _buildCurrentFileNavigator() {
    final playbackController = VideoAndControlController.to;
    return Obx(() {
      final video = playbackController.currentVideo.value;
      if (video == null) {
        return Center(
          child: Text(
            LocaleKeys.navigatorNoCurrentFile.tr,
            style: TextStyle(color: Color(_secondaryTextColor)),
          ),
        );
      }
      final location = video.location;
      final file = File(location);
      final isLocalFile = path.isAbsolute(location) && file.existsSync();
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              path.basename(location),
              style: TextStyle(
                color: Color(_textColor),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _withMetadataPreview(
              title: path.basename(location),
              details: location,
              child: SelectableText(
                location,
                style: TextStyle(color: Color(_secondaryTextColor)),
              ),
            ),
            if (isLocalFile) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  _selectSection(_NavigatorSection.file);
                  _navigateTo(path.dirname(location));
                },
                icon: const Icon(Icons.folder_open),
                label: Text(LocaleKeys.navigatorOpenContainingFolder.tr),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildChapterNavigator() {
    if (widget.chapterLoader != null) {
      return _buildChapterContent(null, isTestLoader: true);
    }
    return Obx(
      () => _buildChapterContent(
        VideoAndControlController.to.currentVideo.value,
        isTestLoader: false,
      ),
    );
  }

  Widget _buildChapterContent(
    VideoOrAudioItem? video, {
    required bool isTestLoader,
  }) {
    if (!isTestLoader && video == null) {
      return Center(
        child: Text(
          LocaleKeys.navigatorNoCurrentFile.tr,
          style: TextStyle(color: Color(_secondaryTextColor)),
        ),
      );
    }
    if (!isTestLoader &&
        SettingsController.to.settings.playbackBackend !=
            PlaybackBackendKind.mpv) {
      return Center(
        child: Text(
          LocaleKeys.navigatorChaptersMpvOnly.tr,
          style: TextStyle(color: Color(_secondaryTextColor)),
        ),
      );
    }
    if (!isTestLoader && video != null && _chapterSource != video.location) {
      _chapterSource = video.location;
      _chapterLoadFuture = null;
    }
    final chapters = _chapterLoadFuture ??= _loadChapters();
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: LocaleKeys.navigatorChapters.tr,
            onPressed: () => setState(() => _chapterLoadFuture = null),
            icon: const Icon(Icons.refresh),
          ),
        ),
        const Divider(height: 1, color: RpColors.black_600),
        Expanded(
          child: FutureBuilder<List<NavigatorChapter>>(
            future: chapters,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      LocaleKeys.navigatorCouldNotLoadChapters.trParams({
                        'error': snapshot.error.toString(),
                      }),
                      style: TextStyle(color: Color(_secondaryTextColor)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data!;
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    LocaleKeys.navigatorNoChapters.tr,
                    style: TextStyle(color: Color(_secondaryTextColor)),
                  ),
                );
              }
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final chapter = items[index];
                  final position = _formatChapterPosition(chapter.position);
                  return _withMetadataPreview(
                    title: chapter.title,
                    details: position,
                    child: ListTile(
                      dense: true,
                      leading: Text(
                        '${chapter.index + 1}',
                        style: TextStyle(color: Color(_secondaryTextColor)),
                      ),
                      title: Text(
                        chapter.title,
                        style: TextStyle(color: Color(_textColor)),
                      ),
                      subtitle: Text(
                        position,
                        style: TextStyle(color: Color(_secondaryTextColor)),
                      ),
                      onTap: () => _seekToChapter(chapter.position),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<List<NavigatorChapter>> _loadChapters() async {
    final injectedLoader = widget.chapterLoader;
    if (injectedLoader != null) return injectedLoader();

    final player = VideoPlayer.getInstance;
    final countValue = await player.getProperty('chapter-list/count');
    final count = int.tryParse(countValue.trim());
    if (count == null || count < 0 || count > 500) {
      throw FormatException('Invalid chapter count: $countValue');
    }

    final chapters = <NavigatorChapter>[];
    for (var index = 0; index < count; index++) {
      final timeValue = await player.getProperty('chapter-list/$index/time');
      final seconds = double.tryParse(timeValue.trim());
      if (seconds == null || !seconds.isFinite || seconds < 0) {
        throw FormatException(
          'Invalid chapter timestamp at index $index: $timeValue',
        );
      }
      final titleValue =
          (await player.getProperty('chapter-list/$index/title')).trim();
      chapters.add(
        NavigatorChapter(
          index: index,
          title: titleValue.isEmpty || titleValue == 'null'
              ? 'Chapter ${index + 1}'
              : titleValue,
          position: Duration(milliseconds: (seconds * 1000).round()),
        ),
      );
    }
    return chapters;
  }

  Future<void> _seekToChapter(Duration position) async {
    try {
      if (widget.chapterSeeker != null) {
        await widget.chapterSeeker!(position);
      } else {
        await ControlsController.to.seekTo(position);
      }
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotSeekChapter.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  String _formatChapterPosition(Duration position) {
    final hours = position.inHours;
    final minutes = position.inMinutes.remainder(60);
    final seconds = position.inSeconds.remainder(60);
    final time = [
      if (hours > 0) hours.toString().padLeft(2, '0'),
      minutes.toString().padLeft(2, '0'),
      seconds.toString().padLeft(2, '0'),
    ];
    return time.join(':');
  }

  Widget _buildFileNavigator() {
    final home = _homeDirectory;
    final quickLocations = <({String label, String path, bool visible})>[
      (label: LocaleKeys.navigatorHome.tr, path: home, visible: true),
      (
        label: LocaleKeys.navigatorDesktop.tr,
        path: _quickLocationPaths[LinuxUserDirectories.desktop]!,
        visible: _showDesktop,
      ),
      (
        label: LocaleKeys.navigatorDownloads.tr,
        path: _quickLocationPaths[LinuxUserDirectories.downloads]!,
        visible: _showDownloads,
      ),
      (
        label: LocaleKeys.navigatorVideos.tr,
        path: _quickLocationPaths[LinuxUserDirectories.videos]!,
        visible: _showVideos,
      ),
      (
        label: LocaleKeys.navigatorMusic.tr,
        path: _quickLocationPaths[LinuxUserDirectories.music]!,
        visible: _showMusic,
      ),
      (
        label: LocaleKeys.navigatorPictures.tr,
        path: _quickLocationPaths[LinuxUserDirectories.pictures]!,
        visible: _showPictures,
      ),
      (
        label: LocaleKeys.navigatorDocuments.tr,
        path: _quickLocationPaths[LinuxUserDirectories.documents]!,
        visible: _showDocuments,
      ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Wrap(
            spacing: 4,
            children: [
              for (final location in quickLocations)
                if (location.visible && Directory(location.path).existsSync())
                  TextButton(
                    onPressed: () => _navigateTo(location.path),
                    child: Text(location.label),
                  ),
              if (_showMountedLocations)
                FutureBuilder<List<LinuxMountedLocation>>(
                  future: _mountedLocations,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        LocaleKeys.navigatorCouldNotListMountedLocations
                            .trParams({'error': snapshot.error.toString()}),
                        style: TextStyle(color: Color(_secondaryTextColor)),
                      );
                    }
                    if (!snapshot.hasData) return const SizedBox.shrink();
                    return Wrap(
                      spacing: 4,
                      children: [
                        for (final location in snapshot.data!)
                          Tooltip(
                            message: location.path,
                            child: TextButton.icon(
                              onPressed: () => _navigateTo(location.path),
                              icon: const Icon(Icons.storage, size: 16),
                              label: Text(location.name),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: LocaleKeys.navigatorParentFolder.tr,
                onPressed: () {
                  final parent = path.dirname(_directoryPath);
                  if (parent != _directoryPath) _navigateTo(parent);
                },
                icon: const Icon(Icons.arrow_upward),
              ),
              Expanded(
                child: TextField(
                  controller: _pathController,
                  style: TextStyle(color: Color(_textColor)),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LocaleKeys.navigatorLocation.tr,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: _navigateTo,
                ),
              ),
              IconButton(
                tooltip: LocaleKeys.navigatorGoToLocation.tr,
                onPressed: () => _navigateTo(_pathController.text),
                icon: const Icon(Icons.arrow_forward),
              ),
              IconButton(
                tooltip: LocaleKeys.navigatorAddSupportedFiles.tr,
                onPressed: () async {
                  final entities = await _directoryContents;
                  if (mounted) await _addDirectoryFiles(entities);
                },
                icon: const Icon(Icons.playlist_add),
              ),
            ],
          ),
        ),
        if (_showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: Color(_textColor)),
              decoration: InputDecoration(
                isDense: true,
                hintText: LocaleKeys.navigatorSearchFilesFolders.tr,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        Expanded(
          child: FutureBuilder<List<FileSystemEntity>>(
            future: _directoryContents,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      LocaleKeys.navigatorCouldNotList.trParams({
                        'path': _directoryPath,
                        'error': snapshot.error.toString(),
                      }),
                      style: TextStyle(color: Color(_secondaryTextColor)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final query = _searchController.text.trim().toLowerCase();
              final entities = (snapshot.data ?? const <FileSystemEntity>[])
                  .where((entity) =>
                      path.basename(entity.path).toLowerCase().contains(query))
                  .toList();
              if (entities.isEmpty) {
                return Center(
                  child: Text(
                    LocaleKeys.navigatorNoSupportedItems.tr,
                    style: TextStyle(color: Color(_secondaryTextColor)),
                  ),
                );
              }
              if (_detailsView) {
                return ListView.builder(
                  itemCount: entities.length,
                  itemBuilder: (context, index) => _withMediaPreview(
                    entities[index],
                    _buildFileDetailsTile(entities[index]),
                  ),
                );
              }
              if (_thumbnailView) {
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: entities.length,
                  itemBuilder: (context, index) =>
                      _buildThumbnailTile(entities[index]),
                );
              }
              return _tileView
                  ? GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 180,
                        childAspectRatio: 1.35,
                      ),
                      itemCount: entities.length,
                      itemBuilder: (context, index) => _withMediaPreview(
                        entities[index],
                        _buildFileTile(entities[index]),
                      ),
                    )
                  : ListView.builder(
                      itemCount: entities.length,
                      itemBuilder: (context, index) => _withMediaPreview(
                        entities[index],
                        _buildFileListTile(entities[index]),
                      ),
                    );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFileListTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    return ListTile(
      dense: true,
      leading: Icon(
        isDirectory ? Icons.folder : Icons.play_circle_outline,
        color: isDirectory ? Colors.amber : Color(_secondaryTextColor),
      ),
      title: Text(
        path.basename(entity.path),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Color(_textColor)),
      ),
      subtitle: isDirectory
          ? null
          : Text(
              path.extension(entity.path).toUpperCase(),
              style: TextStyle(color: Color(_secondaryTextColor)),
            ),
      onTap: () => _openFile(entity),
    );
  }

  Widget _buildFileTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    return Card(
      color: RpColors.gray_800,
      child: InkWell(
        onTap: () => _openFile(entity),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isDirectory ? Icons.folder : Icons.play_circle_outline,
                color: isDirectory ? Colors.amber : Color(_secondaryTextColor),
                size: 30,
              ),
              const SizedBox(height: 6),
              Text(
                path.basename(entity.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(_textColor)),
              ),
              if (!isDirectory)
                Text(
                  path.extension(entity.path).toUpperCase(),
                  style: TextStyle(color: Color(_secondaryTextColor)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    final isImage = !isDirectory && _isPreviewableImage(entity.path);
    final isVideo = !isDirectory && _isVideoFile(entity.path);
    final Widget thumbnail;
    if (isDirectory) {
      thumbnail = const Icon(Icons.folder, color: Colors.amber, size: 52);
    } else if (isImage) {
      thumbnail = Image.file(
        File(entity.path),
        fit: BoxFit.contain,
        cacheWidth: 320,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.broken_image_outlined,
          color: Color(_secondaryTextColor),
          size: 40,
        ),
      );
    } else if (isVideo) {
      thumbnail = _VideoThumbnailPreview(
        filePath: entity.path,
        loader: _loadVideoThumbnail,
        secondaryTextColor: _secondaryTextColor,
      );
    } else {
      thumbnail = Icon(
        Icons.play_circle_outline,
        color: Color(_secondaryTextColor),
        size: 48,
      );
    }

    return Card(
      color: RpColors.gray_800,
      child: InkWell(
        onTap: () => _openFile(entity),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: SizedBox.expand(
                  child: Center(child: thumbnail),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                path.basename(entity.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Color(_textColor)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileDetailsTile(FileSystemEntity entity) {
    final isDirectory = entity is Directory;
    final stat = _fileStats.putIfAbsent(entity.path, () => entity.stat());
    return FutureBuilder<FileStat>(
      future: stat,
      builder: (context, snapshot) {
        final extension = path.extension(entity.path).replaceFirst('.', '');
        final size = snapshot.hasData
            ? _formatFileSize(snapshot.data!.size)
            : snapshot.hasError
                ? '--'
                : '...';
        final modified = snapshot.hasData
            ? _formatFileModified(snapshot.data!.modified)
            : '...';
        return ListTile(
          dense: true,
          leading: Icon(
            isDirectory ? Icons.folder : Icons.play_circle_outline,
            color: isDirectory ? Colors.amber : Color(_secondaryTextColor),
          ),
          title: Text(
            path.basename(entity.path),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Color(_textColor)),
          ),
          subtitle: Text(
            isDirectory
                ? '${LocaleKeys.navigatorFolderItem.tr} | $modified'
                : '${extension.toUpperCase()} | $size | $modified',
            style: TextStyle(color: Color(_secondaryTextColor)),
          ),
          onTap: () => _openFile(entity),
        );
      },
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatFileModified(DateTime modified) {
    final local = modified.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }

  static const _previewableImageExtensions = {
    '.bmp',
    '.gif',
    '.jpeg',
    '.jpg',
    '.png',
    '.webp',
  };

  bool _isPreviewableImage(String filePath) => _previewableImageExtensions
      .contains(path.extension(filePath).toLowerCase());

  bool _isVideoFile(String filePath) =>
      RpMediaHelper.getPlaylistItemType(filePath) == PlaylistItemType.video;

  Future<Uint8List> _loadVideoThumbnail(String filePath) =>
      _videoThumbnails.putIfAbsent(
        filePath,
        () => widget.videoThumbnailLoader == null
            ? const VideoThumbnailLoader().load(filePath)
            : widget.videoThumbnailLoader!(filePath),
      );

  Widget _withMediaPreview(FileSystemEntity entity, Widget child) {
    if (!_imagePreviewOnHover ||
        entity is! File ||
        !RpMediaHelper.isMediaFile(entity.path)) {
      return child;
    }

    return Tooltip(
      waitDuration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxWidth: 320),
      richMessage: TextSpan(
        style: TextStyle(color: Color(_secondaryTextColor)),
        children: [
          TextSpan(
            text: path.basename(entity.path),
            style: TextStyle(color: Color(_textColor)),
          ),
          TextSpan(text: '\n${entity.path}'),
          if (_isPreviewableImage(entity.path) || _isVideoFile(entity.path))
            const TextSpan(text: '\n'),
          if (_isPreviewableImage(entity.path))
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SizedBox(
                width: 240,
                height: 160,
                child: Image.file(
                  entity,
                  fit: BoxFit.contain,
                  cacheWidth: 480,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.broken_image_outlined,
                    color: Color(_secondaryTextColor),
                    size: 40,
                  ),
                ),
              ),
            )
          else if (_isVideoFile(entity.path))
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SizedBox(
                width: 240,
                height: 160,
                child: _VideoThumbnailPreview(
                  filePath: entity.path,
                  loader: _loadVideoThumbnail,
                  secondaryTextColor: _secondaryTextColor,
                ),
              ),
            ),
        ],
      ),
      child: child,
    );
  }

  Widget _withMetadataPreview({
    required String title,
    required String details,
    required Widget child,
  }) {
    if (!_imagePreviewOnHover || details.trim().isEmpty) return child;
    final safeDetails = redactNavigatorPreviewUri(details);
    return Tooltip(
      waitDuration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(maxWidth: 360),
      richMessage: TextSpan(
        style: TextStyle(color: Color(_secondaryTextColor)),
        children: [
          TextSpan(
            text: title,
            style: TextStyle(color: Color(_textColor)),
          ),
          TextSpan(text: '\n$safeDetails'),
        ],
      ),
      child: child,
    );
  }

  Widget _buildAlbumNavigator() {
    return Obx(() {
      final albums = AlbumController.to.albums;
      final content = AlbumContentController.to.currentContent;
      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                return _withMetadataPreview(
                  title: album.name,
                  details: album.location,
                  child: ListTile(
                    dense: true,
                    selected:
                        AlbumController.to.selectedAlbumIndex.value == index,
                    leading: const Icon(Icons.folder, color: Colors.amber),
                    title: Text(
                      album.name,
                      style: TextStyle(color: Color(_textColor)),
                    ),
                    subtitle: Text(
                      album.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(_secondaryTextColor)),
                    ),
                    onTap: () =>
                        AlbumController.to.updateSelectedAlbumIndex(index),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: RpColors.black_600),
          Expanded(
            child: content.isEmpty
                ? Center(
                    child: Text(
                      LocaleKeys.navigatorNoAlbumItems.tr,
                      style: TextStyle(color: Color(_secondaryTextColor)),
                    ),
                  )
                : ListView.builder(
                    itemCount: content.length,
                    itemBuilder: (context, index) {
                      final item = content[index];
                      return _withMetadataPreview(
                        title: item.name,
                        details: item.location,
                        child: ListTile(
                          dense: true,
                          leading: Icon(
                            item.isDirectory
                                ? Icons.folder
                                : Icons.play_circle_outline,
                            color: item.isDirectory
                                ? Colors.amber
                                : Color(_secondaryTextColor),
                          ),
                          title: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Color(_textColor)),
                          ),
                          onTap: () =>
                              AlbumContentController.to.handleItemOnTap(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  Widget _buildUrlNavigator() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: TextStyle(color: Color(_textColor)),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LocaleKeys.navigatorMediaUrl.tr,
                    hintText: 'https://example.com/video.mp4',
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _openEnteredUrl(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _openEnteredUrl,
                child: Text(LocaleKeys.navigatorOpen.tr),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: RpColors.black_600),
        Expanded(
          child: Obx(() {
            final albums = AlbumController.to.albums
                .where((album) =>
                    album.type == AlbumType.remoteFileNavigator ||
                    album.type == AlbumType.externalPlaylist)
                .toList();
            if (albums.isEmpty) {
              return Center(
                child: Text(
                  LocaleKeys.navigatorNoSavedNavigators.tr,
                  style: TextStyle(color: Color(_secondaryTextColor)),
                ),
              );
            }
            return ListView.builder(
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                final location = album.remoteHost.isNotEmpty
                    ? '${album.remoteProtocol}://${album.remoteHost}'
                    : album.externalSource;
                return _withMetadataPreview(
                  title: album.name,
                  details: location,
                  child: ListTile(
                    leading: Icon(
                      Icons.language,
                      color: Color(_secondaryTextColor),
                    ),
                    title: Text(
                      album.name,
                      style: TextStyle(color: Color(_textColor)),
                    ),
                    subtitle: Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(_secondaryTextColor)),
                    ),
                    onTap: () => _openUrlNavigatorEntry(album),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildMenuNavigator() {
    final menuItems = defaultMenuData
        .where((item) => item.text != LocaleKeys.menuNavigate.tr)
        .toList();
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        for (final item in menuItems) _buildMenuEntry(item),
      ],
    );
  }

  Widget _buildMenuEntry(RpMenuItem item) {
    if (item.hasSubMenu) {
      return ExpansionTile(
        leading: item.icon == null ? null : Icon(item.icon),
        title: Text(item.text, style: TextStyle(color: Color(_textColor))),
        children: [
          for (final child in item.subMenuItems!) _buildMenuEntry(child),
        ],
      );
    }
    return ListTile(
      dense: true,
      leading: item.icon == null ? null : Icon(item.icon),
      title: Text(item.text, style: TextStyle(color: Color(_textColor))),
      enabled: item.enabled,
      onTap: item.enabled
          ? () {
              final action = item.onTap;
              Navigator.of(context).pop();
              action?.call();
            }
          : null,
    );
  }
}
