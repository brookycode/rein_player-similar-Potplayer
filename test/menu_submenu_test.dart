import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/views/menu/menu_item.dart';
import 'package:rein_player/features/settings/views/menu/sub_menu.dart';

void main() {
  testWidgets('oversized submenu scrolls within its available height', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale("en", "US"), Locale("id")],
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: Submenu(
              maxHeight: 100,
              items: List.generate(
                20,
                (index) => RpMenuItem(text: 'Bookmark $index'),
              ),
            ),
          ),
        ),
      ),
    );

    final scrollView = find.byType(SingleChildScrollView);
    expect(tester.getSize(scrollView).height, 100);

    final scrollState = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrollState.position.maxScrollExtent, greaterThan(0));
    await tester.drag(scrollView, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(scrollState.position.pixels, greaterThan(0));
  });
}
