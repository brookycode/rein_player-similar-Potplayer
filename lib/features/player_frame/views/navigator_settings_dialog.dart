import 'package:rein_player/core/file_picker.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class NavigatorSettingsDialog extends StatefulWidget {
  const NavigatorSettingsDialog({super.key});

  @override
  State<NavigatorSettingsDialog> createState() =>
      _NavigatorSettingsDialogState();
}

class _NavigatorSettingsDialogState extends State<NavigatorSettingsDialog> {
  late final TextEditingController _homeDirectoryController;
  late final TextEditingController _fontFamilyController;
  late final TextEditingController _chapterSkipKeywordsController;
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
  late bool _autoSkipMatchingChapters;
  late NavigatorFileView _fileView;
  late NavigatorWindowSizePreset _windowSizePreset;
  late int _customSizePercent;
  late int _backgroundColor;
  late int _sidebarColor;
  late int _textColor;
  late int _secondaryTextColor;

  @override
  void initState() {
    super.initState();
    final settings = SettingsController.to.settings;
    _homeDirectoryController = TextEditingController(
      text: settings.navigatorHomeDirectory,
    );
    _fontFamilyController = TextEditingController(
      text: settings.navigatorFontFamily,
    );
    _chapterSkipKeywordsController = TextEditingController(
      text: settings.navigatorChapterSkipKeywords,
    );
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
    _autoSkipMatchingChapters = settings.navigatorAutoSkipMatchingChapters;
    _fileView = settings.navigatorDetailsView
        ? NavigatorFileView.details
        : settings.navigatorThumbnailView
        ? NavigatorFileView.thumbnails
        : settings.navigatorTileView
        ? NavigatorFileView.tiles
        : NavigatorFileView.list;
    _windowSizePreset = settings.navigatorWindowSizePreset;
    _customSizePercent = settings.navigatorCustomSizePercent;
    _backgroundColor = settings.navigatorBackgroundColor;
    _sidebarColor = settings.navigatorSidebarColor;
    _textColor = settings.navigatorTextColor;
    _secondaryTextColor = settings.navigatorSecondaryTextColor;
  }

  @override
  void dispose() {
    _homeDirectoryController.dispose();
    _fontFamilyController.dispose();
    _chapterSkipKeywordsController.dispose();
    super.dispose();
  }

