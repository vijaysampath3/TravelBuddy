import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/screens/traveller_screen_sos.dart';
import 'package:travelbuddy/services/sos_service.dart';

class FakeLocator implements SosLocator {
  SosPosition? known;
  SosLocationIssue? issue;
  double latitude = 17.71024;

  @override
  Future<SosPosition?> lastKnown() async => known;

  @override
  Future<SosPosition> current() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (issue case final issue?) throw SosLocationException(issue);
    return SosPosition(
        latitude: latitude, longitude: 83.31842, accuracy: 6, at: DateTime(2026));
  }
}

/// Stands in for the app-sos function.
class FakeServer {
  final requests = <Map<String, Object>>[];
  bool offline = false;
  String status = 'active';
  Duration delay = const Duration(milliseconds: 100);

  Future<Map<String, dynamic>> call(Map<String, Object> body) async {
    requests.add(body);
    await Future<void>.delayed(delay);
    if (offline) throw TimeoutException('offline');
    if (body['action'] == 'cancel') return {'status': 'cancelled'};
    return {'id': 'server-id', 'code': 'SOS-000042', 'status': status};
  }

  Iterable<Map<String, Object>> get reports =>
      requests.where((request) => request['action'] == 'report');
}

void main() {
  late FakeServer server;
  late FakeLocator locator;
  late SosService sos;
  String? uid;

  setUp(() {
    server = FakeServer();
    locator = FakeLocator();
    uid = 'me';
    sos = SosService(send: server.call, locator: () => locator, uid: () => uid);
  });

  testWidgets('sends at once, then the location, then keeps it up to date',
      (tester) async {
    sos.start(const SosContact(name: 'Asha', phone: '+91 5550100'));
    expect(server.requests, hasLength(1));
    expect(server.requests.first, containsPair('name', 'Asha'));
    expect(server.requests.first.containsKey('position'), isFalse);
    expect(server.requests.first['id'],
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));

    await tester.pump(const Duration(seconds: 1));
    expect(sos.phase, SosPhase.sent);
    expect(sos.positionDelivered, isFalse);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(sos.positionDelivered, isTrue);
    expect(server.requests.last['position'], containsPair('latitude', 17.71024));
    // The server may continue an alert that was already open.
    expect(server.requests.last['id'], 'server-id');

    locator.latitude = 17.8;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(server.requests.last['position'], containsPair('latitude', 17.8));
    expect(server.requests.length, inInclusiveRange(4, 5));
    sos.stop();
  });

  testWidgets('keeps trying while offline and never claims it was sent',
      (tester) async {
    server.offline = true;
    sos.start(const SosContact());
    final id = server.requests.first['id'];
    await tester.pump(const Duration(seconds: 1));
    expect(sos.phase, SosPhase.sending);
    expect(sos.lastSendFailed, isTrue);

    server.offline = false;
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(sos.phase, SosPhase.sent);
    expect(sos.lastSendFailed, isFalse);
    // The same id, so a retry cannot create a second alert.
    expect(server.requests[1]['id'], id);
    sos.stop();
  });

  testWidgets('a location found during a slow request is sent straight after',
      (tester) async {
    server.delay = const Duration(seconds: 4);
    sos.start(const SosContact());
    await tester.pump(const Duration(seconds: 3));
    expect(server.requests, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(server.requests, hasLength(2));
    expect(server.requests.last.containsKey('position'), isTrue);
    sos.stop();
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('still alerts the team when location is not allowed',
      (tester) async {
    locator.issue = SosLocationIssue.denied;
    sos.start(const SosContact());
    await tester.pump(const Duration(seconds: 3));
    expect(sos.phase, SosPhase.sent);
    expect(sos.locationIssue, SosLocationIssue.denied);
    // Works again as soon as the person allows it.
    locator.issue = null;
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(sos.positionDelivered, isTrue);
    sos.stop();
  });

  testWidgets('stops when the team resolves the alert', (tester) async {
    sos.start(const SosContact());
    await tester.pump(const Duration(seconds: 3));
    server.status = 'acknowledged';
    await tester.pump(const Duration(seconds: 16));
    await tester.pump(const Duration(seconds: 1));
    expect(sos.phase, SosPhase.acknowledged);
    server.status = 'resolved';
    await tester.pump(const Duration(seconds: 16));
    await tester.pump(const Duration(seconds: 1));
    expect(sos.phase, SosPhase.resolved);
    final count = server.requests.length;
    await tester.pump(const Duration(minutes: 2));
    expect(server.requests, hasLength(count));
  });

  testWidgets('cancelling waits for a report on its way and ends updates',
      (tester) async {
    server.delay = const Duration(seconds: 1);
    sos.start(const SosContact());
    final result = sos.cancel();
    expect(server.requests, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(server.requests.last, {'action': 'cancel'});
    await tester.pump(const Duration(seconds: 1));
    expect(await result, SosCancelResult.cancelled);
    expect(sos.phase, SosPhase.idle);
    await tester.pump(const Duration(minutes: 1));
    expect(server.requests, hasLength(2));
  });

  testWidgets('stays active when the team cannot be told it was cancelled',
      (tester) async {
    sos.start(const SosContact());
    await tester.pump(const Duration(seconds: 3));
    server.offline = true;
    final result = sos.cancel();
    await tester.pump(const Duration(seconds: 1));
    expect(await result, SosCancelResult.failed);
    expect(sos.isActive, isTrue);
    sos.stop();
  });

  testWidgets('never continues under another account', (tester) async {
    sos.start(const SosContact());
    await tester.pump(const Duration(seconds: 3));
    final count = server.requests.length;
    uid = 'someone-else';
    await tester.pump(const Duration(seconds: 20));
    expect(sos.phase, SosPhase.idle);
    expect(server.requests, hasLength(count));
  });

  testWidgets('the screen shows the real alert and location', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    server.offline = true;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TravellerSosScreen(
          data: TravellerRegistrationData(
              fullName: 'Asha', phoneNumber: '5550100'),
          service: sos,
        ),
      ),
    ));
    expect(find.text('READY'), findsOneWidget);

    await tester.tap(find.text('TAP FOR SOS'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(server.requests.first['phone'], '+91 5550100');
    expect(find.text('Not Sent Yet'), findsOneWidget);
    expect(find.text('Delivered ✓'), findsNothing);

    server.offline = false;
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('SOS Sent'), findsOneWidget);
    expect(find.textContaining('SOS-000042'), findsWidgets);
    expect(find.text('17.7102° N, 83.3184° E'), findsOneWidget);
    expect(find.text('Location shared with our team'), findsWidgets);

    await tester.tap(find.text('Got It'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('TAP TO CANCEL'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(server.requests.last, {'action': 'cancel'});
    expect(find.text('STANDBY'), findsOneWidget);
    expect(find.text('Emergency SOS Alert Cancelled'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
