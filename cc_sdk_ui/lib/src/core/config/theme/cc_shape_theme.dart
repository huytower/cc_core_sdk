import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../tokens/cc_circular_params.dart';

/// The corner radii of the design system, set once in the app's theme so a
/// visual style (soft, sharp, playful) can change them all at once.
///
/// Values are logical pixels before scaling: [CcBorderRadius] and the
/// `context.br*` getters pass them through `respDim`. Without the extension
/// the theme gets [CcShapeTheme.standard], the radii the SDK always used.
///
/// ```dart
/// ThemeData(extensions: [CcShapeTheme.standard.copyWith(radiusLg: 24)])
/// ```
@immutable
class CcShapeTheme extends ThemeExtension<CcShapeTheme> {
  const CcShapeTheme({
    this.radiusXs = CcCircularParams.RADIUS_XS,
    this.radiusSm = CcCircularParams.RADIUS_SM,
    this.radiusMd = CcCircularParams.RADIUS_MD,
    this.radiusLg = CcCircularParams.RADIUS_LG,
    this.radiusXl = CcCircularParams.RADIUS_XL,
    this.radiusXxl = CcCircularParams.RADIUS_XXL,
    this.cardRadius = CcCircularParams.CARD,
  });

  /// The radii the SDK used before shapes were themable.
  static const CcShapeTheme standard = CcShapeTheme();

  /// Chips, tiny indicators.
  final double radiusXs;

  /// Buttons, inputs, tile accents.
  final double radiusSm;

  /// Medium tiles, secondary cards.
  final double radiusMd;

  /// Containers, dialogs, sheets.
  final double radiusLg;

  /// Hero banners, pills, large surfaces.
  final double radiusXl;

  /// Fully rounded large surfaces.
  final double radiusXxl;

  /// The corner of a `CcCard` (not scaled).
  final double cardRadius;

  /// The theme's shape, or [standard] when the app registers none.
  static CcShapeTheme of(BuildContext context) =>
      Theme.of(context).extension<CcShapeTheme>() ?? standard;

  @override
  CcShapeTheme copyWith({
    double? radiusXs,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? radiusXxl,
    double? cardRadius,
  }) => CcShapeTheme(
    radiusXs: radiusXs ?? this.radiusXs,
    radiusSm: radiusSm ?? this.radiusSm,
    radiusMd: radiusMd ?? this.radiusMd,
    radiusLg: radiusLg ?? this.radiusLg,
    radiusXl: radiusXl ?? this.radiusXl,
    radiusXxl: radiusXxl ?? this.radiusXxl,
    cardRadius: cardRadius ?? this.cardRadius,
  );

  @override
  CcShapeTheme lerp(CcShapeTheme? other, double t) {
    if (other == null) return this;
    double mix(double a, double b) => lerpDouble(a, b, t)!;
    return CcShapeTheme(
      radiusXs: mix(radiusXs, other.radiusXs),
      radiusSm: mix(radiusSm, other.radiusSm),
      radiusMd: mix(radiusMd, other.radiusMd),
      radiusLg: mix(radiusLg, other.radiusLg),
      radiusXl: mix(radiusXl, other.radiusXl),
      radiusXxl: mix(radiusXxl, other.radiusXxl),
      cardRadius: mix(cardRadius, other.cardRadius),
    );
  }
}
