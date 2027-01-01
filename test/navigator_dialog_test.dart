import 'dart:convert';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/player_frame/helpers/linux_mounted_locations.dart';
import 'package:rein_player/features/player_frame/helpers/linux_user_directories.dart';
import 'package:rein_player/features/player_frame/views/navigator_dialog.dart';
import 'package:rein_player/utils/localization/app_translations.dart';
import 'package:rein_player/utils/helpers/subtitle_document.dart';

Future<void> _pumpNavigator(WidgetTester tester) async {
  await tester.pump();
  for (var frame = 0; frame < 6; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late Directory directory;

  setUp(() async {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = const Locale('id');
    directory = await Directory.systemTemp.createTemp('rein-navigator-test-');
    await Directory('${directory.path}/sample-folder').create();
    await File('${directory.path}/sample-video.mp4').writeAsBytes([]);
    await File('${directory.path}/notes.txt').writeAsString('not media');
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  testWidgets('lists media and folders, filters unsupported files', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          backgroundColor: 0xFF123456,
          sidebarColor: 0xFF654321,
          textColor: 0xFFABCDEF,
          secondaryTextColor: 0xFF123ABC,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Penjelajah File'), findsNWidgets(2));
    expect(find.text('Cari file dan folder'), findsOneWidget);
    expect(find.text('sample-folder'), findsOneWidget);
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('notes.txt'), findsNothing);
    expect(
      tester
          .widget<Material>(find.byKey(const ValueKey('navigator-sidebar')))
          .color,
      const Color(0xFF654321),
    );
    expect(
      tester.widget<Text>(find.text('sample-video.mp4')).style?.color,
      const Color(0xFFABCDEF),
    );
    expect(
      tester.widget<Text>(find.text('.MP4')).style?.color,
      const Color(0xFF123ABC),
    );

    await tester.enterText(find.byType(TextField).last, 'sample-video');
    await tester.pump();
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('sample-folder'), findsNothing);
  });

  testWidgets('hides file search when disabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          showSearch: false,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Cari file dan folder'), findsNothing);
    expect(find.text('sample-video.mp4'), findsOneWidget);
  });

  testWidgets('opens the Pictures quick location', (tester) async {
    final picturesDirectory = Directory('${directory.path}/Pictures');
    final documentsDirectory = Directory('${directory.path}/Dokumente');
    await tester.runAsync(() async {
      await picturesDirectory.create();
      await File('${picturesDirectory.path}/picture-video.mp4')
          .writeAsBytes([]);
      await documentsDirectory.create();
      await File('${documentsDirectory.path}/document-video.mp4')
          .writeAsBytes([]);
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          userDirectoryLoader: (homeDirectory) async => {
            ...LinuxUserDirectories.defaults(homeDirectory),
            LinuxUserDirectories.pictures: picturesDirectory.path,
            LinuxUserDirectories.documents: documentsDirectory.path,
          },
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await _pumpNavigator(tester);

    await tester.tap(find.text('Gambar'));
    await _pumpNavigator(tester);

    expect(find.text('picture-video.mp4'), findsOneWidget);
    await tester.tap(find.text('Dokumen'));
    await _pumpNavigator(tester);
    expect(find.text('document-video.mp4'), findsOneWidget);
  });

  testWidgets('hides the Pictures quick location when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          showPictures: false,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await _pumpNavigator(tester);

    expect(find.text('Gambar'), findsNothing);
  });

  testWidgets('hides the Documents quick location when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          showDocuments: false,
        ),
      ),
    );
    await _pumpNavigator(tester);

    expect(find.text('Dokumen'), findsNothing);
  });

  testWidgets('details view shows file type and size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          detailsView: true,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
        ),
      ),
    );
    await _pumpNavigator(tester);
    await tester.runAsync(
      () => File('${directory.path}/sample-video.mp4').stat(),
    );
    await _pumpNavigator(tester);

    expect(find.textContaining('MP4 | 0 B'), findsOneWidget);
    expect(find.textContaining('Folder | '), findsOneWidget);
  });

  testWidgets('image previews are opt-in and limited to local image files', (
    tester,
  ) async {
    await tester.runAsync(
      () => File('${directory.path}/cover.png').writeAsBytes([]),
    );

    Widget buildNavigator({required bool imagePreviewOnHover}) => MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale("en", "US"), Locale("id")],
      locale: const Locale('id'),
      home: NavigatorDialog(
        key: ValueKey(imagePreviewOnHover),
        initialDirectory: directory.path,
        mountedLocationsLoader: () async => const [],
        imagePreviewOnHover: imagePreviewOnHover,
        directoryLoader: (path) async =>
            Directory(path).listSync(followLinks: false),
      ),
    );

    await tester.pumpWidget(buildNavigator(imagePreviewOnHover: true));
    await _pumpNavigator(tester);

    expect(find.text('cover.png'), findsOneWidget);
    final videoFinder = find.text('sample-video.mp4');
    final tooltip = tester.widget<Tooltip>(
      find.ancestor(of: videoFinder, matching: find.byType(Tooltip)),
    );
    expect(tooltip.richMessage, isA<TextSpan>());

    await tester.pumpWidget(buildNavigator(imagePreviewOnHover: false));
    await _pumpNavigator(tester);
    expect(find.text('cover.png'), findsNothing);
    expect(
      find.ancestor(of: videoFinder, matching: find.byType(Tooltip)),
      findsNothing,
    );
  });

  testWidgets('video thumbnails load only when the file preview is opened', (
    tester,
  ) async {
    var thumbnailRequests = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          imagePreviewOnHover: true,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
          videoThumbnailLoader: (_) async {
            thumbnailRequests++;
            return base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l9sAAAAASUVORK5CYII=',
            );
          },
        ),
      ),
    );
    await _pumpNavigator(tester);

    expect(thumbnailRequests, 0);
    final videoFinder = find.text('sample-video.mp4');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    await mouse.moveTo(tester.getCenter(videoFinder));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 100));

    expect(thumbnailRequests, 1);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('thumbnail view shows local image and video previews', (
    tester,
  ) async {
    var thumbnailRequests = 0;
    File('${directory.path}/cover.png').writeAsBytesSync(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l9sAAAAASUVORK5CYII=',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          thumbnailView: true,
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
          userDirectoryLoader: (homeDirectory) async =>
              LinuxUserDirectories.defaults(homeDirectory),
          mountedLocationsLoader: () async => const [],
          videoThumbnailLoader: (_) async {
            thumbnailRequests++;
            return base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l9sAAAAASUVORK5CYII=',
            );
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('sample-video.mp4'), findsOneWidget);
    expect(find.text('cover.png'), findsOneWidget);
    expect(find.text('notes.txt'), findsNothing);
    expect(thumbnailRequests, 1);
  });

  testWidgets('chapter list loads and seeks to the selected chapter', (
    tester,
  ) async {
    Duration? soughtPosition;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          chapterLoader: () async => const [
            NavigatorChapter(
              index: 0,
              title: 'Opening',
              position: Duration(seconds: 12),
            ),
          ],
          chapterSeeker: (position) async {
            soughtPosition = position;
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final sectionList = find.descendant(
      of: find.byKey(const ValueKey('navigator-sidebar')),
      matching: find.byType(ListView),
    );
    await tester.drag(sectionList, const Offset(0, -600));
    await tester.pump();
    final chaptersSection = find.text('Bab').first;
    await tester.tap(chaptersSection);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Opening'), findsOneWidget);
    expect(find.text('00:12'), findsOneWidget);

    await tester.tap(find.text('Opening'));
    expect(soughtPosition, const Duration(seconds: 12));
  });

  testWidgets('hides optional Navigator sections when disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          initialDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          showAlbumSection: false,
          showUrlSection: false,
          showMenuSection: false,
          showSubtitleSection: false,
          showRemoteSection: false,
          showBookmarkSection: false,
          showCurrentFileSection: false,
          showChapterSection: false,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Penjelajah Album'), findsNothing);
    expect(find.text('Penjelajah URL'), findsNothing);
    expect(find.text('Penjelajah Menu'), findsNothing);
    expect(find.text('Penjelajah Subtitle'), findsNothing);
    expect(find.text('Server FTP/WebDAV/HTTP'), findsNothing);
    expect(find.text('Penanda'), findsNothing);
    expect(find.text('File Saat Ini'), findsNothing);
    expect(find.text('Bab'), findsNothing);
    expect(find.text('Penjelajah File'), findsNWidgets(2));
  });

  testWidgets('mounted location visibility follows its setting', (
    tester,
  ) async {
    Widget buildNavigator({required bool showMountedLocations}) => MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale("en", "US"), Locale("id")],
      locale: const Locale('id'),
      home: NavigatorDialog(
        key: ValueKey(showMountedLocations),
        initialDirectory: directory.path,
        homeDirectory: directory.path,
        showMountedLocations: showMountedLocations,
        mountedLocationsLoader: () async => [
          const LinuxMountedLocation('/mnt/test-share'),
        ],
      ),
    );

    await tester.pumpWidget(buildNavigator(showMountedLocations: true));
    await _pumpNavigator(tester);
    expect(find.text('test-share'), findsOneWidget);
    expect(find.byIcon(Icons.storage), findsOneWidget);

    await tester.pumpWidget(buildNavigator(showMountedLocations: false));
    await _pumpNavigator(tester);

    expect(find.text('test-share'), findsNothing);
    expect(find.byIcon(Icons.storage), findsNothing);
  });

  testWidgets('Scenes subtitle cues seek to their start time', (tester) async {
    Duration? soughtPosition;
    final document = SubtitleDocument.parse(
      '1\n00:00:02,000 --> 00:00:03,000\nFirst cue\n\n'
      '2\n00:00:05,000 --> 00:00:06,000\nSecond cue\n',
      format: SubtitleDocumentFormat.srt,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('id'),
        home: NavigatorDialog(
          openScenes: true,
          initialDirectory: directory.path,
          homeDirectory: directory.path,
          mountedLocationsLoader: () async => const [],
          directoryLoader: (path) async =>
              Directory(path).listSync(followLinks: false),
          chapterLoader: () async => const [],
          sceneSubtitleLoader: () async =>
              (path: 'sample.srt', document: document),
          sceneSubtitleSeeker: (position) async {
            soughtPosition = position;
          },
        ),
      ),
    );
    await _pumpNavigator(tester);

    await tester.tap(find.text('Subtitle'));
    await _pumpNavigator(tester);
    await tester.tap(find.text('Buka subtitle'));
    await _pumpNavigator(tester);

    expect(find.text('First cue'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'second cue');
    await _pumpNavigator(tester);
    expect(find.text('Second cue'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('navigator-scene-cue-0')));
    await _pumpNavigator(tester);

    expect(soughtPosition, const Duration(seconds: 5));
  });
}
