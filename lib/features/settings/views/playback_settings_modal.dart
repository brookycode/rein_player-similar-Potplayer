import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/section_repeat_preferences.dart';
import 'package:rein_player/features/settings/models/playback_skip_interval.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class PlaybackSettingsModal extends StatefulWidget {
  const PlaybackSettingsModal({super.key});

  @override
  State<PlaybackSettingsModal> createState() => _PlaybackSettingsModalState();
}

class _PlaybackSettingsModalState extends State<PlaybackSettingsModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _skipIntroController;
  late final TextEditingController _skipOutroController;
  late final TextEditingController _abQuickRepeatController;
  late final TextEditingController _subtitleLoopCountController;
  late final TextEditingController _subtitleRepeatDelayController;
  late final TextEditingController _subtitleStartShiftController;
  late final TextEditingController _subtitleEndShiftController;
  late final TextEditingController _markedLoopCountController;
  late final TextEditingController _markedRepeatDelayController;
  late final TextEditingController _markedStartShiftController;
  late final TextEditingController _markedEndShiftController;
  final List<_SkipIntervalDraft> _skipIntervalDrafts = [];
  late PlaybackRepeatMode _repeatMode;
  late bool _hideMouseCursor;
  late bool _seamlessPlayback;
  late bool _keepPlaybackSpeedChanges;
  late bool _skipFeatureEnabled;
  late bool _pauseWhenSeekingWithMouse;
  late bool _showSeekThumbnailPreview;
  late bool _showSeekTimeTooltip;
  late bool _subtitleDelayAtEnd;
  late bool _subtitleRepeatNextSection;
  late bool _markedDelayAtEnd;
  late bool _markedRepeatNextSection;
  late bool _rememberVideoPlaybackPositions;
  late bool _rememberAudioPlaybackPositions;
  late bool _showBookmarkMarkers;
  late bool _promptBeforeAddingBookmark;
  late bool _deleteBookmarkAfterJump;
  late bool _bookmarkThumbnailView;
  late bool _autoLoadExternalAudio;
  late bool _bookmarkPbfStorage;
  late AudioTimeStretchMode _audioTimeStretchMode;

  @override
  void initState() {
    super.initState();
    final settings = SettingsController.to.settings;
    _skipIntroController = TextEditingController(
      text: settings.skipIntroSeconds.toString(),
    );
    _skipOutroController = TextEditingController(
      text: settings.skipOutroSeconds.toString(),
    );
    _abQuickRepeatController = TextEditingController(
      text: settings.abQuickRepeatIntervalMs.toString(),
    );
    final subtitleRepeat = settings.subtitleSectionRepeatPreferences;
    _subtitleLoopCountController = TextEditingController(
      text: subtitleRepeat.loopCount.toString(),
    );
    _subtitleRepeatDelayController = TextEditingController(
      text: subtitleRepeat.repeatDelayMs.toString(),
    );
    _subtitleStartShiftController = TextEditingController(
      text: subtitleRepeat.startShiftMs.toString(),
    );
    _subtitleEndShiftController = TextEditingController(
      text: subtitleRepeat.endShiftMs.toString(),
    );
    _subtitleDelayAtEnd = subtitleRepeat.delayAtEnd;
    _subtitleRepeatNextSection = subtitleRepeat.repeatNextSection;

    final markedRepeat = settings.markedSectionRepeatPreferences;
    _markedLoopCountController = TextEditingController(
      text: markedRepeat.loopCount.toString(),
    );
    _markedRepeatDelayController = TextEditingController(
      text: markedRepeat.repeatDelayMs.toString(),
    );
    _markedStartShiftController = TextEditingController(
      text: markedRepeat.startShiftMs.toString(),
    );
    _markedEndShiftController = TextEditingController(
      text: markedRepeat.endShiftMs.toString(),
    );
    _markedDelayAtEnd = markedRepeat.delayAtEnd;
    _markedRepeatNextSection = markedRepeat.repeatNextSection;
    _repeatMode = settings.playbackRepeatMode;
    _hideMouseCursor = settings.hideMouseCursorDuringPlayback;
    _seamlessPlayback = settings.seamlessPlayback;
    _keepPlaybackSpeedChanges = settings.keepPlaybackSpeedChanges;
    _skipFeatureEnabled = settings.skipFeatureEnabled;
    for (final interval in settings.playbackSkipIntervals) {
      _skipIntervalDrafts.add(
        _SkipIntervalDraft(
          startSeconds: (interval.startMilliseconds ~/ 1000).toString(),
          endSeconds: (interval.endMilliseconds ~/ 1000).toString(),
          skipBackward: interval.skipBackward,
        ),
      );
    }
    _pauseWhenSeekingWithMouse = settings.pauseWhenSeekingWithMouse;
    _showSeekThumbnailPreview = settings.showSeekThumbnailPreview;
    _showSeekTimeTooltip = settings.showSeekTimeTooltip;
    _rememberVideoPlaybackPositions = settings.rememberVideoPlaybackPositions;
    _rememberAudioPlaybackPositions = settings.rememberAudioPlaybackPositions;
    _showBookmarkMarkers = settings.showBookmarkMarkers;
    _promptBeforeAddingBookmark = settings.promptBeforeAddingBookmark;
    _deleteBookmarkAfterJump = settings.deleteBookmarkAfterJump;
    _bookmarkThumbnailView = settings.bookmarkThumbnailView;
    _autoLoadExternalAudio = settings.autoLoadExternalAudio;
    _bookmarkPbfStorage = settings.bookmarkPbfStorage;
    _audioTimeStretchMode = settings.audioTimeStretchMode;
  }

  @override
  void dispose() {
    _skipIntroController.dispose();
    _skipOutroController.dispose();
    _abQuickRepeatController.dispose();
    _subtitleLoopCountController.dispose();
    _subtitleRepeatDelayController.dispose();
    _subtitleStartShiftController.dispose();
    _subtitleEndShiftController.dispose();
    _markedLoopCountController.dispose();
    _markedRepeatDelayController.dispose();
    _markedStartShiftController.dispose();
    _markedEndShiftController.dispose();
    for (final draft in _skipIntervalDrafts) {
      draft.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final skipIntervals =
        _skipIntervalDrafts
            .map(
              (draft) => PlaybackSkipInterval(
                startMilliseconds:
                    int.parse(draft.startSeconds.text.trim()) * 1000,
                endMilliseconds: int.parse(draft.endSeconds.text.trim()) * 1000,
                skipBackward: draft.skipBackward,
              ),
            )
            .toList()
          ..sort(
            (first, second) =>
                first.startMilliseconds.compareTo(second.startMilliseconds),
          );
    if (skipIntervals.indexed.any(
      (entry) =>
          entry.$1 > 0 &&
          entry.$2.startMilliseconds <
              skipIntervals[entry.$1 - 1].endMilliseconds,
    )) {
      RpSnackbar.warning(message: LocaleKeys.playbackSkipIntervalsOverlap.tr);
      return;
    }
    try {
      await PlaybackSpeedController.to.applyCurrentSpeed(
        mode: _audioTimeStretchMode,
      );
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.playbackAudioAlgorithmUnavailable.trParams({
          'error': error.toString(),
        }),
      );
      return;
    }
    await SettingsController.to.updatePlaybackPreferences(
      repeatMode: _repeatMode,
      shufflePlayback: SettingsController.to.settings.shufflePlayback,
      skipIntroSeconds: int.parse(_skipIntroController.text.trim()),
      skipOutroSeconds: int.parse(_skipOutroController.text.trim()),
      skipFeatureEnabled: _skipFeatureEnabled,
      playbackSkipIntervals: skipIntervals,
      rememberVideoPlaybackPositions: _rememberVideoPlaybackPositions,
      rememberAudioPlaybackPositions: _rememberAudioPlaybackPositions,
      showBookmarkMarkers: _showBookmarkMarkers,
      promptBeforeAddingBookmark: _promptBeforeAddingBookmark,
      deleteBookmarkAfterJump: _deleteBookmarkAfterJump,
      bookmarkThumbnailView: _bookmarkThumbnailView,
      autoLoadExternalAudio: _autoLoadExternalAudio,
      bookmarkPbfStorage: _bookmarkPbfStorage,
      audioTimeStretchMode: _audioTimeStretchMode,
      abQuickRepeatIntervalMs: int.parse(_abQuickRepeatController.text.trim()),
      hideMouseCursorDuringPlayback: _hideMouseCursor,
      seamlessPlayback: _seamlessPlayback,
      keepPlaybackSpeedChanges: _keepPlaybackSpeedChanges,
      pauseWhenSeekingWithMouse: _pauseWhenSeekingWithMouse,
      showSeekThumbnailPreview: _showSeekThumbnailPreview,
      showSeekTimeTooltip: _showSeekTimeTooltip,
      playbackSpeed: PlaybackSpeedController.to.currentSpeed.value,
      subtitleSectionRepeatPreferences: SectionRepeatPreferences(
        loopCount: int.parse(_subtitleLoopCountController.text.trim()),
        repeatDelayMs: int.parse(_subtitleRepeatDelayController.text.trim()),
        startShiftMs: int.parse(_subtitleStartShiftController.text.trim()),
        endShiftMs: int.parse(_subtitleEndShiftController.text.trim()),
        delayAtEnd: _subtitleDelayAtEnd,
        repeatNextSection: _subtitleRepeatNextSection,
      ),
      markedSectionRepeatPreferences: SectionRepeatPreferences(
        loopCount: int.parse(_markedLoopCountController.text.trim()),
        repeatDelayMs: int.parse(_markedRepeatDelayController.text.trim()),
        startShiftMs: int.parse(_markedStartShiftController.text.trim()),
        endShiftMs: int.parse(_markedEndShiftController.text.trim()),
        delayAtEnd: _markedDelayAtEnd,
        repeatNextSection: _markedRepeatNextSection,
      ),
    );
    if (Get.isRegistered<VideoAndControlController>()) {
      await VideoAndControlController.to.refreshSeamlessQueue();
    }
    RpSnackbar.success(message: LocaleKeys.playbackSettingsSaved.tr);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.playbackSettingsTitle.tr,
                    style: const TextStyle(
                      color: RpColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<PlaybackRepeatMode>(
                    initialValue: _repeatMode,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackRepeatMode.tr,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: PlaybackRepeatMode.off,
                        child: Text(LocaleKeys.playbackRepeatOff.tr),
                      ),
                      DropdownMenuItem(
                        value: PlaybackRepeatMode.playlist,
                        child: Text(LocaleKeys.playbackRepeatPlaylist.tr),
                      ),
                      DropdownMenuItem(
                        value: PlaybackRepeatMode.currentItem,
                        child: Text(LocaleKeys.playbackRepeatCurrentItem.tr),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _repeatMode = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSkipEnabled.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _skipFeatureEnabled,
                    onChanged: (value) =>
                        setState(() => _skipFeatureEnabled = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackRememberVideoPosition.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _rememberVideoPlaybackPositions,
                    onChanged: (value) =>
                        setState(() => _rememberVideoPlaybackPositions = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackRememberAudioPosition.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _rememberAudioPlaybackPositions,
                    onChanged: (value) =>
                        setState(() => _rememberAudioPlaybackPositions = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackShowBookmarkMarkers.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _showBookmarkMarkers,
                    onChanged: (value) =>
                        setState(() => _showBookmarkMarkers = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackPromptBeforeBookmark.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _promptBeforeAddingBookmark,
                    onChanged: (value) =>
                        setState(() => _promptBeforeAddingBookmark = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackDeleteBookmarkAfterJump.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _deleteBookmarkAfterJump,
                    onChanged: (value) =>
                        setState(() => _deleteBookmarkAfterJump = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackBookmarkThumbnailView.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _bookmarkThumbnailView,
                    onChanged: (value) =>
                        setState(() => _bookmarkThumbnailView = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackBookmarkPbfStorage.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _bookmarkPbfStorage,
                    onChanged: (value) =>
                        setState(() => _bookmarkPbfStorage = value),
                  ),
                  DropdownButtonFormField<AudioTimeStretchMode>(
                    initialValue: _audioTimeStretchMode,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackAudioTimeStretchMode.tr,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: AudioTimeStretchMode.preservePitch,
                        child: Text(
                          LocaleKeys.playbackAudioTimeStretchPreservePitch.tr,
                        ),
                      ),
                      DropdownMenuItem(
                        value: AudioTimeStretchMode.shiftPitch,
                        child: Text(
                          LocaleKeys.playbackAudioTimeStretchShiftPitch.tr,
                        ),
                      ),
                      DropdownMenuItem(
                        value: AudioTimeStretchMode.rubberband,
                        child: Text(
                          LocaleKeys.playbackAudioTimeStretchRubberband.tr,
                        ),
                      ),
                      DropdownMenuItem(
                        value: AudioTimeStretchMode.ffmpegAtempo,
                        child: Text(
                          LocaleKeys.playbackAudioTimeStretchFfmpegAtempo.tr,
                        ),
                      ),
                    ],
                    onChanged:
                        SettingsController.to.settings.playbackBackend ==
                            PlaybackBackendKind.mpv
                        ? (value) {
                            if (value != null) {
                              setState(() => _audioTimeStretchMode = value);
                            }
                          }
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      LocaleKeys.playbackAudioTimeStretchMpvOnly.tr,
                      style: const TextStyle(
                        color: RpColors.white_300,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackAutoLoadExternalAudio.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _autoLoadExternalAudio,
                    onChanged:
                        SettingsController.to.settings.playbackBackend ==
                            PlaybackBackendKind.mpv
                        ? (value) =>
                              setState(() => _autoLoadExternalAudio = value)
                        : null,
                  ),
                  TextFormField(
                    controller: _skipIntroController,
                    keyboardType: TextInputType.number,
                    enabled: _skipFeatureEnabled,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackSkipIntroSeconds.tr,
                      suffixText: 's',
                    ),
                    validator: _validateSeconds,
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      LocaleKeys.playbackSkipIntervals.tr,
                      style: const TextStyle(
                        color: RpColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  for (final draft in _skipIntervalDrafts)
                    Row(
                      children: [
                        Expanded(
                          child: _skipIntervalField(
                            controller: draft.startSeconds,
                            label: LocaleKeys.playbackSkipIntervalStart.tr,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _skipIntervalField(
                            controller: draft.endSeconds,
                            label: LocaleKeys.playbackSkipIntervalEnd.tr,
                            startController: draft.startSeconds,
                          ),
                        ),
                        IconButton(
                          tooltip: LocaleKeys.playbackSkipIntervalBackward.tr,
                          onPressed: _skipFeatureEnabled
                              ? () => setState(
                                  () =>
                                      draft.skipBackward = !draft.skipBackward,
                                )
                              : null,
                          icon: Icon(
                            draft.skipBackward
                                ? Icons.fast_rewind
                                : Icons.fast_rewind_outlined,
                          ),
                        ),
                        IconButton(
                          tooltip: LocaleKeys.playbackSkipIntervalRemove.tr,
                          onPressed: () {
                            setState(() {
                              _skipIntervalDrafts.remove(draft);
                              draft.dispose();
                            });
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      ],
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed:
                          _skipFeatureEnabled &&
                              _skipIntervalDrafts.length <
                                  PlaybackSkipInterval.maxIntervals
                          ? () => setState(
                              () =>
                                  _skipIntervalDrafts.add(_SkipIntervalDraft()),
                            )
                          : null,
                      icon: const Icon(Icons.add),
                      label: Text(LocaleKeys.playbackSkipIntervalAdd.tr),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _skipOutroController,
                    keyboardType: TextInputType.number,
                    enabled: _skipFeatureEnabled,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackSkipOutroSeconds.tr,
                      suffixText: 's',
                    ),
                    validator: _validateSeconds,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _abQuickRepeatController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: RpColors.white),
                    decoration: InputDecoration(
                      labelText: LocaleKeys.playbackABQuickRepeatInterval.tr,
                      suffixText: 'ms',
                    ),
                    validator: _validateQuickRepeatInterval,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    LocaleKeys.playbackSectionRepeatSettingsTitle.tr,
                    style: const TextStyle(
                      color: RpColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LocaleKeys.playbackSectionRepeatSettingsHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 12),
                  _buildSectionRepeatGroup(
                    title: LocaleKeys
                        .playbackSubtitleSectionRepeatSettingsTitle
                        .tr,
                    loopCountController: _subtitleLoopCountController,
                    repeatDelayController: _subtitleRepeatDelayController,
                    startShiftController: _subtitleStartShiftController,
                    endShiftController: _subtitleEndShiftController,
                    delayAtEnd: _subtitleDelayAtEnd,
                    onDelayAtEndChanged: (value) =>
                        setState(() => _subtitleDelayAtEnd = value),
                    repeatNextSection: _subtitleRepeatNextSection,
                    onRepeatNextSectionChanged: (value) =>
                        setState(() => _subtitleRepeatNextSection = value),
                  ),
                  const Divider(color: RpColors.black_600),
                  _buildSectionRepeatGroup(
                    title:
                        LocaleKeys.playbackMarkedSectionRepeatSettingsTitle.tr,
                    loopCountController: _markedLoopCountController,
                    repeatDelayController: _markedRepeatDelayController,
                    startShiftController: _markedStartShiftController,
                    endShiftController: _markedEndShiftController,
                    delayAtEnd: _markedDelayAtEnd,
                    onDelayAtEndChanged: (value) =>
                        setState(() => _markedDelayAtEnd = value),
                    repeatNextSection: _markedRepeatNextSection,
                    onRepeatNextSectionChanged: (value) =>
                        setState(() => _markedRepeatNextSection = value),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackHideMouseCursor.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _hideMouseCursor,
                    onChanged: (value) =>
                        setState(() => _hideMouseCursor = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSeekThumbnailPreview.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _showSeekThumbnailPreview,
                    onChanged: (value) =>
                        setState(() => _showSeekThumbnailPreview = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSeekTimeTooltip.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _showSeekTimeTooltip,
                    onChanged: (value) =>
                        setState(() => _showSeekTimeTooltip = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackPauseWhenSeekingWithMouse.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _pauseWhenSeekingWithMouse,
                    onChanged: (value) =>
                        setState(() => _pauseWhenSeekingWithMouse = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackKeepSpeedChanges.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    value: _keepPlaybackSpeedChanges,
                    onChanged: (value) =>
                        setState(() => _keepPlaybackSpeedChanges = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      LocaleKeys.playbackSeamless.tr,
                      style: const TextStyle(color: RpColors.white),
                    ),
                    subtitle: Text(
                      LocaleKeys.playbackSeamlessHelp.tr,
                      style: const TextStyle(color: RpColors.white_300),
                    ),
                    value: _seamlessPlayback,
                    onChanged: (value) =>
                        setState(() => _seamlessPlayback = value),
                  ),
                  Text(
                    LocaleKeys.playbackSkipHelp.tr,
                    style: const TextStyle(color: RpColors.white_300),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: Get.back,
                        child: Text(
                          LocaleKeys.cancel.tr,
                          style: const TextStyle(color: RpColors.white_300),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _save,
                        child: Text(LocaleKeys.save.tr),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateSeconds(String? value) {
    final seconds = int.tryParse(value?.trim() ?? '');
    if (seconds == null || seconds < 0 || seconds > 3600) {
      return LocaleKeys.playbackSecondsValidation.tr;
    }
    return null;
  }

  Widget _skipIntervalField({
    required TextEditingController controller,
    required String label,
    TextEditingController? startController,
  }) {
    return TextFormField(
      controller: controller,
      enabled: _skipFeatureEnabled,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: RpColors.white),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        final seconds = int.tryParse(value?.trim() ?? '');
        if (seconds == null ||
            seconds < 0 ||
            seconds > PlaybackSkipInterval.maxTimeMilliseconds ~/ 1000) {
          return LocaleKeys.playbackSkipIntervalInvalid.tr;
        }
        if (startController != null) {
          final start = int.tryParse(startController.text.trim());
          if (start == null || seconds <= start) {
            return LocaleKeys.playbackSkipIntervalInvalid.tr;
          }
        }
        return null;
      },
    );
  }

  String? _validateQuickRepeatInterval(String? value) {
    final milliseconds = int.tryParse(value?.trim() ?? '');
    if (milliseconds == null || milliseconds < 100 || milliseconds > 600000) {
      return LocaleKeys.playbackABQuickRepeatValidation.tr;
    }
    return null;
  }

  Widget _buildSectionRepeatGroup({
    required String title,
    required TextEditingController loopCountController,
    required TextEditingController repeatDelayController,
    required TextEditingController startShiftController,
    required TextEditingController endShiftController,
    required bool delayAtEnd,
    required ValueChanged<bool> onDelayAtEndChanged,
    required bool repeatNextSection,
    required ValueChanged<bool> onRepeatNextSectionChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: RpColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _sectionRepeatNumberField(
                controller: loopCountController,
                label: LocaleKeys.playbackSectionRepeatLoopCount.tr,
                validator: _validateSectionLoopCount,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _sectionRepeatNumberField(
                controller: repeatDelayController,
                label: LocaleKeys.playbackSectionRepeatDelay.tr,
                suffix: 'ms',
                validator: _validateSectionRepeatDelay,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _sectionRepeatNumberField(
                controller: startShiftController,
                label: LocaleKeys.playbackSectionRepeatStartShift.tr,
                suffix: 'ms',
                allowNegative: true,
                validator: _validateSectionRepeatShift,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _sectionRepeatNumberField(
                controller: endShiftController,
                label: LocaleKeys.playbackSectionRepeatEndShift.tr,
                suffix: 'ms',
                allowNegative: true,
                validator: _validateSectionRepeatShift,
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            LocaleKeys.playbackSectionRepeatDelayAtEnd.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          value: delayAtEnd,
          onChanged: onDelayAtEndChanged,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            LocaleKeys.playbackSectionRepeatNextSection.tr,
            style: const TextStyle(color: RpColors.white),
          ),
          value: repeatNextSection,
          onChanged: onRepeatNextSectionChanged,
        ),
      ],
    );
  }

  Widget _sectionRepeatNumberField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    String? suffix,
    bool allowNegative = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(signed: allowNegative),
      style: const TextStyle(color: RpColors.white),
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: validator,
    );
  }

  String? _validateSectionLoopCount(String? value) {
    final count = int.tryParse(value?.trim() ?? '');
    if (count == null ||
        count < SectionRepeatPreferences.minLoopCount ||
        count > SectionRepeatPreferences.maxLoopCount) {
      return LocaleKeys.playbackSectionRepeatLoopCountInvalid.tr;
    }
    return null;
  }

  String? _validateSectionRepeatDelay(String? value) {
    final delay = int.tryParse(value?.trim() ?? '');
    if (delay == null ||
        delay < SectionRepeatPreferences.minRepeatDelayMs ||
        delay > SectionRepeatPreferences.maxRepeatDelayMs) {
      return LocaleKeys.playbackSectionRepeatDelayInvalid.tr;
    }
    return null;
  }

  String? _validateSectionRepeatShift(String? value) {
    final shift = int.tryParse(value?.trim() ?? '');
    if (shift == null ||
        shift < SectionRepeatPreferences.minShiftMs ||
        shift > SectionRepeatPreferences.maxShiftMs) {
      return LocaleKeys.playbackSectionRepeatShiftInvalid.tr;
    }
    return null;
  }
}

class _SkipIntervalDraft {
  _SkipIntervalDraft({
    String startSeconds = '',
    String endSeconds = '',
    this.skipBackward = false,
  }) : startSeconds = TextEditingController(text: startSeconds),
       endSeconds = TextEditingController(text: endSeconds);

  final TextEditingController startSeconds;
  final TextEditingController endSeconds;
  bool skipBackward;

  void dispose() {
    startSeconds.dispose();
    endSeconds.dispose();
  }
}
