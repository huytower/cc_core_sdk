import 'dart:math' as math;

import 'package:flutter/rendering.dart';

/// A grid of small dots that is strongest near the top centre and fades out
/// towards the sides and the bottom.
///
/// ```dart
/// CustomPaint(painter: CcDotFadePainter(color: accent))
/// ```
class CcDotFadePainter extends CustomPainter {
  const CcDotFadePainter({
    required this.color,
    this.spacing = 9,
    this.radius = 1.2,
  });

  /// The colour of a dot where the pattern is strongest.
  final Color color;
  final double spacing;
  final double radius;

  /// How far down the strongest point sits, as a share of the height.
  static const double _focus = 0.2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint();
    final halfWidth = size.width / 2;
    final reach = size.height * (1 - _focus);
    for (var y = spacing / 2; y < size.height; y += spacing) {
      for (var x = spacing / 2; x < size.width; x += spacing) {
        final dx = (x - halfWidth) / halfWidth;
        final dy = (y - size.height * _focus) / reach;
        final strength = 1 - math.sqrt(dx * dx + dy * dy);
        if (strength <= 0) continue;
        paint.color = color.withValues(alpha: color.a * strength);
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(CcDotFadePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.spacing != spacing ||
      oldDelegate.radius != radius;
}
