import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../tokens/cc_border_params.dart';

/// How raised surfaces look: the card drop shadow and the border widths,
/// set once in the app's theme so a visual style (flat, outlined, raised) can
/// change them all at once.
///
/// Without the extension the theme gets [CcSurfaceTheme.standard], the values
/// the SDK always used.
///
/// ```dart
/// ThemeData(extensions: [CcSurfaceTheme.standard.copyWith(hasCardShadow: false)])
/// ```
@immutable
class CcSurfaceTheme extends ThemeExtension<CcSurfaceTheme> {
  const CcSurfaceTheme({
    this.hasCardShadow = true,
    this.cardShadowColor,
    this.cardShadowBlur = 3,
    this.cardShadowOffset = const Offset(2, 2),
    this.subtleBorderWidth = CcBorderParams.subtleWidth,
    this.mediumBorderWidth = CcBorderParams.mediumWidth,
    this.strongBorderWidth = CcBorderParams.strongWidth,
  });

  /// The surface treatment the SDK used before it was themable.
  static const CcSurfaceTheme standard = CcSurfaceTheme();

  /// Whether cards that ask for a shadow draw one. False gives a flat style.
  final bool hasCardShadow;

  /// The card shadow colour; null takes the scheme's `outlineVariant`.
  final Color? cardShadowColor;

  /// The card shadow blur radius.
  final double cardShadowBlur;

  /// The card shadow offset.
  final Offset cardShadowOffset;

  /// `context.borderSubtle` width, before scaling.
  final double subtleBorderWidth;

  /// `context.borderMedium` width, before scaling.
  final double mediumBorderWidth;

  /// `context.borderStrong` width, before scaling.
  final double strongBorderWidth;

  /// The theme's surface treatment, or [standard] when the app registers none.
  static CcSurfaceTheme of(BuildContext context) =>
      Theme.of(context).extension<CcSurfaceTheme>() ?? standard;

  @override
  CcSurfaceTheme copyWith({
    bool? hasCardShadow,
    Color? cardShadowColor,
    double? cardShadowBlur,
    Offset? cardShadowOffset,
    double? subtleBorderWidth,
    double? mediumBorderWidth,
    double? strongBorderWidth,
  }) => CcSurfaceTheme(
    hasCardShadow: hasCardShadow ?? this.hasCardShadow,
    cardShadowColor: cardShadowColor ?? this.cardShadowColor,
    cardShadowBlur: cardShadowBlur ?? this.cardShadowBlur,
    cardShadowOffset: cardShadowOffset ?? this.cardShadowOffset,
    subtleBorderWidth: subtleBorderWidth ?? this.subtleBorderWidth,
    mediumBorderWidth: mediumBorderWidth ?? this.mediumBorderWidth,
    strongBorderWidth: strongBorderWidth ?? this.strongBorderWidth,
  );

  @override
  CcSurfaceTheme lerp(CcSurfaceTheme? other, double t) {
    if (other == null) return this;
    double mix(double a, double b) => lerpDouble(a, b, t)!;
    return CcSurfaceTheme(
      hasCardShadow: t < 0.5 ? hasCardShadow : other.hasCardShadow,
      cardShadowColor: Color.lerp(cardShadowColor, other.cardShadowColor, t),
      cardShadowBlur: mix(cardShadowBlur, other.cardShadowBlur),
      cardShadowOffset: Offset.lerp(
        cardShadowOffset,
        other.cardShadowOffset,
        t,
      )!,
      subtleBorderWidth: mix(subtleBorderWidth, other.subtleBorderWidth),
      mediumBorderWidth: mix(mediumBorderWidth, other.mediumBorderWidth),
      strongBorderWidth: mix(strongBorderWidth, other.strongBorderWidth),
    );
  }
}
