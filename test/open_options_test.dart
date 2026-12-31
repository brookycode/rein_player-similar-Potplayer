import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/helpers/linux_media_input_locations.dart';
import 'package:rein_player/utils/helpers/subtitle_language_preferences.dart';
import 'package:rein_player/utils/helpers/subtitle_combiner.dart';

void main() {
  test('mpv disc navigation only accepts optical-disc playback', () {
    expect(
      LinuxMediaInputLocations.canNavigateWithMpv(
        backend: PlaybackBackendKind.mpv,
        location: 'bd://mpls/00042',
      ),
      isTrue,
    );
    expect(
      LinuxMediaInputLocations.canNavigateWithMpv(
        backend: PlaybackBackendKind.mpv,
        location: 'https://example.test/video.mkv',
      ),
      isFalse,
    );
    expect(
      LinuxMediaInputLocations.canNavigateWithMpv(
        backend: PlaybackBackendKind.vlc,
        location: 'bluray:///dev/sr0',
      ),
      isFalse,
    );
    expect(
      LinuxMediaInputLocations.mpvDiscNavigationActions,
      containsAll({
        'menu',
        'title-menu',
        'popup',
        'up',
        'down',
        'left',
        'right',
        'select',
        'prev',
      }),
    );
  });

  test('subtitle loading preferences default and survive serialization', () {
    final defaults = Settings();
    expect(defaults.subtitleAutoLoadMode, SubtitleAutoLoadMode.fuzzy);
    expect(SubtitleAutoLoadMode.off.mpvValue, 'no');
    expect(SubtitleAutoLoadMode.exact.mpvValue, 'exact');
    expect(SubtitleAutoLoadMode.fuzzy.mpvValue, 'fuzzy');
    expect(SubtitleAutoLoadMode.all.mpvValue, 'all');
    expect(defaults.subtitlePreferredLanguages, isEmpty);
    expect(defaults.subtitleSearchPaths, isEmpty);
    expect(defaults.subtitleAutoReload, isFalse);

    final restored = Settings.fromJson(
      Settings(
        subtitleAutoLoadMode: SubtitleAutoLoadMode.exact,
        subtitlePreferredLanguages: 'eng,en,ja',
        subtitleSearchPaths: ['/media/subtitles', '/home/user/subs'],
        subtitleAutoReload: true,
      ).toJson(),
    );

    expect(restored.subtitleAutoLoadMode, SubtitleAutoLoadMode.exact);
    expect(restored.subtitlePreferredLanguages, 'eng,en,ja');
    expect(
        restored.subtitleSearchPaths, ['/media/subtitles', '/home/user/subs']);
    expect(restored.subtitleAutoReload, isTrue);
  });

  test('subtitle preferred language codes are normalized and validated', () {
    expect(
      normalizeSubtitlePreferredLanguages(' eng, en,JA,eng ,, '),
      'eng,en,JA',
    );
    expect(
      () => normalizeSubtitlePreferredLanguages('English language'),
      throwsFormatException,
    );
    final boundary = [
      ...List.generate(30, (index) => 'l${index.toString().padLeft(15, '0')}'),
      'en',
    ].join(',');
    expect(boundary.length, 512);
    expect(normalizeSubtitlePreferredLanguages(boundary), boundary);
    expect(
      () => normalizeSubtitlePreferredLanguages('$boundary,eng'),
      throwsFormatException,
    );
  });

  test('Open options survive settings serialization', () {
    final settings = Settings(
      openFileFilter: OpenFileFilter.playlists,
      defaultOpenAction: DefaultOpenAction.navigator,
      urlHistory: ['https://example.test/video.m3u8'],
      rememberUrlHistory: false,
      autoPasteUrlFromClipboard: true,
      lastOpenedLocalMediaPath: '/media/movie.mp4',
    );

    final restored = Settings.fromJson(settings.toJson());

    expect(restored.openFileFilter, OpenFileFilter.playlists);
    expect(restored.defaultOpenAction, DefaultOpenAction.navigator);
    expect(restored.urlHistory, settings.urlHistory);
    expect(restored.rememberUrlHistory, isFalse);
    expect(restored.autoPasteUrlFromClipboard, isTrue);
    expect(restored.lastOpenedLocalMediaPath, '/media/movie.mp4');
  });

  test('combined subtitle cues are sorted and emitted as SRT', () {
    final combined = RpSubtitleCombiner.combine([
      'WEBVTT\n\n00:00:02.500 --> 00:00:04.000\nSecond',
      '1\n00:00:01,000 --> 00:00:02,000\nFirst',
    ]);

    expect(
      combined,
      '1\n00:00:01,000 --> 00:00:02,000\nFirst\n\n'
      '2\n00:00:02,500 --> 00:00:04,000\nSecond',
    );
  });

  test('combines ASS and SSA dialogue as plain-text SRT cues', () {
    final combined = RpSubtitleCombiner.combine([
      '[Script Info]\n'
          'Title: ASS sample\n'
          '[Events]\n'
          'Format: Layer, Start, End, Style, Name, MarginL, MarginR, '
          'MarginV, Effect, Text\n'
          'Dialogue: 0,0:00:02.50,0:00:04.00,Default,,0,0,0,,'
          '{\\i1}Second\\Nline{\\i0}',
      '[Script Info]\n'
          'Title: SSA sample\n'
          '[Events]\n'
          'Format: Marked, Start, End, Style, Name, MarginL, MarginR, '
          'MarginV, Effect, Text\n'
          'Dialogue: Marked=0,0:00:01.00,0:00:02.00,Default,,0000,0000,'
          '0000,,First, with comma',
    ]);

    expect(
      combined,
      '1\n00:00:01,000 --> 00:00:02,000\nFirst, with comma\n\n'
      '2\n00:00:02,500 --> 00:00:04,000\nSecond\nline',
    );
  });

  test('subtitle combining rejects files without valid cues', () {
    expect(
      () => RpSubtitleCombiner.combine(['not a subtitle']),
      throwsFormatException,
    );
  });

  test('Linux media source URIs use backend-specific schemes', () {
    expect(
      LinuxMediaInputLocations.videoDevice(
        backend: PlaybackBackendKind.mpv,
        devicePath: '/dev/video0',
      ),
      'av://v4l2:/dev/video0',
    );
    expect(
      LinuxMediaInputLocations.videoDevice(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/dev/video0',
      ),
      'v4l2:///dev/video0',
    );
    expect(
      LinuxMediaInputLocations.videoDevice(
        backend: PlaybackBackendKind.gstreamer,
        devicePath: '/dev/video0',
      ),
      'v4l2:///dev/video0',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.mpv,
        devicePath: '/dev/sr0',
        bluRay: true,
      ),
      'bd://',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.mpv,
        devicePath: '/media/disc',
        bluRay: true,
        bluRayPlaylistId: '00042',
      ),
      'bd://mpls/00042',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/dev/sr0',
        bluRay: true,
        bluRayPlaylistId: '00042',
      ),
      'bluray:///dev/sr0',
    );
    expect(
      () => LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.mpv,
        devicePath: '/media/disc',
        bluRay: true,
        bluRayPlaylistId: '../42',
      ),
      throwsArgumentError,
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/dev/sr0',
        bluRay: false,
      ),
      'dvd:///dev/sr0',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.gstreamer,
        devicePath: '/dev/sr0',
        bluRay: false,
      ),
      'dvd://',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/media/disc images/movie #1.iso',
        bluRay: false,
      ),
      'dvd:///media/disc%20images/movie%20%231.iso',
    );
    expect(
      LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.vlc,
        devicePath: '/media/discs/movie.iso',
        bluRay: true,
      ),
      'bluray:///media/discs/movie.iso',
    );
    expect(
      () => LinuxMediaInputLocations.opticalDisc(
        backend: PlaybackBackendKind.gstreamer,
        devicePath: '/dev/sr0',
        bluRay: true,
      ),
      throwsUnsupportedError,
    );
  });
}
