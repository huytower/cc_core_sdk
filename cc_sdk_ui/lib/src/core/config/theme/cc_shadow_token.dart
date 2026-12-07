import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// One drop-shadow recipe of the design system: how opaque, how soft and how
/// far it falls. Sizes are logical pixels before scaling; the colour comes from
/// the caller (default `onSurface`). Resolve it with
/// `CcSurfaceTheme.of(context).shadow(context, token)`, which applies the
/// theme's `shadowStrength` and the responsive scale.
///
/// ```dart
/// boxShadow: context.softShadow,
/// ```
@immutable
class CcShadowToken {
  const CcShadowToken({
    required this.opacity,
    required this.blur,
    required this.offset,
    this.spread = 0,
  });

  /// Opacity of the shadow colour, 0–1, before `shadowStrength`.
  final double opacity;

  /// Blur radius, before scaling.
  final double blur;

  /// Offset, before scaling.
  final Offset offset;

  /// Spread radius, before scaling; negative pulls the shadow in under the box.
  final double spread;

  CcShadowToken copyWith({
    double? opacity,
    double? blur,
    Offset? offset,
    double? spread,
  }) => CcShadowToken(
    opacity: opacity ?? this.opacity,
    blur: blur ?? this.blur,
    offset: offset ?? this.offset,
    spread: spread ?? this.spread,
  );

  static CcShadowToken lerp(CcShadowToken a, CcShadowToken b, double t) =>
      CcShadowToken(
        opacity: lerpDouble(a.opacity, b.opacity, t)!,
        blur: lerpDouble(a.blur, b.blur, t)!,
        offset: Offset.lerp(a.offset, b.offset, t)!,
        spread: lerpDouble(a.spread, b.spread, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is CcShadowToken &&
      other.opacity == opacity &&
      other.blur == blur &&
      other.offset == offset &&
      other.spread == spread;

  @override
  int get hashCode => Object.hash(opacity, blur, offset, spread);
}
