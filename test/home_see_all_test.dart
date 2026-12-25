import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/home_content.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/screens/traveller_home_section_screen.dart';
import 'package:travelbuddy/screens/traveller_place_options_screen.dart';
import 'package:travelbuddy/screens/traveller_screen7_home.dart';

void main() {
  const sections = ['featured_experience', 'destination', 'recommendation'];
  for (final (index, key) in sections.indexed) {
    testWidgets('See all lists every item of $key', (tester) async {
      tester.view.physicalSize = const Size(1080, 3600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: TravellerHomeScreen(data: TravellerRegistrationData()),
      ));
      await tester.pump();
      await tester.tap(find.text('Home')); // The app opens on Reels.
      await tester.pump();

      await tester.tap(find.text('See all').at(index));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      final page = find.byType(TravellerHomeSectionScreen);
      final items = HomeContent.bundled.items(key);
      for (final item in items) {
        expect(
          find.descendant(of: page, matching: find.text(item.name)),
          findsOneWidget,
        );
      }

      await tester.tap(
        find.descendant(of: page, matching: find.text(items.last.name)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TravellerPlaceOptionsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
