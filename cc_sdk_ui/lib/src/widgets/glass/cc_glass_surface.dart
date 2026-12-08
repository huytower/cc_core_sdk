import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/config/tokens/cc_base_colors.dart';
import '../../core/extensions/cc_context_extension.dart';

/// A frosted panel: the content behind it blurred, a soft gradient fill over
/// that, a lit rim along its edge and a shadow under it.
///
/// It takes the size of its [child], so a bar that grows and shrinks keeps the
/// glass with it. The rim is brightest at the top-left and lights up again at
/// the bottom-right, the way a real glass edge catches the light.
///
/// [density] scales the fill: 1 is a wide panel, and a small puck wants a
/// little more (≈1.15) to read as the same material.
///
/// ```dart
/// CcGlassSurface(
///   borderRadius: BorderRadius.circular(32),
///   child: Row(mainAxisSize: MainAxisSize.min, children: items),
/// )
/// ```
class CcGlassSurface extends StatelessWidget {
  const CcGlassSurface({
    super.key,
    required this.child,
    required this.borderRadius,
    this.density = 1,
    this.blurSigma = 12,
    this.rimWidth = 1.4,
  });

  final Widget child;
  final BorderRadius borderRadius;

  /// Scales the fill's opacity; see the class doc.
  final double density;

  /// Blur applied to everything painted behind the panel.
  final double blurSigma;

  final double rimWidth;

  /// The fill of a panel on a dark background, lightest first.
  static const List<double> _darkFill = [0.26, 0.10];

  /// The fill of a panel on a light background.
  static const List<double> _lightFill = [0.80, 0.58];

  /// The rim: bright, nearly gone, bright again.
  static const List<double> _darkRim = [0.95, 0.16, 0.60];
  static const List<double> _lightRim = [1.0, 0.30, 0.90];

  /// A hairline right outside the panel. The lit rim is white, which says
  /// nothing on a white page, so this draws the panel's outline there.
  static const Color _lightRing = Color(0x14101828);
  static const Color _darkRing = Color(0x0FFFFFFF);

  List<Color> _shades(List<double> alphas) => [
    for (final alpha in alphas)
      CcBaseColors.white100.withValues(alpha: (alpha * density).clamp(0.0, 1.0)),
  ];

  @override
  Widget build(BuildContext context) {
    final hasDark = context.hasDarkMode;
    final fill = _shades(hasDark ? _darkFill : _lightFill);
    final rim = _shades(hasDark ? _darkRim : _lightRim);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: hasDark ? _darkRing : _lightRing,
            spreadRadius: 1,
          ),
          ...context.raisedShadow,
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: fill,
              ),
            ),
            child: CustomPaint(
              foregroundPainter: _CcGlassRimPainter(
                borderRadius: borderRadius,
                colors: rim,
                width: rimWidth,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Strokes the panel's edge with a gradient, so the rim catches the light on
/// one side and fades on the other.
class _CcGlassRimPainter extends CustomPainter {
  const _CcGlassRimPainter({
    required this.borderRadius,
    required this.colors,
    required this.width,
  });

  final BorderRadius borderRadius;
  final List<Color> colors;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      borderRadius.toRRect(rect).deflate(width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: const [0, 0.46, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_CcGlassRimPainter old) =>
      old.borderRadius != borderRadius ||
      old.width != width ||
      !listEquals(old.colors, colors);
}
