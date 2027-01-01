import 'dart:async';
import 'dart:io';

import 'package:rein_player/core/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/playback_section_repeat_policy.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/models/section_repeat_preferences.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class _RepeatableSection {
  const _RepeatableSection({
    required this.startMilliseconds,
    required this.endMilliseconds,
    required this.label,
  });

  final int startMilliseconds;
  final int endMilliseconds;
  final String label;
}

class PlaybackSectionRepeatController extends GetxController {
  static PlaybackSectionRepeatController get to => Get.find();

  final RxBool isRepeating = false.obs;
  final RxString repeatLabel = ''.obs;
  List<SubtitleCue> _subtitleCues = const [];
  String? _subtitleMediaLocation;
  Duration? _repeatStart;
  Duration? _repeatEnd;
  String? _repeatMediaLocation;
  List<_RepeatableSection> _repeatSections = const [];
  int _activeSectionIndex = 0;
  int _completedPlays = 0;
  SectionRepeatPreferences? _activePreferences;
  bool _awaitingLoopReset = false;
  bool _isTransitioning = false;
  bool _pausedForDelay = false;
  bool _resumeAfterDelay = false;
  int _operationToken = 0;
  Worker? _positionWorker;
  Worker? _mediaWorker;

  @override
  void onInit() {
    super.onInit();
    _positionWorker = ever<Duration?>(
      ControlsController.to.videoPosition,
      _onPositionChanged,
    );
    _mediaWorker = ever(VideoAndControlController.to.currentVideo, (media) {
      final location = media?.location;
      if (_repeatMediaLocation != null && location != _repeatMediaLocation) {
        stopRepeat(resumePlayback: false);
      }
      if (_subtitleMediaLocation != null &&
          location != _subtitleMediaLocation) {
        _subtitleCues = const [];
        _subtitleMediaLocation = null;
      }
    });
  }