  Future<void> _chooseHomeFolder() async {
    try {
      final directory = await FilePicker.getDirectoryPath();
      if (directory != null) _homeDirectoryController.text = directory;
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorCouldNotChooseFolder.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Future<void> _chooseColor({
    required int initialColor,
    required String title,
    required ValueChanged<int> onSelected,
  }) async {
    var selectedColor = Color(initialColor);
    final color = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: Text(title),
          content: SingleChildScrollView(
            child: ColorPicker(
              color: selectedColor,
              onColorChanged: (value) =>
                  setDialogState(() => selectedColor = value),
              pickersEnabled: const {
                ColorPickerType.primary: true,
                ColorPickerType.wheel: true,
                ColorPickerType.both: false,
                ColorPickerType.accent: false,
              },
              enableOpacity: false,
              wheelDiameter: 200,
              wheelHasBorder: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(LocaleKeys.cancel.tr),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(selectedColor),
              child: Text(LocaleKeys.save.tr),
            ),
          ],
        ),
      ),
    );
    if (color != null && mounted) {
      setState(() => onSelected(color.toARGB32()));
    }
  }

  Future<void> _save() async {
    try {
      await SettingsController.to.updateNavigatorPreferences(
        homeDirectory: _homeDirectoryController.text,
        sidebarWidth: _sidebarWidth,
        opacityPercent: _opacityPercent,
        fontScalePercent: _fontScalePercent,
        showDesktop: _showDesktop,
        showDownloads: _showDownloads,
        showVideos: _showVideos,
        showMusic: _showMusic,
        showPictures: _showPictures,
        showDocuments: _showDocuments,
        showSearch: _showSearch,
        showMountedLocations: _showMountedLocations,
        showAlbumSection: _showAlbumSection,
        showUrlSection: _showUrlSection,
        showMenuSection: _showMenuSection,
        showSubtitleSection: _showSubtitleSection,
        showRemoteSection: _showRemoteSection,
        showBookmarkSection: _showBookmarkSection,
        showCurrentFileSection: _showCurrentFileSection,
        showChapterSection: _showChapterSection,
        imagePreviewOnHover: _imagePreviewOnHover,
        autoSkipMatchingChapters: _autoSkipMatchingChapters,
        chapterSkipKeywords: _chapterSkipKeywordsController.text,
        tileView: _fileView == NavigatorFileView.tiles,
        detailsView: _fileView == NavigatorFileView.details,
        thumbnailView: _fileView == NavigatorFileView.thumbnails,
        windowSizePreset: _windowSizePreset,
        customSizePercent: _customSizePercent,
        backgroundColor: _backgroundColor,
        sidebarColor: _sidebarColor,
        textColor: _textColor,
        secondaryTextColor: _secondaryTextColor,
        fontFamily: _fontFamilyController.text,
      );
      RpSnackbar.success(message: LocaleKeys.navigatorSettingsSaved.tr);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.navigatorSettingsSaveFailed.trParams({
          'error': '$error',
        }),
      );
    }
  }

  Widget _preferenceSlider({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
    String suffix = '',
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text('$value$suffix'),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          onChanged: (newValue) => onChanged(newValue.round()),
        ),
      ],
    );
  }

  Widget _locationVisibilityToggle({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: RpColors.gray_900,
      title: Text(
        LocaleKeys.navigatorSettings.tr,
        style: const TextStyle(color: RpColors.white),
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _homeDirectoryController,
                style: const TextStyle(color: RpColors.white),
                decoration: InputDecoration(
                  labelText: LocaleKeys.navigatorHomeFolder.tr,
                  helperText: LocaleKeys.navigatorHomeFolderHint.tr,
                  suffixIcon: IconButton(
                    tooltip: LocaleKeys.navigatorChooseHomeFolder.tr,
                    onPressed: _chooseHomeFolder,
                    icon: const Icon(Icons.folder_open),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _homeDirectoryController.clear,
                  child: Text(LocaleKeys.navigatorUseSystemHome.tr),
                ),
              ),
              const SizedBox(height: 12),
              _preferenceSlider(
                label: LocaleKeys.navigatorSidebarWidth.tr,
                value: _sidebarWidth,
                min: Settings.minNavigatorSidebarWidth,
                max: Settings.maxNavigatorSidebarWidth,
                suffix: ' px',
                onChanged: (value) => setState(() => _sidebarWidth = value),
              ),
              _preferenceSlider(
                label: LocaleKeys.navigatorOpacity.tr,
                value: _opacityPercent,
                min: Settings.minNavigatorOpacityPercent,
                max: Settings.maxNavigatorOpacityPercent,
                suffix: '%',
                onChanged: (value) => setState(() => _opacityPercent = value),
              ),
              _preferenceSlider(
                label: LocaleKeys.navigatorFontScale.tr,
                value: _fontScalePercent,
                min: Settings.minNavigatorFontScalePercent,
                max: Settings.maxNavigatorFontScalePercent,
                suffix: '%',
                onChanged: (value) => setState(() => _fontScalePercent = value),
              ),
              TextField(
                controller: _fontFamilyController,
                decoration: InputDecoration(
                  labelText: LocaleKeys.navigatorFontFamily.tr,
                  helperText: LocaleKeys.navigatorFontFamilyHint.tr,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(LocaleKeys.navigatorView.tr),
              ),
              const SizedBox(height: 6),
              SegmentedButton<NavigatorFileView>(
                segments: [
                  ButtonSegment(
                    value: NavigatorFileView.list,
                    label: Text(LocaleKeys.navigatorListView.tr),
                    icon: const Icon(Icons.view_list),
                  ),
                  ButtonSegment(
                    value: NavigatorFileView.tiles,
                    label: Text(LocaleKeys.navigatorTileView.tr),
                    icon: const Icon(Icons.grid_view),
                  ),
                  ButtonSegment(
                    value: NavigatorFileView.details,
                    label: Text(LocaleKeys.navigatorDetailsView.tr),
                    icon: const Icon(Icons.view_list_outlined),
                  ),
                  ButtonSegment(
                    value: NavigatorFileView.thumbnails,
                    label: Text(LocaleKeys.navigatorThumbnailView.tr),
                    icon: const Icon(Icons.photo_library_outlined),
                  ),
                ],
                selected: {_fileView},
                onSelectionChanged: (selection) =>
                    setState(() => _fileView = selection.first),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorPreviewOnHover.tr,
                value: _imagePreviewOnHover,
                onChanged: (value) =>
                    setState(() => _imagePreviewOnHover = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorShowSearch.tr,
                value: _showSearch,
                onChanged: (value) {
                  if (value != null) setState(() => _showSearch = value);
                },
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorMountedLocations.tr,
                value: _showMountedLocations,
                onChanged: (value) =>
                    setState(() => _showMountedLocations = value ?? false),
              ),
              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(LocaleKeys.navigatorSections.tr),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorAlbum.tr,
                value: _showAlbumSection,
                onChanged: (value) =>
                    setState(() => _showAlbumSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorUrl.tr,
                value: _showUrlSection,
                onChanged: (value) =>
                    setState(() => _showUrlSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorMenu.tr,
                value: _showMenuSection,
                onChanged: (value) =>
                    setState(() => _showMenuSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorSubtitles.tr,
                value: _showSubtitleSection,
                onChanged: (value) =>
                    setState(() => _showSubtitleSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorRemoteServers.tr,
                value: _showRemoteSection,
                onChanged: (value) =>
                    setState(() => _showRemoteSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorBookmarks.tr,
                value: _showBookmarkSection,
                onChanged: (value) =>
                    setState(() => _showBookmarkSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorCurrentFile.tr,
                value: _showCurrentFileSection,
                onChanged: (value) =>
                    setState(() => _showCurrentFileSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorChapters.tr,
                value: _showChapterSection,
                onChanged: (value) =>
                    setState(() => _showChapterSection = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorAutoSkipMatchingChapters.tr,
                value: _autoSkipMatchingChapters,
                onChanged: (value) =>
                    setState(() => _autoSkipMatchingChapters = value ?? false),
              ),
              TextField(
                controller: _chapterSkipKeywordsController,
                maxLength: Settings.maxNavigatorChapterSkipKeywordsLength,
                decoration: InputDecoration(
                  labelText: LocaleKeys.navigatorChapterSkipKeywords.tr,
                  helperText: LocaleKeys.navigatorChapterSkipKeywordsHint.tr,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<NavigatorWindowSizePreset>(
                initialValue: _windowSizePreset,
                decoration: InputDecoration(
                  labelText: LocaleKeys.navigatorWindowSize.tr,
                ),
                items: [
                  DropdownMenuItem(
                    value: NavigatorWindowSizePreset.automatic,
                    child: Text(LocaleKeys.navigatorWindowSizeAutomatic.tr),
                  ),
                  const DropdownMenuItem(
                    value: NavigatorWindowSizePreset.size640x480,
                    child: Text('640 × 480'),
                  ),
                  const DropdownMenuItem(
                    value: NavigatorWindowSizePreset.size800x600,
                    child: Text('800 × 600'),
                  ),
                  const DropdownMenuItem(
                    value: NavigatorWindowSizePreset.size1024x768,
                    child: Text('1024 × 768'),
                  ),
                  const DropdownMenuItem(
                    value: NavigatorWindowSizePreset.size1280x1024,
                    child: Text('1280 × 1024'),
                  ),
                  const DropdownMenuItem(
                    value: NavigatorWindowSizePreset.size1920x1080,
                    child: Text('1920 × 1080'),
                  ),
                  DropdownMenuItem(
                    value: NavigatorWindowSizePreset.fullscreen,
                    child: Text(LocaleKeys.navigatorWindowSizeFullscreen.tr),
                  ),
                  DropdownMenuItem(
                    value: NavigatorWindowSizePreset.custom,
                    child: Text(LocaleKeys.navigatorWindowSizeCustom.tr),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _windowSizePreset = value);
                  }
                },
              ),
              if (_windowSizePreset == NavigatorWindowSizePreset.custom)
                _preferenceSlider(
                  label: LocaleKeys.navigatorCustomSizePercent.tr,
                  value: _customSizePercent,
                  min: Settings.minNavigatorCustomSizePercent,
                  max: Settings.maxNavigatorCustomSizePercent,
                  suffix: '%',
                  onChanged: (value) =>
                      setState(() => _customSizePercent = value),
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.navigatorBackgroundColor.tr),
                subtitle: Text(
                  '#${_backgroundColor.toRadixString(16).padLeft(8, '0').toUpperCase()}',
                ),
                trailing: InkWell(
                  onTap: () => _chooseColor(
                    initialColor: _backgroundColor,
                    title: LocaleKeys.navigatorBackgroundColor.tr,
                    onSelected: (value) => _backgroundColor = value,
                  ),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(_backgroundColor),
                      border: Border.all(color: RpColors.white_300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.navigatorSidebarColor.tr),
                subtitle: Text(
                  '#${_sidebarColor.toRadixString(16).padLeft(8, '0').toUpperCase()}',
                ),
                trailing: InkWell(
                  onTap: () => _chooseColor(
                    initialColor: _sidebarColor,
                    title: LocaleKeys.navigatorSidebarColor.tr,
                    onSelected: (value) => _sidebarColor = value,
                  ),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(_sidebarColor),
                      border: Border.all(color: RpColors.white_300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.navigatorTextColor.tr),
                subtitle: Text(
                  '#${_textColor.toRadixString(16).padLeft(8, '0').toUpperCase()}',
                ),
                trailing: InkWell(
                  onTap: () => _chooseColor(
                    initialColor: _textColor,
                    title: LocaleKeys.navigatorTextColor.tr,
                    onSelected: (value) => _textColor = value,
                  ),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(_textColor),
                      border: Border.all(color: RpColors.white_300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.navigatorSecondaryTextColor.tr),
                subtitle: Text(
                  '#${_secondaryTextColor.toRadixString(16).padLeft(8, '0').toUpperCase()}',
                ),
                trailing: InkWell(
                  onTap: () => _chooseColor(
                    initialColor: _secondaryTextColor,
                    title: LocaleKeys.navigatorSecondaryTextColor.tr,
                    onSelected: (value) => _secondaryTextColor = value,
                  ),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Color(_secondaryTextColor),
                      border: Border.all(color: RpColors.white_300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(LocaleKeys.navigatorQuickLocations.tr),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorDesktop.tr,
                value: _showDesktop,
                onChanged: (value) =>
                    setState(() => _showDesktop = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorDownloads.tr,
                value: _showDownloads,
                onChanged: (value) =>
                    setState(() => _showDownloads = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorVideos.tr,
                value: _showVideos,
                onChanged: (value) =>
                    setState(() => _showVideos = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorMusic.tr,
                value: _showMusic,
                onChanged: (value) =>
                    setState(() => _showMusic = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorPictures.tr,
                value: _showPictures,
                onChanged: (value) =>
                    setState(() => _showPictures = value ?? false),
              ),
              _locationVisibilityToggle(
                label: LocaleKeys.navigatorDocuments.tr,
                value: _showDocuments,
                onChanged: (value) =>
                    setState(() => _showDocuments = value ?? false),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            LocaleKeys.cancel.tr,
            style: const TextStyle(color: RpColors.white_300),
          ),
        ),
        ElevatedButton(onPressed: _save, child: Text(LocaleKeys.save.tr)),
      ],
    );
  }
}
