import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';

/// A small voucher-shaped label for a short title: scalloped left and right
/// edges, cut corners, two dashed perforation lines (a narrow strip at the
/// start, a wider stub at the end) with a notch at both ends of each, and a
/// soft shadow. It mirrors in right-to-left layouts.
///
/// It sizes itself to [child]; the number of scallops follows the height. A
/// [Text] child gets a bold, single-line label style in [foregroundColor].
///
/// ```dart
/// const CcTicketLabel(child: Text('Details'));
/// CcTicketLabel(
///   backgroundColor: context.ccColorScheme.primary,
///   child: const Text('Details'),
/// );
/// ```
class CcTicketLabel extends StatelessWidget {
  const CcTicketLabel({
    super.key,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.hasShadow = true,
  });

  final Widget child;

  /// Defaults to an off-white grey derived from the theme's surface. A
  /// translucent color is blended over that surface, so the label stays opaque
  /// and its shadow does not show through.
  final Color? backgroundColor;

  /// Text, icon and perforation color. Defaults to the theme color that reads
  /// best on the background.
  final Color? foregroundColor;

  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final scheme = context.ccColorScheme;
    final background = Color.alphaBlend(
      backgroundColor ?? scheme.onSurface.withValues(alpha: 0.1),
      scheme.surface,
    );
    final foreground = foregroundColor ?? _readableOn(background, scheme);
    final shape = _TicketBorder(
      notchRadius: context.respDim(2.4),
      startInset: context.respDim(10),
      endInset: context.respDim(26),
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: shape,
        shadows: hasShadow
            ? [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.13),
                  blurRadius: context.respDim(3),
                  offset: Offset(0, context.respDim(1.5)),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _TicketLinesPainter(
          shape: shape,
          color: foreground.withValues(alpha: 0.28),
          textDirection: Directionality.of(context),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.respDim(32)),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: shape.startInset,
              end: shape.endInset,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.respPadding(CcPaddingParams.SPACE_SM),
                  vertical: context.respPadding(CcPaddingParams.SPACE_XS),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: DefaultTextStyle.merge(
                    style: context.ccTextTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: CcTypographyParams.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The theme's onSurface when [background] is as light or dark as the
  /// surface, otherwise plain white or black ink.
  Color _readableOn(Color background, ColorScheme scheme) {
    final brightness = ThemeData.estimateBrightnessForColor(background);
    if (brightness == ThemeData.estimateBrightnessForColor(scheme.surface)) {
      return scheme.onSurface;
    }
    return brightness == Brightness.dark
        ? CcBaseColors.white100
        : CcBaseColors.neutral90;
  }
}

/// The ticket outline: a rectangle with half circles bitten out of the sides,
/// the corners, and the top and bottom ends of both perforation lines.
class _TicketBorder extends ShapeBorder {
  const _TicketBorder({
    required this.notchRadius,
    required this.startInset,
    required this.endInset,
  });

  final double notchRadius;

  /// Distance of the perforation lines from the start and end edges.
  final double startInset;
  final double endInset;

  /// Distance between two side scallops, in notch radii.
  static const double _pitchInRadii = 2.9;

  List<double> perforationsIn(Rect rect, TextDirection? textDirection) {
    return textDirection == TextDirection.rtl
        ? [rect.left + endInset, rect.right - startInset]
        : [rect.left + startInset, rect.right - endInset];
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final segments = (rect.height / (notchRadius * _pitchInRadii))
        .round()
        .clamp(2, 1000);
    final pitch = rect.height / segments;
    final centers = <Offset>[
      // Index 0 and `segments` are the corners.
      for (var i = 0; i <= segments; i++) ...[
        Offset(rect.left, rect.top + i * pitch),
        Offset(rect.right, rect.top + i * pitch),
      ],
      for (final x in perforationsIn(rect, textDirection)) ...[
        Offset(x, rect.top),
        Offset(x, rect.bottom),
      ],
    ];
    final notches = Path();
    for (final center in centers) {
      notches.addOval(Rect.fromCircle(center: center, radius: notchRadius));
    }
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      notches,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => _TicketBorder(
    notchRadius: notchRadius * t,
    startInset: startInset * t,
    endInset: endInset * t,
  );

  @override
  bool operator ==(Object other) =>
      other is _TicketBorder &&
      other.notchRadius == notchRadius &&
      other.startInset == startInset &&
      other.endInset == endInset;

  @override
  int get hashCode => Object.hash(notchRadius, startInset, endInset);
}

/// A hairline along the outline, which keeps the bites visible on a page as
/// light as the label, and the two dashed lines running between the notches.
class _TicketLinesPainter extends CustomPainter {
  const _TicketLinesPainter({
    required this.shape,
    required this.color,
    required this.textDirection,
  });

  final _TicketBorder shape;
  final Color color;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = shape.notchRadius;
    final dash = radius * 1.2;
    final gap = radius * 0.8;
    final paint = Paint()
      ..color = color
      ..strokeWidth = radius * 0.4;
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = color.withValues(alpha: color.a * 0.5)
      ..strokeWidth = radius * 0.25;
    final rect = Offset.zero & size;
    canvas.drawPath(
      shape.getOuterPath(rect, textDirection: textDirection),
      outline,
    );
    final end = size.height - radius - gap;
    for (final x in shape.perforationsIn(rect, textDirection)) {
      for (var y = radius + gap; y < end; y += dash + gap) {
        final bottom = (y + dash).clamp(y, end);
        canvas.drawLine(Offset(x, y), Offset(x, bottom), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_TicketLinesPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.textDirection != textDirection;
}
