import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/models/wishlist_store.dart';
import 'package:travelbuddy/screens/traveller_screen_profile.dart';
import 'package:travelbuddy/services/booking_service.dart';

Future<void> _pumpProfile(
  WidgetTester tester,
  TravellerRegistrationData data,
) async {
  tester.view.physicalSize = const Size(1080, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: Scaffold(body: TravellerProfileScreen(data: data))),
  );
  await tester.pump();
}

void main() {
  testWidgets('a new profile shows no made-up data', (tester) async {
    final original = BookingService.instance;
    BookingService.instance =
        BookingService(send: (_) async => {'bookings': <Object>[]});
    addTearDown(() => BookingService.instance = original);
    await _pumpProfile(tester, TravellerRegistrationData());

    for (final dummy in [
      'Visakhapatnam', 'Silver Explorer', '1240', 'Window',
      'Leisure / Tourism', 'Customizable', '4', '7',
    ]) {
      expect(find.text(dummy), findsNothing, reason: dummy);
    }
    expect(find.text('No passport added'), findsOneWidget);
    expect(find.text('No travellers saved'), findsOneWidget);
    // 6 personal details and 4 travel preferences.
    expect(find.text('Not set'), findsNWidgets(10));

    await tester.tap(find.text('My Trips'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No trips yet'), findsOneWidget);
    expect(find.text('Araku Valley Day Tour'), findsNothing);
  });

  testWidgets('wishlist count is the real one', (tester) async {
    addTearDown(WishlistStore.instance.clear);
    await _pumpProfile(tester, TravellerRegistrationData());
    for (final title in ['A', 'B', 'C']) {
      WishlistStore.instance.toggle(
        WishlistDestination(title: title, subtitle: '', imagePath: ''),
      );
    }
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('saving personal details does not invent a gender',
      (tester) async {
    final data = TravellerRegistrationData();
    await _pumpProfile(tester, data);
    await tester.tap(find.byIcon(Icons.edit_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(data.gender, '');
    expect(data.homeCity, '');
    expect(data.dateOfBirth, isNull);
  });
}
