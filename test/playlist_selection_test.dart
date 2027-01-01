import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:rein_player/features/player_frame/controller/keyboard_shortcut_controller.dart';
import 'package:rein_player/features/player_frame/controller/navigation_context_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/playlist/models/playlist_sort.dart';
import 'package:rein_player/features/settings/controller/keyboard_preferences_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temporaryDirectory;

  setUpAll(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'rein-player-playlist-tests-',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => temporaryDirectory.path,
        );
    await GetStorage.init();
  });

  setUp(() {
    Get.put(AlbumContentController());
  });

  tearDown(() {
    Get.reset();
  });

  tearDownAll(() async {
    await GetStorage().erase();
    await temporaryDirectory.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
  });

  PlaylistItem item(String name) => PlaylistItem(
    name: name,
    location: '${temporaryDirectory.path}/$name',
    isDirectory: false,
  );

  KeyDownEvent deleteKeyDownEvent() => const KeyDownEvent(
    physicalKey: PhysicalKeyboardKey.delete,
    logicalKey: LogicalKeyboardKey.delete,
    timeStamp: Duration.zero,
  );

  void setLargeTestView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  void registerPlaylistKeyboard() {
    final preferences = Get.put(KeyboardPreferencesController());
    preferences.keyBindings.addAll(
      KeyboardPreferencesController.defaultBindings,
    );
    Get.put(NavigationContextController()).switchToPlaylist();
    Get.put(KeyboardController());
  }

  test('visible selection can be inverted without selecting hidden items', () {
    final controller = AlbumContentController.to;
    final matching = item('episode.mkv');
    final hidden = item('concert.mp4');
    controller.currentContent.addAll([matching, hidden]);
    controller.playlistSearchQuery.value = 'episode';

    controller.selectAllVisibleItems();
    expect(controller.selectedLocations, {matching.location});

    controller.invertVisibleItemSelection();
    expect(controller.selectedLocations, isEmpty);
    expect(controller.currentContent, [matching, hidden]);
  });

  test('custom playlist order moves selected items up and down', () async {
    final controller = AlbumContentController.to;
    final first = item('first.mkv');
    final second = item('second.mkv');
    final third = item('third.mkv');
    controller.currentContent.addAll([first, second, third]);
    controller.selectedLocations.add(second.location);

    expect(await controller.moveSelectedInCustomOrder(-1), isTrue);
    expect(controller.currentContent, [second, first, third]);

    expect(await controller.moveSelectedInCustomOrder(1), isTrue);
    expect(controller.currentContent, [first, second, third]);

    expect(await controller.moveSelectedInCustomOrder(-1), isTrue);
    expect(controller.currentContent, [second, first, third]);
  });

  test('removing selected entries changes only the current listing', () async {
    final controller = AlbumContentController.to;
    final selected = item('selected.mkv');
    final retained = item('retained.mkv');
    await File(selected.location).writeAsBytes([1]);
    controller.currentContent.addAll([selected, retained]);
    controller.selectedLocations.add(selected.location);
    controller.selectedIndex.value = 1;
    controller.lastNavigationIndex.value = 1;

    expect(controller.removeSelectedFromCurrentList(), 1);
    expect(controller.currentContent, [retained]);
    expect(controller.selectedLocations, isEmpty);
    expect(controller.selectedIndex.value, 0);
    expect(controller.lastNavigationIndex.value, 0);
    expect(await File(selected.location).exists(), isTrue);
  });

  test(
    'removing unselected entries keeps selected items and their files',
    () async {
      final controller = AlbumContentController.to;
      final selected = item('selected-for-keep.mkv');
      final unselected = item('unselected-for-removal.mkv');
      await File(selected.location).writeAsBytes([1]);
      await File(unselected.location).writeAsBytes([1]);
      controller.currentContent.addAll([unselected, selected]);
      controller.selectedLocations.add(selected.location);
      controller.selectedIndex.value = 1;
      controller.lastNavigationIndex.value = 0;

      expect(controller.removeUnselectedFromCurrentList(), 1);
      expect(controller.currentContent, [selected]);
      expect(controller.selectedLocations, {selected.location});
      expect(controller.selectedIndex.value, 0);
      expect(controller.lastNavigationIndex.value, -1);
      expect(await File(selected.location).exists(), isTrue);
      expect(await File(unselected.location).exists(), isTrue);
    },
  );

  test(
    'removing unselected entries is a no-op without a current selection',
    () {
      final controller = AlbumContentController.to;
      final first = item('first.mkv');
      final second = item('second.mkv');
      controller.currentContent.addAll([first, second]);

      expect(controller.removeUnselectedFromCurrentList(), 0);
      expect(controller.currentContent, [first, second]);
    },
  );

  test(
    'removing all entries clears only the current listing and selection',
    () async {
      final controller = AlbumContentController.to;
      final first = item('clear-first.mkv');
      final second = item('clear-second.mkv');
      await File(first.location).writeAsBytes([1]);
      await File(second.location).writeAsBytes([1]);
      controller.currentContent.addAll([first, second]);
      controller.selectedLocations.add(first.location);
      controller.selectedIndex.value = 0;
      controller.lastNavigationIndex.value = 1;

      expect(controller.removeAllFromCurrentList(), 2);
      expect(controller.currentContent, isEmpty);
      expect(controller.selectedLocations, isEmpty);
      expect(controller.selectedIndex.value, -1);
      expect(controller.lastNavigationIndex.value, -1);
      expect(await File(first.location).exists(), isTrue);
      expect(await File(second.location).exists(), isTrue);
      expect(controller.removeAllFromCurrentList(), 0);
    },
  );

  test(
    'duplicate removal keeps the first entry without deleting its file',
    () async {
      final controller = AlbumContentController.to;
      final duplicatePath = '${temporaryDirectory.path}/duplicate.mkv';
      await File(duplicatePath).writeAsBytes([1]);
      final firstEntry = PlaylistItem(
        name: 'First label',
        location: duplicatePath,
        isDirectory: false,
      );
      final secondEntry = PlaylistItem(
        name: 'Other item',
        location: '${temporaryDirectory.path}/other.mkv',
        isDirectory: false,
      );
      final duplicateEntry = PlaylistItem(
        name: 'Second label',
        location: duplicatePath,
        isDirectory: false,
      );
      controller.currentContent.addAll([
        firstEntry,
        secondEntry,
        duplicateEntry,
      ]);

      expect(controller.removeDuplicateEntriesFromCurrentList(), 1);
      expect(controller.currentContent, [firstEntry, secondEntry]);
      expect(await File(duplicatePath).exists(), isTrue);
    },
  );

  test('missing-item cleanup only removes unavailable local paths', () async {
    final controller = AlbumContentController.to;
    final existing = item('existing.mkv');
    final missing = item('missing.mkv');
    final remote = PlaylistItem(
      name: 'Remote stream',
      location: 'https://example.test/stream',
      isDirectory: false,
    );
    await File(existing.location).writeAsBytes([1]);
    controller.currentContent.addAll([existing, missing, remote]);

    expect(await controller.removeMissingLocalItemsFromCurrentList(), 1);
    expect(controller.currentContent, [existing, remote]);
    expect(await File(existing.location).exists(), isTrue);
  });

  test('Delete removes selected entries only in playlist selection mode', () {
    registerPlaylistKeyboard();
    final controller = AlbumContentController.to;
    final selected = item('shortcut-selected.mkv');
    final retained = item('shortcut-retained.mkv');
    controller.currentContent.addAll([selected, retained]);
    controller.selectedLocations.add(selected.location);

    KeyboardController.to.handleKey(deleteKeyDownEvent());
    expect(controller.currentContent, [selected, retained]);

    controller.isPlaylistSelectionMode.value = true;
    KeyboardController.to.handleKey(deleteKeyDownEvent());
    expect(controller.currentContent, [retained]);
    expect(controller.selectedLocations, isEmpty);
  });

  testWidgets('Ctrl+Delete removes unselected entries from the current list', (
    tester,
  ) async {
    setLargeTestView(tester);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        locale: const Locale('en', 'US'),
        home: const Scaffold(body: Text('Playlist')),
      ),
    );
    await tester.pumpAndSettle();
    registerPlaylistKeyboard();
    final controller = AlbumContentController.to;
    final unselected = item('shortcut-unselected.mkv');
    final selected = item('shortcut-kept.mkv');
    controller.isPlaylistSelectionMode.value = true;
    controller.currentContent.addAll([unselected, selected]);
    controller.selectedLocations.add(selected.location);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    KeyboardController.to.handleKey(deleteKeyDownEvent());
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

    expect(controller.currentContent, [selected]);
    expect(controller.selectedLocations, {selected.location});
  });

  testWidgets('Ctrl+5 selects extension sorting in playlist context', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Playlist'))),
    );
    registerPlaylistKeyboard();
    final controller = AlbumContentController.to;
    final mkv = item('episode.mkv');
    final mp4 = item('episode.mp4');
    controller.currentContent.addAll([mkv, mp4]);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    KeyboardController.to.handleKey(
      const KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.digit5,
        logicalKey: LogicalKeyboardKey.digit5,
        timeStamp: Duration.zero,
      ),
    );
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(controller.sortCriterion.value, PlaylistSortCriterion.extension);
    expect(controller.currentContent.map((entry) => entry.location), [
      mkv.location,
      mp4.location,
    ]);
  });
}
