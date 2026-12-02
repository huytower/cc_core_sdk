import 'package:flutter/widgets.dart';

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
  const CcSideSafeArea({super.key, required this.child});

  final Widget child;

  /// The left and right insets alone, for padding worked out by hand.
  static EdgeInsets insetsOf(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return EdgeInsets.only(left: padding.left, right: padding.right);
  }

  @override
  Widget build(BuildContext context) =>
      SafeArea(top: false, bottom: false, child: child);
}
