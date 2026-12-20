import 'package:flutter/material.dart';

/// Custom YouTube Shorts / Reels-style icon with outline and filled states.
class ReelsShortsIcon extends StatelessWidget {
  final Color color;
  final bool filled;
  final double size;

  const ReelsShortsIcon({
    super.key,
    required this.color,
    this.filled = false,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ReelsShortsIconPainter(
        color: color,
        filled: filled,
      ),
    );
  }
}

class _ReelsShortsIconPainter extends CustomPainter {
  final Color color;
  final bool filled;

  const _ReelsShortsIconPainter({
    required this.color,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;

    final outer = Path()
      ..moveTo(14.7 * s, 3.3 * s)
      ..cubicTo(17.1 * s, 2.1 * s, 19.6 * s, 3.6 * s, 19.6 * s, 6.2 * s)
      ..cubicTo(19.6 * s, 7.5 * s, 18.7 * s, 8.5 * s, 17.5 * s, 9.1 * s)
      ..lineTo(16.1 * s, 10.0 * s)
      ..lineTo(17.7 * s, 10.9 * s)
      ..cubicTo(19.7 * s, 12.1 * s, 20.2 * s, 14.7 * s, 18.8 * s, 16.3 * s)
      ..lineTo(9.3 * s, 20.7 * s)
      ..cubicTo(6.9 * s, 21.9 * s, 4.4 * s, 20.4 * s, 4.4 * s, 17.8 * s)
      ..cubicTo(4.4 * s, 16.5 * s, 5.3 * s, 15.5 * s, 6.5 * s, 14.9 * s)
      ..lineTo(7.9 * s, 14.0 * s)
      ..lineTo(6.3 * s, 13.1 * s)
      ..cubicTo(4.3 * s, 11.9 * s, 3.8 * s, 9.3 * s, 5.2 * s, 7.7 * s)
      ..close();

    final play = Path()
      ..moveTo(10.0 * s, 9.3 * s)
      ..lineTo(10.0 * s, 14.7 * s)
      ..lineTo(14.8 * s, 12.0 * s)
      ..close();

    if (filled) {
      final combined = Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(outer, Offset.zero)
        ..addPath(play, Offset.zero);
      canvas.drawPath(
        combined,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    } else {
      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7 * s
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(outer, strokePaint);
      canvas.drawPath(
        play,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ReelsShortsIconPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}
