import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/models/trip_cart_item.dart';
import 'package:travelbuddy/screens/traveller_plan_trip_results_screen.dart';

void main() {
  testWidgets('added to cart popup closes by itself after 5 seconds',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(TripCartStore.instance.clear);
    await tester.pumpWidget(MaterialApp(
      home: TravellerPlanTripResultsScreen(
        registrationData: TravellerRegistrationData(),
        destination: 'Visakhapatnam',
        dateLabel: 'Today',
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add to Cart').first);
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Book Now'), findsWidgets);

    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });
}
