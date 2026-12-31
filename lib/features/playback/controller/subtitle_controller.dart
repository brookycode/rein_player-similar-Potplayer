import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';
import 'package:rein_player/utils/helpers/subtitle_combiner.dart';
import 'package:rein_player/utils/helpers/subtitle_file_auto_reloader.dart';
import 'package:rein_player/utils/helpers/subtitle_search_paths.dart';
import 'package:rein_player/utils/helpers/remote_subtitle_loader.dart';

import '../../settings/models/settings.dart';

class SubtitleController extends GetxController {
  static SubtitleController get to => Get.find();

  final storage = RpLocalStorage();

  final player = VideoAndControlController.to.videoPlayerController.player;

  RxBool isSubtitleEnabled = false.obs;
  final RxList<SubtitleTrack> availableSubtitleTracks = <SubtitleTrack>[].obs;
  final Rx<SubtitleTrack?> currentSubtitleTrack = Rx<SubtitleTrack?>(null);
  String currentSubtitleContent = "";
  String? _lastLoadedSubtitlePath;
  String? _lastLoadedSubtitleUrl;
  List<String>? _lastLoadedCombinedSubtitlePaths;
  String? _baseMpvSubtitleSearchPaths;
  String? _mpvAudioLanguagesBeforeDisc;
  bool _discAudioLanguagesApplied = false;
  String? _mpvSubtitleVisibilityBeforeDisc;
  List<String> _activeExternalSubtitlePaths = const [];
  late final SubtitleFileAutoReloader _subtitleFileAutoReloader =
      SubtitleFileAutoReloader(
    onFileChanged: _reloadActiveExternalSubtitles,
    onError: _showSubtitleOperationError,
  );
  StreamSubscription<Tracks>? _tracksSubscription;
  StreamSubscription<Track>? _trackSubscription;
  StreamSubscription<List<SubtitleTrack>>? _nativeTracksSubscription;
  StreamSubscription<SubtitleTrack?>? _nativeTrackSubscription;

  @override
  void onInit() async {
    super.onInit();
    _setupSubtitleTrackListener();
    final settingsData = await storage.readData(RpKeysConstants.settingsKey);
    if (settingsData != null) {
      final settings = Settings.fromJson((settingsData));
      isSubtitleEnabled.value = settings.isSubtitleEnabled;
    }
  }

  Future<bool> loadSubtitleFromUrl(String url) async {
    if (!_requireMpvBackend()) return false;
    final loader = RemoteSubtitleLoader();
    try {
      final content = await loader.load(url);
      await player.setSubtitleTrack(SubtitleTrack.data(content));
      currentSubtitleContent = content;
      _lastLoadedSubtitlePath = null;
      _lastLoadedSubtitleUrl = url.trim();
      _lastLoadedCombinedSubtitlePaths = null;
      _activeExternalSubtitlePaths = const [];
      isSubtitleEnabled.value = true;
      await refreshSubtitleFileAutoReload();
      RpSnackbar.success(
        title: LocaleKeys.snackSubtitleLoaded.tr,
        message: LocaleKeys.snackSubtitleLoadedMsg.tr,
      );
      return true;
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
      return false;
    } finally {
      loader.close();
    }
  }

  void _setupSubtitleTrackListener() {
    _updateAvailableSubtitleTracks(player.state.tracks.subtitle);
    currentSubtitleTrack.value = player.state.track.subtitle;

    _tracksSubscription = player.stream.tracks.listen((tracks) {
      _updateAvailableSubtitleTracks(tracks.subtitle);
    });
    _trackSubscription = player.stream.track.listen((track) {
      if (SettingsController.to.settings.playbackBackend !=
          PlaybackBackendKind.mpv) {
        return;
      }
      currentSubtitleTrack.value = track.subtitle;
      if (track.subtitle.id == SubtitleTrack.no().id) {
        isSubtitleEnabled.value = false;
      } else if (track.subtitle.id != SubtitleTrack.auto().id) {
        isSubtitleEnabled.value = true;
      }
    });

    if (Get.isRegistered<NativePlaybackBackendController>()) {
      final nativeController = NativePlaybackBackendController.to;
      _updateNativeSubtitleTracks(nativeController.availableSubtitleTracks);
      _updateNativeSubtitleTrack(nativeController.currentSubtitleTrack.value);
      _nativeTracksSubscription =
          nativeController.availableSubtitleTracks.listen(
        _updateNativeSubtitleTracks,
      );
      _nativeTrackSubscription = nativeController.currentSubtitleTrack.listen(
        _updateNativeSubtitleTrack,
      );
    }
  }

