import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelbuddy/models/traveller_registration_data.dart';
import 'package:travelbuddy/screens/profile_photo_screens.dart';
import 'package:travelbuddy/screens/traveller_screen_profile.dart';

/// 400x200: left half red, right half blue.
ui.Image _testImage() {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(const Rect.fromLTWH(0, 0, 200, 200),
        Paint()..color = const Color(0xFFFF0000))
    ..drawRect(const Rect.fromLTWH(200, 0, 200, 200),
        Paint()..color = const Color(0xFF0000FF));
  return recorder.endRecording().toImageSync(400, 200);
}

void main() {
  const size = Size(400, 200);

  test('crop starts centred and never leaves the photo', () {
    expect(PhotoCrop(size).sourceRect, const Rect.fromLTWH(100, 0, 200, 200));
    expect(PhotoCrop(size, offset: const Offset(9, 9)).sourceRect,
        const Rect.fromLTWH(0, 0, 200, 200));
    expect(PhotoCrop(size, scale: 0.1).scale, 1);
    expect(PhotoCrop(size, scale: 2, offset: const Offset(-9, -9)).sourceRect,
        const Rect.fromLTWH(300, 100, 100, 100));
  });

  testWidgets('dragging selects the part that is saved', (tester) async {
    Uint8List? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await Navigator.of(context).push<Uint8List>(
              MaterialPageRoute(
                builder: (_) => ProfilePhotoCropScreen(image: _testImage()),
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Drag right, revealing the left (red) half.
    await tester.drag(
      find.byKey(const ValueKey('profile-photo-crop-area')),
      const Offset(700, 0),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.text('Done'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePhotoCropScreen), findsNothing);
    expect(result, isNotNull);
    await tester.runAsync(() async {
      final image = await decodeImageFromList(result!);
      expect((image.width, image.height), (200, 200));
      final pixels = (await image.toByteData())!;
      for (final x in [2, 100, 197]) {
        final i = (100 * 200 + x) * 4;
        expect(pixels.getUint8(i), greaterThan(250));
        expect(pixels.getUint8(i + 2), lessThan(5));
      }
    });
  });

  testWidgets('photo sheet offers View only when there is a photo',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('tb_photo');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/p.png');
    await tester.runAsync(() async {
      final data =
          await _testImage().toByteData(format: ui.ImageByteFormat.png);
      file.writeAsBytesSync(data!.buffer.asUint8List());
    });

    Future<void> openSheet(String path) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          key: ValueKey(path),
          body: TravellerProfileScreen(
            data: TravellerRegistrationData(profileImagePath: path),
          ),
        ),
      ));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.camera_alt_rounded).first);
      await tester.pumpAndSettle();
    }

    await openSheet('');
    expect(find.text('Update Profile Photo'), findsOneWidget);
    expect(find.text('View Photo'), findsNothing);
    Navigator.of(tester.element(find.text('Update Profile Photo'))).pop();
    await tester.pumpAndSettle();

    await openSheet(file.path);
    await tester.tap(find.text('View Photo'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePhotoViewScreen), findsOneWidget);
  });
}
