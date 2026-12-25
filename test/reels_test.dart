import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/vizag_reels.dart';
import 'package:travelbuddy/screens/traveller_reels_view.dart';

void main() {
  testWidgets('every bundled reel has its poster, and videos come from the server', (tester) async {
    for (final reel in vizagReels) {
      final asset = reel.imageUrl;
      final data = await tester.runAsync(() => rootBundle.load(asset));
      expect(data!.lengthInBytes, greaterThan(0), reason: asset);
    }
    final loaded = Destination.fromJson({
      'title': 'Lumbini Park',
      'location': '',
      'description': '',
      'image_path': 'reel_lumbini_park.jpg',
      'video_path': 'reel_lumbini_park.mp4',
      'tags': <String>[],
      'facts': <Object>[],
    }, mediaBase: 'https://example.com/');
    expect(loaded.video, 'https://example.com/reel_lumbini_park.mp4');
    expect(loaded.imageUrl, 'assets/images/reel_lumbini_park.jpg');
    expect(vizagReels.map((r) => r.key).toSet().length, vizagReels.length);
  });

  testWidgets('Thotlakonda reel shows its details and can join a trip',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    // No video plugin in tests, so this also covers the poster fallback.
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TravellerReelsView())),
    );
    await tester.pump();
    expect(find.text('Thotlakonda Beach'), findsOneWidget);
    expect(find.text('Sea View'), findsOneWidget);

    await tester.tap(find.text('Explore this place'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('21 km from Vizag station'),
      150,
      scrollable: find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('21 km from Vizag station'), findsOneWidget);

    await tester.tap(find.text('Add to trip'));
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('swiping up shows the Lumbini Park reel', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TravellerReelsView())),
    );
    await tester.pump();
    await tester.fling(find.byType(PageView), const Offset(0, -500), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Lumbini Park'), findsOneWidget);
    expect(find.text('Thotlakonda Beach'), findsNothing);
    expect(find.text('Buddha Statue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
