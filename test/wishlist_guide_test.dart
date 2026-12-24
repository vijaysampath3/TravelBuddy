import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/wishlist_store.dart';
import 'package:travelbuddy/screens/traveller_place_options_screen.dart';
import 'package:travelbuddy/screens/traveller_reels_view.dart';
import 'package:travelbuddy/screens/traveller_screen_wishlist.dart';

void main() {
  setUp(() => WishlistStore.instance.clear());
  tearDown(() => WishlistStore.instance.clear());

  Future<void> show(WidgetTester tester, Widget body) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: body)));
    await tester.pump();
  }

  testWidgets('a reel saved to the wishlist opens its details, not tickets',
      (tester) async {
    await show(tester, const TravellerReelsView());
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await show(tester, const TravellerWishlistScreen());
    expect(find.text('Thotlakonda Beach'), findsOneWidget);
    expect(find.text('Travel guide'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);

    await tester.tap(find.text('View →'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(TravellerPlaceOptionsScreen), findsNothing);

    await tester.tap(find.text('Add to trip'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Added Thotlakonda Beach'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a place with tickets still opens its options', (tester) async {
    WishlistStore.instance.toggle(const WishlistDestination(
      title: 'Rushikonda Beach',
      subtitle: 'Beaches',
      imagePath: 'assets/images/booking_rushikonda.png',
      adultPrice: 599,
    ));
    await show(tester, const TravellerWishlistScreen());
    expect(find.text('From ₹599'), findsOneWidget);
    await tester.tap(find.text('Options →'));
    await tester.pumpAndSettle();
    expect(find.byType(TravellerPlaceOptionsScreen), findsOneWidget);
  });
}
