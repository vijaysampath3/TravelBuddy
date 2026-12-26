import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// The map plugin's own test seam; it comes with maplibre_gl.
// ignore: depend_on_referenced_packages
import 'package:maplibre_gl_platform_interface/maplibre_gl_platform_interface.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/models/vizag_hotels.dart';
import 'package:travelbuddy/models/vizag_reels.dart';
import 'package:travelbuddy/screens/traveller_explore_map_screen.dart';
import 'package:travelbuddy/screens/traveller_screen7_home.dart';

/// Stands in for the native map and records the markers drawn on it.
class _FakeMap extends MapLibrePlatform {
  final Map<String, List<dynamic>> sources = {};

  Iterable<Map<String, dynamic>> get markers => sources.values
      .expand((features) => features)
      .map((f) => Map<String, dynamic>.from((f as Map)['properties'] as Map));

  int count(String color) =>
      markers.where((m) => m['circleColor'] == color).length;

  @override
  Future<void> initPlatform(int id) async {}

  @override
  Widget buildView(
    Map<String, dynamic> creationParams,
    OnPlatformViewCreatedCallback onPlatformViewCreated,
    Set<Object>? gestureRecognizers,
  ) =>
      _FakeMapView(onReady: () async {
        onPlatformViewCreated(0);
        await Future<void>.value();
        onMapStyleLoadedPlatform.call(null);
      });

  @override
  Future<void> setGeoJsonSource(
    String sourceId,
    Map<String, dynamic> geojson,
  ) async =>
      sources[sourceId] = geojson['features'] as List<dynamic>;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = invocation.memberName;
    if (name == #animateCamera || name == #moveCamera) {
      return Future<bool?>.value(true);
    }
    if (name == #updateMapOptions) return Future<CameraPosition?>.value();
    return Future<void>.value();
  }
}

class _FakeMapView extends StatefulWidget {
  final VoidCallback onReady;
  const _FakeMapView({required this.onReady});

  @override
  State<_FakeMapView> createState() => _FakeMapViewState();
}

class _FakeMapViewState extends State<_FakeMapView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onReady());
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  const blue = '#3B82F6', orange = '#FF5E36', selected = '#E53935';
  late _FakeMap map;

  setUp(() {
    final original = MapLibrePlatform.createInstance;
    map = _FakeMap();
    MapLibrePlatform.createInstance = () => map;
    addTearDown(() => MapLibrePlatform.createInstance = original);
  });

  test('hotels are unique and in the Visakhapatnam area', () {
    expect(vizagHotels.length, greaterThan(50));
    expect(vizagHotels.map((h) => h.id).toSet().length, vizagHotels.length);
    for (final h in vizagHotels) {
      expect(h.name, isNotEmpty);
      expect(h.position.latitude, inInclusiveRange(17.6, 17.95));
      expect(h.position.longitude, inInclusiveRange(83.1, 83.5));
    }
  });

  Future<void> openFromHome(WidgetTester tester, String label) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: TravellerHomeScreen(data: TravellerRegistrationData()),
    ));
    await tester.pump();
    await tester.tap(find.text('Home')); // The app opens on Reels.
    await tester.pump();
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
    expect(find.byType(TravellerExploreMapScreen), findsOneWidget);
  }

  testWidgets('Hotels icon opens the map with hotels only', (tester) async {
    await openFromHome(tester, 'Hotels');
    expect(find.text(vizagHotels.first.name), findsOneWidget);
    expect(find.text('Locate'), findsWidgets);
    expect(find.text('Rushikonda Beach'), findsNothing);
    expect(find.textContaining('₹'), findsNothing);

    // Every hotel is marked, with the first one selected.
    expect(map.count(blue), vizagHotels.length - 1);
    expect(map.count(selected), 1);
    expect(map.count(orange), 0);

    // Swiping to the next card moves the selection.
    await tester.drag(find.byType(PageView).last, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(map.count(selected), 1);
    expect(map.count(blue), vizagHotels.length - 1);

    await tester.enterText(find.byType(TextField), 'novotel');
    await tester.pumpAndSettle();
    expect(find.text('Novotel Varun Beach'), findsOneWidget);
    expect(map.markers.length, 2);
  });

  testWidgets('Explore icon still opens the sights', (tester) async {
    await openFromHome(tester, 'Explore');
    expect(find.text('Rushikonda Beach'), findsOneWidget);
    expect(find.text('Locate'), findsNothing);
    expect(map.count(blue), 0);

    await tester.tap(find.text('Hotels'));
    await tester.pumpAndSettle();
    expect(map.count(blue), vizagHotels.length - 1);
    expect(find.text(vizagHotels.first.name), findsOneWidget);
  });

  testWidgets('every reel is on the map', (tester) async {
    await openFromHome(tester, 'Explore');
    for (final reel in vizagReels) {
      await tester.enterText(find.byType(TextField), reel.title);
      await tester.pumpAndSettle();
      expect(find.text(reel.title), findsWidgets);
      expect(map.count(selected), 1, reason: reel.title);
    }
  });

  testWidgets('places without tickets open the reel details', (tester) async {
    await openFromHome(tester, 'Explore');
    for (final name in [
      'Lumbini Park',
      'Tenneti Park',
      'Thotlakonda Beach',
    ]) {
      await tester.enterText(find.byType(TextField), name.toLowerCase());
      await tester.pumpAndSettle();
      expect(find.text('Travel guide'), findsOneWidget);
      expect(find.textContaining('₹'), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);

      await tester.tap(find.text('View →'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.tap(find.text('Add to trip'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.textContaining('Added $name'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Explore is not highlighted on Home, also after the map closes',
      (tester) async {
    FontWeight? weight(String label) =>
        tester.widget<Text>(find.text(label).first).style?.fontWeight;
    await openFromHome(tester, 'Explore');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    expect(find.byType(TravellerExploreMapScreen), findsNothing);
    for (final label in ['Explore', 'Hotels', 'Transport']) {
      expect(weight(label), FontWeight.w500, reason: label);
    }

    // A fresh Home page starts with nothing selected either.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(MaterialApp(
      home: TravellerHomeScreen(data: TravellerRegistrationData()),
    ));
    await tester.pump();
    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(weight('Explore'), FontWeight.w500);
  });

  testWidgets('place cards fit narrow phones and large text', (tester) async {
    // The real fonts, because the test font is far wider.
    await tester.runAsync(() async {
      final families =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final family in families) {
        final loader = FontLoader(family['family'] as String);
        for (final font in family['fonts'] as List) {
          loader.addFont(rootBundle.load(font['asset'] as String));
        }
        await loader.load();
      }
    });
    MapLibrePlatform.createInstance = _FakeMap.new;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final width in [320.0, 360.0, 411.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        tester.view.physicalSize = Size(width, 800);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          home: const TravellerExploreMapScreen(),
        ));
        await tester.pump(const Duration(seconds: 1));
        final cards = tester.widget<PageView>(find.byType(PageView));
        final count = cards.childrenDelegate.estimatedChildCount!;
        for (var i = 0; i < count; i++) {
          cards.controller!.jumpToPage(i);
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull,
              reason: 'card $i at width $width, text size $scale');
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
