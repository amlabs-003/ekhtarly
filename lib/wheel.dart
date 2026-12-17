import 'dart:math';

import 'package:flutter/material.dart';

/// Draws the decision wheel: coloured segments with rotated labels,
/// a pointer at the top and a centre hub.
class WheelPainter extends CustomPainter {
  WheelPainter({
    required this.items,
    required this.colors,
    required this.rotation,
  });

  final List<String> items;
  final List<Color> colors;

  /// Current rotation in radians.
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final n = items.length;
    if (n == 0) return;
    final sweep = 2 * pi / n;

    for (var i = 0; i < n; i++) {
      final paint = Paint()..color = colors[i % colors.length];
      // Segment i starts at rotation + i*sweep, measured from the top.
      final start = -pi / 2 + rotation + i * sweep;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );
      // White divider line between segments.
      final divider = Paint()
        ..color = Colors.white
        ..strokeWidth = 2;
      canvas.drawLine(
        center,
        center + Offset(cos(start), sin(start)) * radius,
        divider,
      );

      // Label along the segment's middle direction.
      final mid = start + sweep / 2;
      final labelPainter = TextPainter(
        text: TextSpan(
          text: items[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black38, blurRadius: 3)],
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout(maxWidth: radius * 0.72);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(mid);
      // Keep text readable on the left half by flipping it.
      final flip = cos(mid) < 0;
      if (flip) canvas.rotate(pi);
      final dx = flip ? -radius * 0.92 : radius * 0.92 - labelPainter.width;
      labelPainter.paint(canvas, Offset(dx, -labelPainter.height / 2));
      canvas.restore();
    }

    // Outer rim.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = const Color(0xFF17122B),
    );

    // Centre hub.
    canvas.drawCircle(center, radius * 0.18, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius * 0.18,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFF17122B),
    );
    final hubText = TextPainter(
      text: const TextSpan(
        text: 'اختار',
        style: TextStyle(
          color: Color(0xFF17122B),
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    hubText.paint(
      canvas,
      center - Offset(hubText.width / 2, hubText.height / 2),
    );
  }

  @override
  bool shouldRepaint(WheelPainter old) =>
      old.rotation != rotation || old.items != items || old.colors != colors;
}

/// The wheel plus its top pointer.
class DecisionWheel extends StatelessWidget {
  const DecisionWheel({
    super.key,
    required this.items,
    required this.colors,
    required this.rotation,
    this.size = 320,
  });

  final List<String> items;
  final List<Color> colors;
  final double rotation;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size + 18,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 16,
            child: CustomPaint(
              size: Size(size, size),
              painter: WheelPainter(
                items: items,
                colors: colors,
                rotation: rotation,
              ),
            ),
          ),
          // Pointer triangle pointing down at the winning segment.
          CustomPaint(size: const Size(30, 26), painter: _PointerPainter()),
        ],
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF17122B));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
