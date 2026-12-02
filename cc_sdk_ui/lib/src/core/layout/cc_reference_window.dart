import 'package:flutter/widgets.dart';

/// A named logical window size (dp) to check an adaptive layout against,
/// usually in widget tests. See [CcReferenceWindows] for the shared set.
///
/// [padding] is what the system keeps for itself inside the window (status
/// bar, home indicator, a cutout): a test sets it as the view padding, so
/// layouts are checked against it too.
///
/// ```dart
/// for (final window in CcReferenceWindows.all) {
///   testWidgets('no overflow on $window', (tester) async { ... });
/// }
/// ```
class CcReferenceWindow {
  const CcReferenceWindow(
    this.name,
    this.size, {
    this.padding = EdgeInsets.zero,
  });

  final String name;
  final Size size;

  /// System insets inside the window, in dp.
  final EdgeInsets padding;

  /// The same window turned a quarter clockwise: the top inset goes right.
  CcReferenceWindow get landscape => CcReferenceWindow(
    '$name landscape',
    Size(size.height, size.width),
    padding: EdgeInsets.fromLTRB(
      padding.bottom,
      padding.left,
      padding.top,
      padding.right,
    ),
  );

  @override
  String toString() => '$name (${size.width.toInt()}x${size.height.toInt()})';
}