  void _updateAvailableSubtitleTracks(List<SubtitleTrack> tracks) {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      return;
    }
    final autoTrackId = SubtitleTrack.auto().id;
    final noTrackId = SubtitleTrack.no().id;
    availableSubtitleTracks.value = tracks
        .where((track) => track.id != autoTrackId && track.id != noTrackId)
        .toList();
  }

  void _updateNativeSubtitleTracks(List<SubtitleTrack> tracks) {
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      return;
    }
    availableSubtitleTracks.assignAll(tracks);
  }

  void _updateNativeSubtitleTrack(SubtitleTrack? track) {
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      return;
    }
    currentSubtitleTrack.value = track;
    isSubtitleEnabled.value =
        track != null && track.id != SubtitleTrack.no().id;
  }

  static String subtitleTrackDisplayName(SubtitleTrack track) {
    final parts = <String>[
      if (track.title?.trim().isNotEmpty == true) track.title!.trim(),
      if (track.language?.trim().isNotEmpty == true) track.language!.trim(),
    ];
    if (parts.isEmpty) {
      return LocaleKeys.subtitleTrackFallback.trArgsFmt([track.id]);
    }
    return parts.join(' - ');
  }

  static SubtitleTrack? nextSubtitleTrack({
    required List<SubtitleTrack> availableTracks,
    required SubtitleTrack? currentTrack,
    required bool supportsAutomaticTrack,
  }) {
    final noTrackId = SubtitleTrack.no().id;
    final tracks = <SubtitleTrack>[
      if (supportsAutomaticTrack) SubtitleTrack.auto(),
      ...availableTracks.where(
        (track) => track.id != SubtitleTrack.auto().id && track.id != noTrackId,
      ),
      SubtitleTrack.no(),
    ];
    if (!supportsAutomaticTrack && tracks.length == 1) return null;

    final currentIndex = tracks.indexWhere(
      (track) => track.id == currentTrack?.id,
    );
    return tracks[(currentIndex + 1) % tracks.length];
  }

  Future<void> cycleSubtitleTrack() async {
    if (!_requireSubtitleControls()) return;
    final isMpv = SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv;
    final nextTrack = nextSubtitleTrack(
      availableTracks: availableSubtitleTracks,
      currentTrack: currentSubtitleTrack.value,
      supportsAutomaticTrack: isMpv,
    );
    if (nextTrack == null) {
      RpSnackbar.info(message: LocaleKeys.menuNoAdditionalTracks.tr);
    } else if (nextTrack.id == SubtitleTrack.no().id) {
      await disableSubtitle();
    } else {
      await selectSubtitleTrack(nextTrack);
    }
  }

  Future<void> selectAutomaticSubtitleTrack() {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      return Future.value();
    }
    return selectSubtitleTrack(SubtitleTrack.auto());
  }

  Future<void> applyLoadingPreferences({required bool isOpticalDisc}) async {
    final settings = SettingsController.to.settings;
    await VideoPlayer.getInstance.setProperty(
      'sub-auto',
      settings.subtitleAutoLoadMode.mpvValue,
    );
    await VideoPlayer.getInstance.setProperty(
      'slang',
      settings.subtitlePreferredLanguages,
    );
    await VideoPlayer.getInstance.setProperty(
      'sub-codepage',
      settings.subtitleCodepage,
    );
    final mpv = VideoPlayer.getInstance;
    if (isOpticalDisc) {
      _mpvAudioLanguagesBeforeDisc ??= await mpv.getProperty('alang');
      if (settings.discPreferredAudioLanguages.isNotEmpty) {
        await mpv.setProperty(
          'alang',
          settings.discPreferredAudioLanguages,
        );
        _discAudioLanguagesApplied = true;
      } else if (_discAudioLanguagesApplied) {
        await mpv.setProperty('alang', _mpvAudioLanguagesBeforeDisc!);
        _discAudioLanguagesApplied = false;
      }
    } else if (_mpvAudioLanguagesBeforeDisc != null) {
      await mpv.setProperty('alang', _mpvAudioLanguagesBeforeDisc!);
      _mpvAudioLanguagesBeforeDisc = null;
      _discAudioLanguagesApplied = false;
    }
    if (isOpticalDisc && !settings.discSubtitlesEnabled) {
      _mpvSubtitleVisibilityBeforeDisc ??=
          await mpv.getProperty('sub-visibility');
      await mpv.setProperty('sub-visibility', 'no');
    } else if (_mpvSubtitleVisibilityBeforeDisc != null) {
      await mpv.setProperty(
        'sub-visibility',
        _mpvSubtitleVisibilityBeforeDisc!,
      );
      _mpvSubtitleVisibilityBeforeDisc = null;
    }
    if (settings.subtitleSearchPaths.isNotEmpty &&
        _baseMpvSubtitleSearchPaths == null) {
      _baseMpvSubtitleSearchPaths =
          await VideoPlayer.getInstance.getProperty('sub-file-paths');
    }
    if (_baseMpvSubtitleSearchPaths != null ||
        settings.subtitleSearchPaths.isNotEmpty) {
      await VideoPlayer.getInstance.setProperty(
        'sub-file-paths',
        mergeMpvSubtitleSearchPaths(
          _baseMpvSubtitleSearchPaths ?? '',
          settings.subtitleSearchPaths,
        ),
      );
    }
    await refreshSubtitleFileAutoReload();
  }

  Future<void> refreshSubtitleFileAutoReload() async {
    final settings = SettingsController.to.settings;
    if (settings.playbackBackend != PlaybackBackendKind.mpv ||
        !settings.subtitleAutoReload) {
      await _subtitleFileAutoReloader.watch(const []);
      return;
    }
    await _subtitleFileAutoReloader.watch(_activeExternalSubtitlePaths);
  }

  Future<void> resetExternalSubtitleForMediaChange() async {
    _activeExternalSubtitlePaths = const [];
    _lastLoadedSubtitlePath = null;
    _lastLoadedSubtitleUrl = null;
    _lastLoadedCombinedSubtitlePaths = null;
    currentSubtitleContent = '';
    await _subtitleFileAutoReloader.watch(const []);
  }

  Future<void> _reloadActiveExternalSubtitles() async {
    final paths = List<String>.of(_activeExternalSubtitlePaths);
    if (paths.isEmpty) return;

    try {
      final contents = await Future.wait(
        paths.map((filePath) => File(filePath).readAsString()),
      );
      if (paths.length != _activeExternalSubtitlePaths.length) {
        return;
      }
      for (var index = 0; index < paths.length; index++) {
        if (paths[index] != _activeExternalSubtitlePaths[index]) return;
      }

      final updatedContent = contents.length == 1
          ? contents.single
          : RpSubtitleCombiner.combine(contents);
      currentSubtitleContent = updatedContent;
      if (isSubtitleEnabled.value) {
        await player.setSubtitleTrack(SubtitleTrack.data(updatedContent));
      }
    } catch (error) {
      _showSubtitleOperationError(error);
    }
  }

  Future<void> selectSubtitleTrack(SubtitleTrack track) async {
    if (!_requireSubtitleControls()) return;
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      if (backend == PlaybackBackendKind.mpv) {
        await player.setSubtitleTrack(track);
      } else {
        await NativePlaybackBackendController.to.setSubtitleTrack(track);
      }
      currentSubtitleTrack.value = track;
      final enabled = track.id != SubtitleTrack.no().id;
      isSubtitleEnabled.value = enabled;
      _lastLoadedSubtitleUrl = null;
      _activeExternalSubtitlePaths = const [];
      await _subtitleFileAutoReloader.watch(const []);
      if (enabled && !track.data) {
        currentSubtitleContent = '';
        _lastLoadedSubtitlePath = null;
        _lastLoadedCombinedSubtitlePaths = null;
      }
      await _saveSubtitleEnabled(enabled);
      RpSnackbar.success(
        message: LocaleKeys.subtitleTrackChanged.trParams({
          'track': subtitleTrackDisplayName(track),
        }),
      );
    } catch (error) {
      _showSubtitleOperationError(error);
    }
  }

  Future<void> showSubtitleEarlier() => _adjustSubtitleSync(-0.5);

  Future<void> showSubtitleLater() => _adjustSubtitleSync(0.5);

  Future<void> showSubtitleEarlierByFiveSeconds() => _adjustSubtitleSync(-5);

  Future<void> showSubtitleLaterByFiveSeconds() => _adjustSubtitleSync(5);

  Future<void> showSubtitleEarlierByFiftySeconds() => _adjustSubtitleSync(-50);

  Future<void> showSubtitleLaterByFiftySeconds() => _adjustSubtitleSync(50);

  Future<void> resetSubtitleSync() async {
    if (!_requireSubtitleControls()) return;
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      if (backend == PlaybackBackendKind.mpv) {
        await VideoPlayer.getInstance.setProperty('sub-delay', '0');
      } else {
        await NativePlaybackBackendController.to.setSubtitleDelay(0);
      }
      RpSnackbar.info(
        message: LocaleKeys.subtitleSyncUpdated.trParams({'delay': '0.0'}),
      );
    } catch (error) {
      _showSubtitleOperationError(error);
    }
  }

  Future<void> copyCurrentSubtitleToClipboard() async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend != PlaybackBackendKind.mpv) {
      RpSnackbar.warning(
        message: LocaleKeys.subtitleClipboardBackendRequired.tr,
      );
      return;
    }
    final text = player.state.subtitle
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n');
    if (text.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.subtitleClipboardNoText.tr);
      return;
    }
    try {
      await Clipboard.setData(ClipboardData(text: text));
      RpSnackbar.success(message: LocaleKeys.subtitleClipboardCopied.tr);
    } catch (error) {
      _showSubtitleOperationError(error);
    }
  }

  Future<void> _adjustSubtitleSync(double adjustment) async {
    if (!_requireSubtitleControls()) return;
    try {
      final backend = SettingsController.to.settings.playbackBackend;
      final currentDelay = backend == PlaybackBackendKind.mpv
          ? double.parse(
              await VideoPlayer.getInstance.getProperty('sub-delay'),
            )
          : NativePlaybackBackendController.to.subtitleDelaySeconds.value;
      final updatedDelay = currentDelay + adjustment;
      if (!updatedDelay.isFinite) {
        throw const FormatException(
            'The playback backend returned a non-finite subtitle delay.');
      }
      if (backend == PlaybackBackendKind.mpv) {
        await VideoPlayer.getInstance.setProperty(
          'sub-delay',
          updatedDelay.toString(),
        );
      } else {
        await NativePlaybackBackendController.to.setSubtitleDelay(updatedDelay);
      }
      RpSnackbar.info(
        message: LocaleKeys.subtitleSyncUpdated.trParams({
          'delay': updatedDelay.toStringAsFixed(3),
        }),
      );
    } catch (error) {
      _showSubtitleOperationError(error);
    }
  }

  bool _requireSubtitleControls() {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv || Platform.isLinux) {
      return true;
    }
    RpSnackbar.warning(message: LocaleKeys.subtitleTrackBackendRequired.tr);
    return false;
  }

  void _showSubtitleOperationError(Object error) {
    RpSnackbar.error(
      message: LocaleKeys.subtitleOperationFailed.trParams({
        'error': error.toString(),
      }),
    );
  }

  Future<void> _saveSubtitleEnabled(bool enabled) async {
    final settings = SettingsController.to.settings;
    settings.isSubtitleEnabled = enabled;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
  }

  /// load subtitle from file system
  Future<void> loadSubtitle() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );

    final filePath = result?.files.single.path;
    if (filePath == null) return;
    await loadSubtitleFromPath(filePath);
  }

  Future<void> loadSubtitleFromPath(String filePath) async {
    final extension = filePath.split('.').last.toLowerCase();
    if (!const {'srt', 'vtt', 'ass', 'ssa'}.contains(extension)) {
      RpSnackbar.error(message: LocaleKeys.snackSubtitleFormatError.tr);
      return;
    }
    if (!_requireSubtitleControls()) return;
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      await _loadSubtitleFile(filePath);
      return;
    }
    try {
      await NativePlaybackBackendController.to.loadExternalSubtitle(filePath);
      _lastLoadedSubtitlePath = filePath;
      _activeExternalSubtitlePaths = const [];
      currentSubtitleContent = '';
      isSubtitleEnabled.value = true;
      RpSnackbar.success(
        title: LocaleKeys.snackSubtitleLoaded.tr,
        message: LocaleKeys.snackSubtitleLoadedMsg.tr,
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> reloadSubtitle() async {
    final subtitleUrl = _lastLoadedSubtitleUrl;
    if (subtitleUrl != null) {
      await loadSubtitleFromUrl(subtitleUrl);
      return;
    }
    final combinedPaths = _lastLoadedCombinedSubtitlePaths;
    if (combinedPaths != null) {
      await _loadCombinedSubtitleFiles(combinedPaths);
      return;
    }
    if (_lastLoadedSubtitlePath == null) {
      RpSnackbar.info(
        message: LocaleKeys.snackSubtitleReloadUnavailable.tr,
      );
      return;
    }
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      await _loadSubtitleFile(_lastLoadedSubtitlePath!);
    } else {
      await loadSubtitleFromPath(_lastLoadedSubtitlePath!);
    }
  }

  Future<void> combineSubtitles() async {
    if (!_requireMpvBackend()) return;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: true,
    );
    final paths = result?.files.map((file) => file.path).whereType<String>();
    if (paths == null) return;
    final selectedPaths = paths.toList();
    if (selectedPaths.length < 2) {
      RpSnackbar.warning(message: LocaleKeys.subtitleCombineSelectTwo.tr);
      return;
    }
    await _loadCombinedSubtitleFiles(selectedPaths);
  }

  Future<void> _loadCombinedSubtitleFiles(List<String> paths) async {
    if (!_requireMpvBackend()) return;
    try {
      final contents = await Future.wait(
        paths.map((filePath) => File(filePath).readAsString()),
      );
      final combined = RpSubtitleCombiner.combine(contents);
      await player.setSubtitleTrack(SubtitleTrack.data(combined));
      currentSubtitleContent = combined;
      _lastLoadedSubtitlePath = null;
      _lastLoadedSubtitleUrl = null;
      _lastLoadedCombinedSubtitlePaths = List.unmodifiable(paths);
      _activeExternalSubtitlePaths = List.unmodifiable(paths);
      isSubtitleEnabled.value = true;
      await refreshSubtitleFileAutoReload();
      RpSnackbar.success(
        title: LocaleKeys.snackSubtitleLoaded.tr,
        message: LocaleKeys.snackSubtitleCombined.tr,
      );
    } on FileSystemException catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    } on FormatException catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.message,
        }),
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> _loadSubtitleFile(String filePath) async {
    if (!_requireMpvBackend()) return;
    final extension = filePath.split('.').last.toLowerCase();
    if (!const {'srt', 'vtt', 'ass', 'ssa'}.contains(extension)) {
      RpSnackbar.error(message: LocaleKeys.snackSubtitleFormatError.tr);
      return;
    }
    try {
      final content = await File(filePath).readAsString();
      await player.setSubtitleTrack(SubtitleTrack.data(content));
      currentSubtitleContent = content;
      _lastLoadedSubtitlePath = filePath;
      _lastLoadedSubtitleUrl = null;
      _lastLoadedCombinedSubtitlePaths = null;
      _activeExternalSubtitlePaths = [filePath];
      isSubtitleEnabled.value = true;
      await refreshSubtitleFileAutoReload();
      RpSnackbar.success(
        title: LocaleKeys.snackSubtitleLoaded.tr,
        message: LocaleKeys.snackSubtitleLoadedMsg.tr,
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  bool _requireMpvBackend() {
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      return true;
    }
    RpSnackbar.warning(message: LocaleKeys.subtitleBackendRequired.tr);
    return false;
  }

  Future<void> disableSubtitle({bool persistPreference = true}) async {
    try {
      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        await player.setSubtitleTrack(SubtitleTrack.no());
      } else {
        await NativePlaybackBackendController.to
            .setSubtitleTrack(SubtitleTrack.no());
      }
      currentSubtitleTrack.value = SubtitleTrack.no();
      isSubtitleEnabled.value = false;
      if (persistPreference) await _saveSubtitleEnabled(false);
    } catch (error) {
      _showSubtitleOperationError(error);
    }
  }

  /// toggle subtitle
  void toggleSubtitle() async {
    if (isSubtitleEnabled.value) {
      await disableSubtitle();
      return;
    }

    isSubtitleEnabled.value = true;
    if (SettingsController.to.settings.playbackBackend ==
            PlaybackBackendKind.mpv &&
        currentSubtitleContent.isNotEmpty) {
      await player.setSubtitleTrack(SubtitleTrack.data(currentSubtitleContent));
    } else if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      await player.setSubtitleTrack(SubtitleTrack.auto());
    } else if (availableSubtitleTracks.isNotEmpty) {
      await selectSubtitleTrack(availableSubtitleTracks.first);
      return;
    } else {
      isSubtitleEnabled.value = false;
      RpSnackbar.info(message: LocaleKeys.menuNoAdditionalTracks.tr);
      return;
    }
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      await refreshSubtitleFileAutoReload();
    }
    await _saveSubtitleEnabled(isSubtitleEnabled.value);
  }

  @override
  void onClose() {
    final tracksSubscription = _tracksSubscription;
    if (tracksSubscription != null) unawaited(tracksSubscription.cancel());
    final trackSubscription = _trackSubscription;
    if (trackSubscription != null) unawaited(trackSubscription.cancel());
    final nativeTracksSubscription = _nativeTracksSubscription;
    if (nativeTracksSubscription != null) {
      unawaited(nativeTracksSubscription.cancel());
    }
    final nativeTrackSubscription = _nativeTrackSubscription;
    if (nativeTrackSubscription != null) {
      unawaited(nativeTrackSubscription.cancel());
    }
    unawaited(_subtitleFileAutoReloader.dispose());
    super.onClose();
  }
}
