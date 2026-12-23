import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Full-screen, zoomable view of the current profile photo.
class ProfilePhotoViewScreen extends StatelessWidget {
  final ImageProvider image;
  const ProfilePhotoViewScreen({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          'Profile photo',
          style: AppTheme.sans(color: Colors.white, fontSize: 16),
        ),
      ),
      body: InteractiveViewer(
        maxScale: 5,
        child: SizedBox.expand(
          child: Image(
            image: image,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Text(
                'Could not load the photo.',
                style: AppTheme.sans(color: Colors.white70, fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Position of a photo behind the fixed crop circle.
///
/// At [scale] 1 the photo's shorter side exactly fills the circle. [offset] is
/// the photo centre relative to the circle centre, in circle diameters, so it
/// stays valid when the layout changes size.
class PhotoCrop {
  static const double maxScale = 5;

  final Size imageSize;
  final double scale;
  final Offset offset;

  const PhotoCrop._(this.imageSize, this.scale, this.offset);

  /// Limits zoom and position so the photo always covers the whole circle.
  factory PhotoCrop(
    Size imageSize, {
    double scale = 1,
    Offset offset = Offset.zero,
  }) {
    final s = scale.clamp(1.0, maxScale).toDouble();
    final maxX = (imageSize.width / imageSize.shortestSide * s - 1) / 2;
    final maxY = (imageSize.height / imageSize.shortestSide * s - 1) / 2;
    return PhotoCrop._(
      imageSize,
      s,
      Offset(
        offset.dx.clamp(-maxX, maxX).toDouble(),
        offset.dy.clamp(-maxY, maxY).toDouble(),
      ),
    );
  }

  /// The square of the original photo, in pixels, that the circle covers.
  Rect get sourceRect {
    final side = imageSize.shortestSide / scale;
    return Rect.fromCenter(
      center: imageSize.center(Offset.zero) - offset * side,
      width: side,
      height: side,
    );
  }
}

/// Lets the user drag and pinch a photo behind a circle and pops with the
/// selected square as PNG bytes, or null when cancelled.
///
/// Takes ownership of [image] and disposes it.
class ProfilePhotoCropScreen extends StatefulWidget {
  final ui.Image image;
  const ProfilePhotoCropScreen({super.key, required this.image});

  @override
  State<ProfilePhotoCropScreen> createState() => _ProfilePhotoCropScreenState();
}

class _ProfilePhotoCropScreenState extends State<ProfilePhotoCropScreen> {
  static const double _maxOutputSize = 720;

  late PhotoCrop _crop = PhotoCrop(
    Size(widget.image.width.toDouble(), widget.image.height.toDouble()),
  );
  late PhotoCrop _startCrop;
  late Offset _startFocal;
  bool _isSaving = false;

  @override
  void dispose() {
    widget.image.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final source = _crop.sourceRect;
      final size = math.min(source.width, _maxOutputSize).ceil();
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawImageRect(
        widget.image,
        source,
        Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        Paint()..filterQuality = FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      final output = await picture.toImage(size, size);
      picture.dispose();
      final bytes = await output.toByteData(format: ui.ImageByteFormat.png);
      output.dispose();
      if (bytes == null) throw StateError('No image data');
      if (mounted) Navigator.of(context).pop(bytes.buffer.asUint8List());
    } catch (error) {
      debugPrint('Could not crop the photo: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not crop the photo. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Drag and pinch to adjust',
                style: AppTheme.sans(color: Colors.white, fontSize: 14),
              ),
            ),
            Expanded(child: LayoutBuilder(builder: _buildCropArea)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed:
                        _isSaving ? null : () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: AppTheme.sans(color: Colors.white, fontSize: 15),
                    ),
                  ),
                  TextButton(
                    onPressed: _isSaving ? null : _save,
                    child: Text(
                      _isSaving ? 'Saving...' : 'Done',
                      style: AppTheme.sans(
                        color: AppTheme.primaryOrange,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCropArea(BuildContext context, BoxConstraints constraints) {
    final area = constraints.biggest;
    final center = area.center(Offset.zero);
    final diameter = math.max(1.0, area.shortestSide - 32);
    final imageSize =
        _crop.imageSize * (diameter / _crop.imageSize.shortestSide * _crop.scale);

    return GestureDetector(
      key: const ValueKey('profile-photo-crop-area'),
      behavior: HitTestBehavior.opaque,
      onScaleStart: (details) {
        _startCrop = _crop;
        _startFocal = (details.localFocalPoint - center) / diameter;
      },
      onScaleUpdate: (details) {
        if (_isSaving) return;
        final focal = (details.localFocalPoint - center) / diameter;
        final scale = (_startCrop.scale * details.scale)
            .clamp(1.0, PhotoCrop.maxScale)
            .toDouble();
        // Keep the point under the fingers in place while zooming.
        final offset = focal -
            (_startFocal - _startCrop.offset) * (scale / _startCrop.scale);
        setState(() {
          _crop = PhotoCrop(_crop.imageSize, scale: scale, offset: offset);
        });
      },
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: Rect.fromCenter(
                center: center + _crop.offset * diameter,
                width: imageSize.width,
                height: imageSize.height,
              ),
              child: RawImage(
                image: widget.image,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _CircleMaskPainter(diameter)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dims everything outside the crop circle.
class _CircleMaskPainter extends CustomPainter {
  final double diameter;
  const _CircleMaskPainter(this.diameter);

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: diameter / 2,
    );
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addOval(circle),
      Paint()..color = Colors.black.withValues(alpha: 0.6),
    );
    canvas.drawOval(
      circle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_CircleMaskPainter oldDelegate) =>
      oldDelegate.diameter != diameter;
}