  void setSubtitleCues(List<SubtitleCue> cues, {required String source}) {
    final mediaLocation =
        VideoAndControlController.to.currentVideo.value?.location;
    if (mediaLocation == null) {
      RpSnackbar.warning(message: LocaleKeys.noVideoPlaying.tr);
      return;
    }
    final sortedCues =
        cues
            .where(
              (cue) =>
                  cue.startMilliseconds >= 0 &&
                  cue.endMilliseconds > cue.startMilliseconds,
            )
            .toList()
          ..sort((a, b) => a.startMilliseconds.compareTo(b.startMilliseconds));
    _subtitleCues = List.unmodifiable(sortedCues);
    _subtitleMediaLocation = mediaLocation;
    if (_subtitleCues.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.subtitleRepeatNoCues.tr);
      return;
    }
    RpSnackbar.info(
      message: LocaleKeys.subtitleRepeatLoaded.trParams({
        'count': _subtitleCues.length.toString(),
        'source': path.basename(source),
      }),
    );
  }

  Future<void> loadSubtitleFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      );
      final selectedFile = result.isEmpty ? null : result.first;
      final path = selectedFile?.path;
      if (path == null) return;
      final contents = await File(path).readAsString();
      final format = SubtitleDocumentFormatFromPath.fromPath(path);
      final document = SubtitleDocument.parse(contents, format: format);
      setSubtitleCues(document.cues, source: path);
    } catch (error) {
      RpSnackbar.error(
        message: LocaleKeys.subtitleRepeatLoadFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  Future<void> repeatSubtitleSection(SectionRepeatNavigation navigation) async {
    if (_subtitleCues.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.subtitleRepeatLoadFirst.tr);
      return;
    }
    final position = ControlsController.to.videoPosition.value;
    if (position == null) {
      RpSnackbar.warning(message: LocaleKeys.keyframePositionUnavailable.tr);
      return;
    }
    final index = subtitleCueIndexForRepeat(
      cues: _subtitleCues,
      positionMilliseconds: position.inMilliseconds,
      navigation: navigation,
    );
    if (index == null) {
      RpSnackbar.info(message: LocaleKeys.playbackSectionNotFound.tr);
      return;
    }
    final sections = [
      for (var cueIndex = 0; cueIndex < _subtitleCues.length; cueIndex++)
        _RepeatableSection(
          startMilliseconds: _subtitleCues[cueIndex].startMilliseconds,
          endMilliseconds: _subtitleCues[cueIndex].endMilliseconds,
          label: LocaleKeys.subtitleRepeatSectionLabel.trParams({
            'index': (cueIndex + 1).toString(),
          }),
        ),
    ];
    await _startRepeat(
      sections: sections,
      index: index,
      preferences:
          SettingsController.to.settings.subtitleSectionRepeatPreferences,
    );
  }

  Future<void> repeatMarkedSection(SectionRepeatNavigation navigation) async {
    final sections = ABLoopController.to.segments.toList()
      ..sort((a, b) => a.startTimeMs.compareTo(b.startTimeMs));
    if (sections.isEmpty) {
      RpSnackbar.warning(message: LocaleKeys.markedSectionRepeatNone.tr);
      return;
    }
    final position = ControlsController.to.videoPosition.value;
    if (position == null) {
      RpSnackbar.warning(message: LocaleKeys.keyframePositionUnavailable.tr);
      return;
    }
    final index = markedSectionIndexForRepeat(
      sections: sections,
      positionMilliseconds: position.inMilliseconds,
      navigation: navigation,
    );
    if (index == null) {
      RpSnackbar.info(message: LocaleKeys.playbackSectionNotFound.tr);
      return;
    }
    final repeatSections = [
      for (var sectionIndex = 0; sectionIndex < sections.length; sectionIndex++)
        _RepeatableSection(
          startMilliseconds: sections[sectionIndex].startTimeMs,
          endMilliseconds: sections[sectionIndex].endTimeMs,
          label: sections[sectionIndex].title?.isNotEmpty == true
              ? sections[sectionIndex].title!
              : LocaleKeys.markedSectionRepeatLabel.trParams({
                  'index': (sectionIndex + 1).toString(),
                }),
        ),
    ];
    await _startRepeat(
      sections: repeatSections,
      index: index,
      preferences:
          SettingsController.to.settings.markedSectionRepeatPreferences,
    );
  }

  Future<void> _startRepeat({
    required List<_RepeatableSection> sections,
    required int index,
    required SectionRepeatPreferences preferences,
  }) async {
    if (isRepeating.value) stopRepeat();
    if (ABLoopController.to.isABLoopActive.value) {
      ABLoopController.to.stopABLoopPlayback();
    }
    _repeatSections = List.unmodifiable(sections);
    _activeSectionIndex = index;
    _activePreferences = preferences;
    _completedPlays = preferences.loopCount == 0 ? 0 : 1;
    _repeatMediaLocation =
        VideoAndControlController.to.currentVideo.value?.location;
    if (!_setActiveSectionRange()) {
      stopRepeat();
      RpSnackbar.warning(message: LocaleKeys.playbackSectionNotFound.tr);
      return;
    }
    isRepeating.value = true;
    _awaitingLoopReset = true;
    RpSnackbar.info(message: repeatLabel.value);
    try {
      await ControlsController.to.seekTo(_repeatStart!);
    } catch (error) {
      stopRepeat();
      RpSnackbar.error(
        message: LocaleKeys.playbackSectionRepeatFailed.trParams({
          'error': error.toString(),
        }),
      );
    }
  }

  bool _setActiveSectionRange() {
    final preferences = _activePreferences;
    if (preferences == null ||
        _activeSectionIndex < 0 ||
        _activeSectionIndex >= _repeatSections.length) {
      return false;
    }
    final section = _repeatSections[_activeSectionIndex];
    final durationMilliseconds =
        ControlsController.to.videoDuration.value?.inMilliseconds;
    final range = adjustedSectionRepeatRange(
      startMilliseconds: section.startMilliseconds,
      endMilliseconds: section.endMilliseconds,
      startShiftMilliseconds: preferences.startShiftMs,
      endShiftMilliseconds: preferences.endShiftMs,
      durationMilliseconds: durationMilliseconds,
    );
    if (range == null) return false;
    _repeatStart = range.start;
    _repeatEnd = range.end;
    repeatLabel.value = section.label;
    return true;
  }

  void stopRepeat({bool resumePlayback = true}) {
    _operationToken++;
    final shouldResume = resumePlayback && _pausedForDelay && _resumeAfterDelay;
    isRepeating.value = false;
    repeatLabel.value = '';
    _repeatStart = null;
    _repeatEnd = null;
    _repeatMediaLocation = null;
    _repeatSections = const [];
    _activeSectionIndex = 0;
    _completedPlays = 0;
    _activePreferences = null;
    _awaitingLoopReset = false;
    _isTransitioning = false;
    _pausedForDelay = false;
    _resumeAfterDelay = false;
    if (shouldResume) {
      unawaited(ControlsController.to.resumePlayback());
    }
  }

  void _onPositionChanged(Duration? position) {
    final end = _repeatEnd;
    if (!isRepeating.value || position == null || end == null) {
      return;
    }
    if (_awaitingLoopReset) {
      if (position < end) _awaitingLoopReset = false;
      return;
    }
    if (_isTransitioning || position < end) return;
    _awaitingLoopReset = true;
    unawaited(_handleSectionBoundary());
  }

  Future<void> _handleSectionBoundary() async {
    if (_isTransitioning) return;
    final preferences = _activePreferences;
    final currentIndex = _activeSectionIndex;
    if (preferences == null) return;

    final repeatsCurrent = shouldRepeatSection(
      loopCount: preferences.loopCount,
      completedPlays: _completedPlays,
    );
    final nextIndex = repeatsCurrent
        ? currentIndex
        : nextSectionRepeatIndex(
            repeatNextSection: preferences.repeatNextSection,
            currentIndex: currentIndex,
            sectionCount: _repeatSections.length,
          );
    if (nextIndex == null) {
      stopRepeat(resumePlayback: false);
      return;
    }

    _isTransitioning = true;
    final operationToken = ++_operationToken;
    try {
      if (preferences.delayAtEnd && preferences.repeatDelayMs > 0) {
        _resumeAfterDelay = ControlsController.to.isPlaybackPlaying;
        if (_resumeAfterDelay) {
          _pausedForDelay = true;
          await ControlsController.to.pausePlayback();
        }
        await Future<void>.delayed(
          Duration(milliseconds: preferences.repeatDelayMs),
        );
        if (operationToken != _operationToken || !isRepeating.value) return;
      }

      _activeSectionIndex = nextIndex;
      if (repeatsCurrent) {
        if (preferences.loopCount > 0) _completedPlays++;
      } else {
        _completedPlays = preferences.loopCount == 0 ? 0 : 1;
      }
      if (!_setActiveSectionRange()) {
        stopRepeat();
        RpSnackbar.warning(message: LocaleKeys.playbackSectionNotFound.tr);
        return;
      }
      await ControlsController.to.seekTo(_repeatStart!);
      if (_pausedForDelay && _resumeAfterDelay) {
        await ControlsController.to.resumePlayback();
      }
      _pausedForDelay = false;
      _resumeAfterDelay = false;
    } catch (error) {
      stopRepeat();
      RpSnackbar.error(
        message: LocaleKeys.playbackSectionRepeatFailed.trParams({
          'error': error.toString(),
        }),
      );
    } finally {
      _isTransitioning = false;
      final end = _repeatEnd;
      final position = ControlsController.to.videoPosition.value;
      if (isRepeating.value &&
          end != null &&
          position != null &&
          position < end) {
        _awaitingLoopReset = false;
      }
    }
  }

  @override
  void onClose() {
    _positionWorker?.dispose();
    _mediaWorker?.dispose();
    super.onClose();
  }
}
