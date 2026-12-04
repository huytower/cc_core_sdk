import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// The surface of every bottom sheet: it floats clear of the screen edges, with
/// a wash of colour and faint dots at the top. Show it on a transparent sheet
/// background, the default of [CcAdaptiveBottomSheet]. It sizes to its [child],
/// which scrolls itself where it may not fit.
///
/// ```dart
/// CcSheetCard(
///   child: Column(
///     mainAxisSize: MainAxisSize.min,
///     children: [CcSheetHeader(title: 'Review'), body],
///   ),
/// )
/// ```
class CcSheetCard extends StatelessWidget {
  const CcSheetCard({
    super.key,
    required this.child,
    this.accent,
    this.hasBottomInset = true,
  });

  final Widget child;

  /// Colour of the wash; [CcSheetTheme.accent] when null.
  final Color? accent;

  /// Keeps clear of the system bar below. False when something else sits
  /// under the card, such as a keypad.
  final bool hasBottomInset;

  static const double _margin = 10;
  static const double _washHeight = 190;
  static const double _dotsHeight = 130;

  @override
  Widget build(BuildContext context) {
    final scheme = context.ccColorScheme;
    final margin = context.respDim(_margin);
    final inset = MediaQuery.paddingOf(context).bottom;
    final radius = Radius.circular(context.respDim(CcCircularParams.RADIUS_XL));
    final flushInset = CcSheetFlushBottom.insetOf(context);
    final hasFlush = flushInset != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        margin,
        margin,
        margin,
        hasFlush
            ? 0
            : hasBottomInset
            ? math.max(margin, inset)
            : margin,
      ),
      child: Material(
        color: scheme.surface,
        // Resting on the screen's bottom edge: square there, no gap below.
        borderRadius: hasFlush
            ? BorderRadius.vertical(top: radius)
            : BorderRadius.all(radius),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            _buildWash(context, accent ?? CcSheetTheme.of(context).accent),
            // The margin already covers the system bar.
            MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: hasFlush && hasBottomInset
                  ? Padding(
                      padding: EdgeInsets.only(bottom: inset),
                      child: child,
                    )
                  : child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWash(BuildContext context, Color color) {
    final scheme = context.ccColorScheme;
    final hasDark = scheme.brightness == Brightness.dark;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: context.respDim(_washHeight),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                CcSheetTheme.washStart(scheme, color),
                CcSheetTheme.washEnd(scheme, color),
                scheme.surface,
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              height: context.respDim(_dotsHeight),
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: CcDotFadePainter(
                    color: color.withValues(alpha: hasDark ? 0.2 : 0.3),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells the [CcSheetCard]s below that their sheet rests on the bottom edge of
/// the screen (a sheet boxed on a flip phone cover or a foldable), so they drop
/// the gap and the round corners there. [bottomInset] is the system bar's
/// height, which the card keeps clear of inside itself instead.
class CcSheetFlushBottom extends InheritedWidget {
  const CcSheetFlushBottom({
    super.key,
    required this.bottomInset,
    required super.child,
  });

  final double bottomInset;

  /// The [bottomInset] of the enclosing sheet; null outside one.
  static double? insetOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CcSheetFlushBottom>()?.bottomInset;

  @override
  bool updateShouldNotify(CcSheetFlushBottom oldWidget) =>
      bottomInset != oldWidget.bottomInset;
}
