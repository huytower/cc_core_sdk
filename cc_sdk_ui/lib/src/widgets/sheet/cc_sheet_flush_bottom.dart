import 'package:flutter/widgets.dart';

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
