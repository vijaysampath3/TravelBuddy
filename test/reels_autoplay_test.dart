import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/vizag_reels.dart';
import 'package:travelbuddy/screens/traveller_reels_view.dart';
import 'package:travelbuddy/services/remote_content.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Stands in for the native player and lets a test end a video.
class FakeVideoPlayer extends VideoPlayerPlatform {
  final _events = <int, StreamController<VideoEvent>>{};
  final plays = <int>[];
  int _lastId = 0;

  void finish(int id) =>
      _events[id]!.add(VideoEvent(eventType: VideoEventType.completed));

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = ++_lastId;
    _events[id] = StreamController<VideoEvent>()
      ..add(VideoEvent(
        eventType: VideoEventType.initialized,
        size: const Size(478, 850),
        duration: const Duration(seconds: 10),
      ));
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<void> play(int playerId) async => plays.add(playerId);
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}

void main() {
  late FakeVideoPlayer player;

  // Playing videos keep a timer running, so pumpAndSettle can't be used.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openReels(WidgetTester tester) async {
    player = FakeVideoPlayer();
    VideoPlayerPlatform.instance = player;
    // The bundled reels have no video, so give each one a stand-in.
    RemoteContent.reels.content.value = [
      for (final reel in vizagReels)
        Destination(
          title: reel.title,
          location: reel.location,
          description: reel.description,
          imageUrl: reel.imageUrl,
          video: 'test.mp4',
          tags: reel.tags,
          facts: reel.facts,
        ),
    ];
    addTearDown(() => RemoteContent.reels.content.value = vizagReels);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TravellerReelsView())),
    );
    await settle(tester);
    expect(player.plays, [1]);
  }

  testWidgets('a finished reel moves to the next, and the last one replays',
      (tester) async {
    await openReels(tester);
    for (var id = 1; id < vizagReels.length; id++) {
      player.finish(id);
      await settle(tester);
      expect(find.text(vizagReels[id].title), findsOneWidget);
      expect(find.text(vizagReels[id - 1].title), findsNothing);
      expect(player.plays.last, id + 1);
    }

    final last = vizagReels.length;
    final playsBefore = player.plays.length;
    for (var i = 0; i < 2; i++) {
      player.finish(last);
      await settle(tester);
    }
    expect(find.text(vizagReels.last.title), findsOneWidget);
    expect(player.plays.skip(playsBefore), [last, last]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a finished reel stays while its details are open',
      (tester) async {
    await openReels(tester);
    await tester.tap(find.text('Explore this place'));
    await settle(tester);
    player.finish(1);
    await settle(tester);
    expect(find.text('Lumbini Park'), findsNothing);
    expect(player.plays, [1, 1]);

    await tester.tapAt(const Offset(200, 40)); // Close the details.
    await settle(tester);
    player.finish(1);
    await settle(tester);
    expect(find.text('Lumbini Park'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
