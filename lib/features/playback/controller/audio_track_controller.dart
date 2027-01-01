import 'dart:io';

import 'package:get/get.dart';
import 'package:rein_player/core/file_picker.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';
import 'package:rein_player/utils/constants/rp_extensions.dart';

class AudioTrackController extends GetxController {
  static AudioTrackController get to => Get.find();

  final player = VideoAndControlController.to.videoPlayerController.player;

  final RxList<AudioTrack> availableAudioTracks = <AudioTrack>[].obs;

  final Rx<AudioTrack?> currentAudioTrack = Rx<AudioTrack?>(null);

  @override
  void onInit() {
    super.onInit();
    _setupAudioTrackListener();
  }

  void _setupAudioTrackListener() {
    player.stream.tracks.listen((tracks) {
      availableAudioTracks.value = tracks.audio;

      if (tracks.audio.isNotEmpty && currentAudioTrack.value == null) {
        currentAudioTrack.value = tracks.audio.first;
      }
    });

    player.stream.track.listen((track) {
      currentAudioTrack.value = track.audio;
    });
  }

  /// Switch to a specific audio track
  Future<void> selectAudioTrack(AudioTrack track) async {
    try {
      await player.setAudioTrack(track);
      currentAudioTrack.value = track;
      RpSnackbar.success(
        title: LocaleKeys.snackAudioTrackChanged.tr,
        message: LocaleKeys.snackAudioTrackChangedMsg.trArgsFmt([
          getAudioTrackDisplayName(track),
        ]),
      );
    } catch (e) {
      RpSnackbar.error(
        message: LocaleKeys.snackFailedSwitchAudioTrack.trArgsFmt([
          e.toString(),
        ]),
      );
    }
  }

  Future<void> loadExternalAudio() async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      RpSnackbar.warning(
        message: 'External audio loading requires the mpv playback backend.',
      );
      return;
    }

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'aac',
        'ac3',
        'dts',
        'flac',
        'm4a',
        'mp3',
        'ogg',
        'opus',
        'wav',
      ],
    );
    if (result.single.path == null) return;

    final track = AudioTrack.uri(
      result.single.path!,
      title: result.single.name,
    );
    await player.setAudioTrack(track);
    currentAudioTrack.value = track;
  }

  Future<void> loadMatchingExternalAudio(String mediaPath) async {
    if (SettingsController.to.settings.playbackBackend !=
        PlaybackBackendKind.mpv) {
      return;
    }
    try {
      final mediaFile = File(mediaPath);
      if (!await mediaFile.exists()) return;
      final stem = path.basenameWithoutExtension(mediaPath).toLowerCase();
      final candidates = <String>[];
      await for (final entity in mediaFile.parent.list(followLinks: false)) {
        if (entity is! File ||
            !RpFileExtensions.audioExtensions.contains(
              path.extension(entity.path).toLowerCase(),
            ) ||
            path.basenameWithoutExtension(entity.path).toLowerCase() != stem) {
          continue;
        }
        candidates.add(entity.path);
      }
      if (candidates.isEmpty) return;
      candidates.sort();
      final audioPath = candidates.first;
      await player.setAudioTrack(
        AudioTrack.uri(audioPath, title: path.basename(audioPath)),
      );
    } catch (error) {
      RpSnackbar.warning(
        message: LocaleKeys.snackFailedSwitchAudioTrack.trArgsFmt([
          error.toString(),
        ]),
      );
    }
  }

  String getAudioTrackDisplayName(AudioTrack track) {
    final parts = <String>[];

    if (track.title?.isNotEmpty == true) {
      parts.add(track.title!);
    }

    if (track.language?.isNotEmpty == true) {
      parts.add(track.language!);
    }

    // Add track ID as fallback
    parts.add(LocaleKeys.audioTrack.trArgsFmt([track.id]));

    return parts.join(' - ');
  }

  /// Check if an audio track is currently selected
  bool isTrackSelected(AudioTrack track) {
    return currentAudioTrack.value?.id == track.id;
  }

  /// Reset audio tracks when video changes
  void resetAudioTracks() {
    availableAudioTracks.clear();
    currentAudioTrack.value = null;
  }
}
