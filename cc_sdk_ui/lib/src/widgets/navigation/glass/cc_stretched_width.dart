import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Sizes its child to [factor] times the width the child needs, never more
/// than the parent allows, so a [Row] with `spaceEvenly` spreads the extra
/// room evenly between its items.
///
/// Internal: used by [CcGlassNavigationBar].
class CcStretchedWidth extends SingleChildRenderObjectWidget {
  const CcStretchedWidth({super.key, required this.factor, super.child});

  final double factor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStretchedWidth(factor);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderStretchedWidth renderObject,
  ) => renderObject.factor = factor;
}

class _RenderStretchedWidth extends RenderProxyBox {
  _RenderStretchedWidth(this._factor);

  double _factor;

  set factor(double value) {
    if (value == _factor) return;
    _factor = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    if (_factor <= 1) {
      child.layout(constraints.loosen(), parentUsesSize: true);
      size = constraints.constrain(child.size);
      return;
    }
    final natural = child.getMaxIntrinsicWidth(double.infinity);
    final width = (natural * _factor).clamp(
      constraints.minWidth,
      constraints.hasBoundedWidth ? constraints.maxWidth : double.infinity,
    );
    child.layout(
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: constraints.maxHeight,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(child.size);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height) ?? 0) * _factor;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) * _factor;
}
