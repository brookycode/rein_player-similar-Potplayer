import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/app.dart';
import 'package:rein_player/core/video_player.dart';

void main() {
  testWidgets('Application shell smoke test', (WidgetTester tester) async {
    MediaKit.ensureInitialized();
    await GetStorage.init();
    await VideoPlayer.getInstance.ensureInitialized();

    await tester.pumpWidget(RpApp());
    await tester.pump();

    expect(find.text('ReinPlayer'), findsWidgets);
  });
}
