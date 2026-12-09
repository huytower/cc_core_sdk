import 'package:flutter/widgets.dart';

import 'cc_content_inset.dart';

/// Keeps [child] clear of the window's side insets: the cutout and status
/// column on the side of a flip phone's cover screen, a notch in landscape,
/// a system bar docked to the side.
///
/// Full-bleed backgrounds and headers may run under those insets; the text and
/// controls in front of them must not. Pages that turn off their own safe area
/// (`useSafeArea: false`, to draw behind the status bar) wrap their foreground
/// in it.
///
/// ```dart
/// Stack(children: [background, CcSideSafeArea(child: foreground)])
/// ```
class CcSideSafeArea extends StatelessWidget {
  const CcSideSafeArea({
    super.key,
    required this.child,
    this.bleedCoverEnd = false,
    this.padVertical = false,
    this.hasBottomPadding = true,
  });

  final Widget child;

  /// On a flip phone cover only, leaves the trailing inset unpadded so
  /// carousels can scroll under the status column to the screen edge instead
  /// of being cut at it. It provides that inset as [CcContentInset.endExtraOf],
  /// so text and controls wrapped in [CcContentPadding] stay clear of it.
  /// Other windows are padded as before.
  final bool bleedCoverEnd;

  /// Also pads the top and bottom, like a plain `SafeArea`.
  final bool padVertical;

  /// With [padVertical], false leaves the bottom unpadded: a page that runs
  /// under a floating bar (the glass navigation bar) draws to the window's
  /// bottom edge and adds the inset to its own scroll padding, so the bar
  /// floats over content instead of over a blank band.
  final bool hasBottomPadding;

  /// The trailing inset of a flip phone's cover screen: an inset on the right
  /// only (a notch in landscape also pads the left). 0 on every other window.
  static double coverEndInsetOf(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return padding.left == 0 && padding.right > 0 ? padding.right : 0;
  }

  /// The left and right insets alone, for padding worked out by hand.
  static EdgeInsets insetsOf(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return EdgeInsets.only(left: padding.left, right: padding.right);
  }

  @override
  Widget build(BuildContext context) {
    final coverEnd = bleedCoverEnd ? coverEndInsetOf(context) : 0.0;
    return SafeArea(
      top: padVertical,
      bottom: padVertical && hasBottomPadding,
      right: coverEnd == 0,
      child: coverEnd == 0
          ? child
          : CcContentInset(endExtra: coverEnd, child: child),
    );
  }
}
