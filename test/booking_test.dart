import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/models/trip_booking.dart';
import 'package:travelbuddy/models/trip_cart_item.dart';
import 'package:travelbuddy/screens/traveller_booking_step2_details.dart';
import 'package:travelbuddy/screens/traveller_my_plans_screen.dart';
import 'package:travelbuddy/services/booking_service.dart';

/// Stands in for the app-bookings function and its table.
class FakeServer {
  final rows = <Map<String, dynamic>>[];
  final requests = <Map<String, Object?>>[];
  bool offline = false;

  Future<Map<String, dynamic>> call(Map<String, Object?> body) async {
    requests.add(body);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (offline) throw Exception('offline');
    if (body['action'] == 'list') return {'bookings': rows};
    final booking = body['booking']! as Map<String, Object?>;
    if (!rows.any((row) => row['id'] == booking['id'])) {
      rows.insert(0, {
        ...booking,
        'booking_code': 'TB-${'${rows.length + 1}'.padLeft(6, '0')}',
        'total': (booking['amount']! as int) - (booking['discount']! as int),
      });
    }
    return {'booking': rows.firstWhere((row) => row['id'] == booking['id'])};
  }
}

Map<String, dynamic> row(String title, DateTime? date) => {
      'id': title,
      'booking_code': 'TB-$title',
      'title': title,
      'date_label': 'Some day',
      'start_date': date?.toIso8601String().substring(0, 10),
      'end_date': null,
      'adults': 1,
      'children': 0,
      'infants': 0,
      'total': 499,
      'payment_method': 'UPI',
    };

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    final original = BookingService.instance;
    BookingService.instance = BookingService(send: server.call);
    addTearDown(() => BookingService.instance = original);
    addTearDown(TripCartStore.instance.clear);
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  testWidgets('a trip is saved after payment and appears in My Plans',
      (tester) async {
    phone(tester);
    final date = DateTime.now().add(const Duration(days: 5));
    final item = TripCartItem(
      id: 'cart',
      title: 'Rushikonda\nBeach',
      subtitle: 'Beach • Vizag',
      imagePath: 'assets/images/booking_rushikonda.png',
      dateLabel: '5 Jan 2027',
      timeslot: '11:00 AM',
      adults: 2,
      children: 0,
      infants: 0,
      totalPrice: 998,
      startDate: date,
      endDate: date,
    );
    TripCartStore.instance.addItem(item);
    await tester.pumpWidget(const MaterialApp(home: Text('Home')));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(
            builder: (_) => TravellerDetailsBookingScreen(
              item: item,
              registrationData: TravellerRegistrationData(
                  fullName: 'Asha Rao', email: 'asha@example.com'),
              finalAmount: 998,
              selectedAddons: const ['Lunch'],
            ),
          ),
        );
    await tester.pumpAndSettle();
    // Nobody is made up: what the app does not know is asked for.
    expect(find.text('Rohan'), findsNothing);
    await tester.tap(find.text('Continue to Payment'));
    await tester.pump();
    expect(find.textContaining('Contact Information fields'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(2), '5550100');
    await tester.tap(find.text('Continue to Payment'));
    await tester.pumpAndSettle();
    expect(find.text('Pay Securely'), findsNothing); // Adult 2 has no name.
    await tester.enterText(fields.at(5), 'Ravi');
    await tester.enterText(fields.at(6), 'Rao');
    await tester.tap(find.text('Continue to Payment'));
    await tester.pumpAndSettle();

    // Nothing is confirmed until the server has it.
    server.offline = true;
    await tester.tap(find.text('Pay Securely'));
    await tester.pump();
    expect(find.text('Booking...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Booking Confirmed!'), findsNothing);
    expect(find.textContaining('not booked yet'), findsOneWidget);
    expect(TripCartStore.instance.items, hasLength(1));

    server.offline = false;
    await tester.tap(find.text('Pay Securely'));
    await tester.pumpAndSettle();
    expect(find.text('Booking Confirmed!'), findsOneWidget);
    expect(TripCartStore.instance.items, isEmpty);
    final sent = [
      for (final request in server.requests)
        request['booking']! as Map<String, Object?>,
    ];
    expect(sent.first['id'], sent.last['id']);
    expect(server.rows.single['title'], 'Rushikonda Beach');
    expect(server.rows.single['contact_phone'], '+91 5550100');
    expect(server.rows.single['travellers'], [
      {'type': 'Adult 1', 'name': 'Mr Asha Rao'},
      {'type': 'Adult 2', 'name': 'Mr Ravi Rao'},
    ]);

    await tester.ensureVisible(find.text('View Booking'));
    await tester.tap(find.text('View Booking'));
    await tester.pumpAndSettle();
    expect(find.text('E-Ticket #TB-000001'), findsOneWidget);
    await tester.tap(find.text('My Plans'));
    await tester.pumpAndSettle();
    expect(find.byType(TravellerMyPlansScreen), findsOneWidget);
    expect(find.text('Rushikonda Beach'), findsOneWidget);
    await tester.tap(find.text('Rushikonda Beach'));
    await tester.pumpAndSettle();
    expect(find.text('Mr Asha Rao\nMr Ravi Rao'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('My Plans shows empty, failed, upcoming and past',
      (tester) async {
    phone(tester);
    server.offline = true;
    await tester
        .pumpWidget(const MaterialApp(home: TravellerMyPlansScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Your trips could not be loaded'), findsOneWidget);

    server.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No trips yet'), findsOneWidget);

    final now = DateTime.now();
    server.rows.addAll([
      row('Old', now.subtract(const Duration(days: 2))),
      row('Later', now.add(const Duration(days: 9))),
      row('Today', now),
    ]);
    BookingService.instance.load(); // Finishes as the clock is pumped.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Upcoming'), lessThan(top('Today')));
    expect(top('Today'), lessThan(top('Later')));
    expect(top('Later'), lessThan(top('Past')));
    expect(top('Past'), lessThan(top('Old')));
  });

  test('signing out drops the trips and any late reply', () async {
    server.rows.add(row('Mine', null));
    final loading = BookingService.instance.load();
    BookingService.instance.clear();
    await loading;
    expect(BookingService.instance.bookings, isNull);
  });

  test('a trip ends when its last day is over', () {
    final trip = TripBooking.fromJson(
        {...row('Trip', DateTime(2027, 1, 5)), 'end_date': '2027-01-07'});
    expect(trip.isPast(DateTime(2027, 1, 7, 23)), isFalse);
    expect(trip.isPast(DateTime(2027, 1, 8)), isTrue);
  });
}
