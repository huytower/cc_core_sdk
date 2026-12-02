import 'package:flutter/widgets.dart';

import 'cc_max_width.dart';

/// "Capped content, bleeding carousels" for a full-width area (a page body
/// beside the navigation rail, a large tablet, the web).
///
/// Measures the width it is given and provides the horizontal inset that
/// centres [maxWidth]-wide content in it — 0 whenever the area is not wider
/// than [maxWidth] (phones, portrait tablets), so those layouts are unchanged.
/// Descendants then:
///
/// - wrap capped parts (form cards, labels, buttons) in [CcContentPadding];
/// - give horizontal carousels a start padding of `base + CcContentInset.of`
///   and an end padding of just `base`, so they start aligned with the content
///   but scroll out to the trailing edge of the screen instead of being cut at
///   the content edge.
class CcContentInset extends StatelessWidget {
  const CcContentInset({
    super.key,
    required this.child,
    this.maxWidth = CcMaxWidth.contentWidth,
    this.endExtra,
  });

  final Widget child;
  final double maxWidth;

  /// Extra room kept clear on the trailing side only, for [CcContentPadding]
  /// children — a flip phone cover's status column (see
  /// [CcSideSafeArea.coverEndInsetOf]). Carousels ignore it and scroll under
  /// that column to the screen edge. Null keeps the enclosing area's value
  /// (0 outside one), so other windows are unchanged.
  final double? endExtra;

  /// The inset on each side for widgets inside this area; 0 outside one, and
  /// 0 inside a [CcContentPadding] (already applied there).
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CcContentInsetScope>()
          ?.inset ??
      0;

  /// The trailing [endExtra] for widgets inside this area; 0 outside one.
  static double endExtraOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_CcContentInsetScope>()
          ?.endExtra ??
      0;

  /// Like [endExtraOf], without registering a dependency.
  static double endExtraRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_CcContentInsetScope>()?.endExtra ??
      0;

  /// Like [of], without registering a dependency — for callbacks outside
  /// `build` (e.g. scroll-to-item logic).
  static double read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_CcContentInsetScope>()?.inset ?? 0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => _CcContentInsetScope(
        inset: constraints.hasBoundedWidth
            ? CcMaxWidth.insetFor(constraints.maxWidth, maxWidth: maxWidth)
            : 0,
        endExtra: endExtra ?? CcContentInset.endExtraOf(context),
        child: child,
      ),
    );
  }
}

/// Pads [child] by the [CcContentInset] on both sides, capping it at the
/// content width, and resets the inset to 0 for everything inside — a
/// carousel within a capped card scrolls inside the card, as usual.
///
/// Always keeps the same widget shape (a 0 inset just pads by 0), so state
/// below survives the window crossing the content width.
class CcContentPadding extends StatelessWidget {
  const CcContentPadding({
    super.key,
    required this.child,
    this.bleedEnd = false,
  });

  final Widget child;

  /// Leaves the trailing [CcContentInset.endExtraOf] unpadded and keeps it in
  /// scope for [child], so a container (a form card) can run to the screen
  /// edge on a flip phone cover while its text and controls opt back in with a
  /// plain [CcContentPadding]. No effect where that extra is 0.
  final bool bleedEnd;

  @override
  Widget build(BuildContext context) {
    final endExtra = CcContentInset.endExtraOf(context);
    return Padding(
      padding: EdgeInsets.only(
        left: CcContentInset.of(context),
        right: CcContentInset.of(context) + (bleedEnd ? 0 : endExtra),
      ),
      child: _CcContentInsetScope(
        inset: 0,
        endExtra: bleedEnd ? endExtra : 0,
        child: child,
      ),
    );
  }
}

class _CcContentInsetScope extends InheritedWidget {
  const _CcContentInsetScope({
    required this.inset,
    required this.endExtra,
    required super.child,
  });

  final double inset;
  final double endExtra;

  @override
  bool updateShouldNotify(_CcContentInsetScope oldWidget) =>
      inset != oldWidget.inset || endExtra != oldWidget.endExtra;
}
