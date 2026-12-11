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
    this.rimWidth = 1,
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
  static const List<double> _lightFill = [0.66, 0.58];

  /// The rim: bright, nearly gone, bright again.
  static const List<double> _darkRim = [0.95, 0.16, 0.60];
  static const List<double> _lightRim = [0.9, 0.55, 0.8];

  /// A hairline right outside a dark panel.
  static const Color _darkRing = Color(0x0FFFFFFF);

  /// A uniform hairline just inside the edge, all the way round: it keeps a
  /// light panel apart from a white page where the lit rim fades out.
  static const Color _lightEdge = Color(0xB8FFFFFF);
  static const Color _darkEdge = Color(0x1FFFFFFF);

  /// Light panels float on two shadows: a wide ambient one for lift and a
  /// tight contact one that keeps the foot of the pill crisp.
  static const List<BoxShadow> _lightShadows = [
    BoxShadow(color: Color(0x1A0F172A), offset: Offset(0, 8), blurRadius: 24),
    BoxShadow(
      color: Color(0x120F172A),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: -1,
    ),
  ];

  List<Color> _shades(List<double> alphas) => [
    for (final alpha in alphas)
      CcBaseColors.white100.withValues(
        alpha: (alpha * density).clamp(0.0, 1.0),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final hasDark = context.hasDarkMode;
    final fill = _shades(hasDark ? _darkFill : _lightFill);
    final rim = _shades(hasDark ? _darkRim : _lightRim);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: hasDark
            ? [
                const BoxShadow(color: _darkRing, spreadRadius: 1),
                ...context.raisedShadow,
              ]
            : _lightShadows,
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
                edgeColor: hasDark ? _darkEdge : _lightEdge,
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
    required this.edgeColor,
    required this.width,
  });

  final BorderRadius borderRadius;
  final List<Color> colors;
  final Color edgeColor;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final edge = borderRadius.toRRect(rect).deflate(width / 2);
    canvas.drawRRect(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = edgeColor,
    );
    canvas.drawRRect(
      edge,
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
      old.edgeColor != edgeColor ||
      !listEquals(old.colors, colors);
}
