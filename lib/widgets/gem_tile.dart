import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/gem_type.dart';

class GemTile extends StatelessWidget {
  final GemType gem;
  final bool isSelected;
  final bool isEvenCell;
  final VoidCallback onTap;

  const GemTile({
    super.key,
    required this.gem,
    required this.isSelected,
    required this.onTap,
    this.isEvenCell = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color cellBg = isSelected
        ? const Color(0x99FFF59D)
        : (isEvenCell ? const Color(0x66305680) : const Color(0x66203E60));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(1.2),
        decoration: BoxDecoration(
          color: cellBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFFEB3B)
                : const Color(0x3390CAF9),
            width: isSelected ? 2.5 : 0.8,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: AnimatedScale(
            scale: isSelected ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 140),
            child: CustomPaint(
              painter: _CandyPainter(gem),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _CandyPainter extends CustomPainter {
  final GemType gem;

  _CandyPainter(this.gem);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    final double cx = size.width / 2;
    final double cy = size.height / 2;

    switch (gem) {
      case GemType.ruby:
        _drawRedBean(canvas, cx, cy, s);
      case GemType.sapphire:
        _drawBlueSphere(canvas, cx, cy, s);
      case GemType.emerald:
        _drawGreenCushion(canvas, cx, cy, s);
      case GemType.amber:
        _drawYellowDrop(canvas, cx, cy, s);
      case GemType.amethyst:
        _drawPurpleFlower(canvas, cx, cy, s);
    }
  }

  void _drawRedBean(Canvas canvas, double cx, double cy, double s) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(-0.45);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.44,
      height: s * 0.78,
    );
    final shadowRect = rect.shift(const Offset(1.5, 2.5));
    final shadowPaint = Paint()..color = const Color(0x4D000000);
    canvas.drawRRect(
      RRect.fromRectAndRadius(shadowRect, Radius.circular(s * 0.22)),
      shadowPaint,
    );

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF6E6E), Color(0xFFE51C23), Color(0xFF9C0006)],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(s * 0.22)),
      paint,
    );

    final shinePaint = Paint()..color = const Color(0xB3FFFFFF);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-s * 0.06, -s * 0.14),
        width: s * 0.11,
        height: s * 0.28,
      ),
      shinePaint,
    );
    canvas.restore();
  }

  void _drawBlueSphere(Canvas canvas, double cx, double cy, double s) {
    final double r = s * 0.38;
    canvas.drawCircle(
      Offset(cx + 1.5, cy + 2.5),
      r,
      Paint()..color = const Color(0x4D000000),
    );

    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    final paint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.35),
        radius: 0.95,
        colors: [Color(0xFF81D4FA), Color(0xFF039BE5), Color(0xFF01579B)],
      ).createShader(rect);
    canvas.drawCircle(Offset(cx, cy), r, paint);

    // Ortadaki seker seridi
    final bandPaint = Paint()..color = const Color(0x5501487D);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: r * 1.92,
          height: r * 0.26,
        ),
        Radius.circular(r * 0.13),
      ),
      bandPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - r * 0.34, cy - r * 0.36),
        width: r * 0.48,
        height: r * 0.28,
      ),
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  void _drawGreenCushion(Canvas canvas, double cx, double cy, double s) {
    final rect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: s * 0.72,
      height: s * 0.72,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.shift(const Offset(1.5, 2.5)),
        Radius.circular(s * 0.16),
      ),
      Paint()..color = const Color(0x4D000000),
    );

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF81E05A), Color(0xFF38B426), Color(0xFF156E11)],
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(s * 0.16)),
      paint,
    );

    final innerRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: s * 0.48,
      height: s * 0.48,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, Radius.circular(s * 0.10)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0x88DCEDC8),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.14, cy - s * 0.16),
        width: s * 0.22,
        height: s * 0.11,
      ),
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  void _drawYellowDrop(Canvas canvas, double cx, double cy, double s) {
    Path buildDrop(double ox, double oy) {
      return Path()
        ..moveTo(cx + ox, cy - s * 0.38 + oy)
        ..cubicTo(
          cx + s * 0.36 + ox,
          cy + s * 0.05 + oy,
          cx + s * 0.36 + ox,
          cy + s * 0.38 + oy,
          cx + ox,
          cy + s * 0.38 + oy,
        )
        ..cubicTo(
          cx - s * 0.36 + ox,
          cy + s * 0.38 + oy,
          cx - s * 0.36 + ox,
          cy + s * 0.05 + oy,
          cx + ox,
          cy - s * 0.38 + oy,
        )
        ..close();
    }

    canvas.drawPath(
      buildDrop(1.5, 2.5),
      Paint()..color = const Color(0x4D000000),
    );

    final bounds = Rect.fromCenter(
      center: Offset(cx, cy),
      width: s * 0.72,
      height: s * 0.76,
    );
    final paint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.2),
        radius: 0.9,
        colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFEF6C00)],
      ).createShader(bounds);
    canvas.drawPath(buildDrop(0, 0), paint);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.08, cy + s * 0.02),
        width: s * 0.14,
        height: s * 0.22,
      ),
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  void _drawPurpleFlower(Canvas canvas, double cx, double cy, double s) {
    final shadowPaint = Paint()..color = const Color(0x4D000000);
    for (int i = 0; i < 6; i++) {
      final double angle = i * math.pi / 3;
      final double px = cx + math.cos(angle) * (s * 0.20) + 1.5;
      final double py = cy + math.sin(angle) * (s * 0.20) + 2.5;
      canvas.drawCircle(Offset(px, py), s * 0.18, shadowPaint);
    }

    final bounds = Rect.fromCenter(
      center: Offset(cx, cy),
      width: s * 0.80,
      height: s * 0.80,
    );
    final paint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.3),
        radius: 0.9,
        colors: [Color(0xFFEA80FC), Color(0xFFAA00FF), Color(0xFF4A148C)],
      ).createShader(bounds);

    for (int i = 0; i < 6; i++) {
      final double angle = i * math.pi / 3;
      final double px = cx + math.cos(angle) * (s * 0.20);
      final double py = cy + math.sin(angle) * (s * 0.20);
      canvas.drawCircle(Offset(px, py), s * 0.18, paint);
    }
    canvas.drawCircle(Offset(cx, cy), s * 0.22, paint);

    canvas.drawCircle(
      Offset(cx - s * 0.08, cy - s * 0.10),
      s * 0.08,
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant _CandyPainter oldDelegate) {
    return oldDelegate.gem != gem;
  }
}