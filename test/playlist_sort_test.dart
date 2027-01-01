import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/playlist/models/playlist_item_type.dart';
import 'package:rein_player/features/playlist/models/playlist_sort.dart';
import 'package:rein_player/features/playlist/models/album.dart';

void main() {
  PlaylistItem item(
    String name, {
    bool isDirectory = false,
    String duration = '',
  }) {
    return PlaylistItem(
      name: name,
      location: '/media/$name',
      isDirectory: isDirectory,
      type: isDirectory ? PlaylistItemType.directory : PlaylistItemType.video,
      duration: duration,
    );
  }

  test('sort keeps directories first and orders names naturally', () {
    final directory = item('folder', isDirectory: true);
    final tenth = item('10-video.mkv');
    final second = item('2-video.mkv');

    final items = [tenth, second, directory]
      ..sort((first, second) => comparePlaylistItems(
            first,
            second,
            criterion: PlaylistSortCriterion.name,
            ascending: true,
          ));

    expect(items, [directory, second, tenth]);
  });

  test('sorts by duration and reverses the order', () {
    final short = item('short.mkv', duration: '01:30');
    final long = item('long.mkv', duration: '02:00');

    expect(
      comparePlaylistItems(
        short,
        long,
        criterion: PlaylistSortCriterion.duration,
        ascending: true,
      ),
      lessThan(0),
    );
    expect(
      comparePlaylistItems(
        short,
        long,
        criterion: PlaylistSortCriterion.duration,
        ascending: false,
      ),
      greaterThan(0),
    );
  });

  test('sorts extensions and local file sizes', () async {
    final directory = await Directory.systemTemp.createTemp('playlist-sort-');
    addTearDown(() => directory.delete(recursive: true));
    final smallPath = '${directory.path}/small.mkv';
    final largePath = '${directory.path}/large.mp4';
    await File(smallPath).writeAsBytes([1]);
    await File(largePath).writeAsBytes([1, 2, 3]);
    final small = PlaylistItem(
      name: 'small.mkv',
      location: smallPath,
      isDirectory: false,
    );
    final large = PlaylistItem(
      name: 'large.mp4',
      location: largePath,
      isDirectory: false,
    );
    final smallStat = await FileStat.stat(smallPath);
    final largeStat = await FileStat.stat(largePath);

    expect(
      comparePlaylistItems(
        small,
        large,
        criterion: PlaylistSortCriterion.extension,
        ascending: true,
      ),
      lessThan(0),
    );
    expect(
      comparePlaylistItems(
        small,
        large,
        criterion: PlaylistSortCriterion.size,
        ascending: true,
        firstStat: smallStat,
        secondStat: largeStat,
      ),
      lessThan(0),
    );
  });

  test('unknown file metadata sorts last in either direction', () async {
    final directory = await Directory.systemTemp.createTemp('playlist-sort-');
    addTearDown(() => directory.delete(recursive: true));
    final knownPath = '${directory.path}/known.mkv';
    await File(knownPath).writeAsBytes([1, 2, 3]);
    final knownStat = await FileStat.stat(knownPath);
    final known = PlaylistItem(
      name: 'known.mkv',
      location: knownPath,
      isDirectory: false,
    );
    final unknown = item('unknown.mkv');

    for (final ascending in [true, false]) {
      expect(
        comparePlaylistItems(
          known,
          unknown,
          criterion: PlaylistSortCriterion.size,
          ascending: ascending,
          firstStat: knownStat,
        ),
        lessThan(0),
      );
    }
  });

  test('internal playlist custom item order survives album serialization', () {
    final album = Album(
      name: 'My playlist',
      location: '/media',
      type: AlbumType.internalPlaylist,
      playlistItems: const [
        {
          'name': 'Second.mp4',
          'location': '/media/Second.mp4',
          'isDirectory': false,
          'duration': '00:20',
        },
        {
          'name': 'First.mkv',
          'location': '/media/First.mkv',
          'isDirectory': false,
          'duration': '01:10',
        },
      ],
    );

    final restored = Album.fromJson(album.toJson());
    expect(restored.playlistItems, album.playlistItems);
  });
}
