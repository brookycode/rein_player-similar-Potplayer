import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';

void main() {
  test('subtitle track labels include title and language', () {
    const track = SubtitleTrack('1', 'English', 'en');

    expect(SubtitleController.subtitleTrackDisplayName(track), 'English - en');
  });

  test('subtitle cycling wraps through mpv automatic, tracks, and disabled',
      () {
    const english = SubtitleTrack('1', 'English', 'en');
    const french = SubtitleTrack('2', 'French', 'fr');
    final automatic = SubtitleTrack.auto();
    final disabled = SubtitleTrack.no();

    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: [english, french],
        currentTrack: automatic,
        supportsAutomaticTrack: true,
      )?.id,
      english.id,
    );
    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: [english, french],
        currentTrack: english,
        supportsAutomaticTrack: true,
      )?.id,
      french.id,
    );
    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: [english, french],
        currentTrack: french,
        supportsAutomaticTrack: true,
      )?.id,
      disabled.id,
    );
    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: [english, french],
        currentTrack: disabled,
        supportsAutomaticTrack: true,
      )?.id,
      automatic.id,
    );
  });

  test('native subtitle cycling wraps tracks and skips automatic selection',
      () {
    const english = SubtitleTrack('1', 'English', 'en');
    final disabled = SubtitleTrack.no();

    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: [english],
        currentTrack: disabled,
        supportsAutomaticTrack: false,
      )?.id,
      english.id,
    );
    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: [english],
        currentTrack: english,
        supportsAutomaticTrack: false,
      )?.id,
      disabled.id,
    );
    expect(
      SubtitleController.nextSubtitleTrack(
        availableTracks: const [],
        currentTrack: disabled,
        supportsAutomaticTrack: false,
      ),
      isNull,
    );
  });
}
