import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../extensions/common/cc_responsive_extension.dart';
import '../tokens/cc_border_params.dart';
import 'cc_shadow_token.dart';

/// How raised surfaces look: drop shadows and border widths, set once in the
/// app's theme so a visual style (flat, outlined, raised) can change them all
/// at once.
///
/// Every shadow goes through [shadow] (or `context.softShadow` /
/// `raisedShadow` / `glowShadow`), so [shadowStrength] scales them all: 0 is a
/// flat style, above 1 a deeper one. Without the extension the theme gets
/// [CcSurfaceTheme.standard], the values the SDK always used.
///
/// ```dart
/// ThemeData(extensions: [CcSurfaceTheme.standard.copyWith(shadowStrength: 0)])
/// ```
@immutable
class CcSurfaceTheme extends ThemeExtension<CcSurfaceTheme> {
  const CcSurfaceTheme({
    this.shadowStrength = 1,
    this.softShadow = const CcShadowToken(
      opacity: 0.04,
      blur: 10,
      offset: Offset(0, 4),
    ),
    this.raisedShadow = const CcShadowToken(
      opacity: 0.12,
      blur: 12,
      offset: Offset(0, 6),
    ),
    this.glowShadow = const CcShadowToken(
      opacity: 0.25,
      blur: 20,
      offset: Offset(0, 10),
    ),
    this.cardShadowColor,
    this.cardShadowBlur = 3,
    this.cardShadowOffset = const Offset(2, 2),
    this.subtleBorderWidth = CcBorderParams.subtleWidth,
    this.mediumBorderWidth = CcBorderParams.mediumWidth,
    this.strongBorderWidth = CcBorderParams.strongWidth,
  });

  /// The surface treatment the SDK used before it was themable.
  static const CcSurfaceTheme standard = CcSurfaceTheme();

  /// Multiplies the opacity of every shadow: 1 is standard, 0 draws none.
  final double shadowStrength;

  /// Resting cards and list items: a faint, close shadow.
  final CcShadowToken softShadow;

  /// Controls lifted off their track (selected toggle, tab indicator).
  final CcShadowToken raisedShadow;

  /// A coloured halo under hero banners and accent cards.
  final CcShadowToken glowShadow;

  /// The `CcCard` shadow colour; null takes the scheme's `outlineVariant`.
  final Color? cardShadowColor;

  /// The `CcCard` shadow blur radius (not scaled).
  final double cardShadowBlur;

  /// The `CcCard` shadow offset (not scaled).
  final Offset cardShadowOffset;

  /// `context.borderSubtle` width, before scaling.
  final double subtleBorderWidth;

  /// `context.borderMedium` width, before scaling.
  final double mediumBorderWidth;

  /// `context.borderStrong` width, before scaling.
  final double strongBorderWidth;

  /// Whether shadows are drawn at all.
  bool get hasShadows => shadowStrength > 0;

  /// The theme's surface treatment, or [standard] when the app registers none.
  static CcSurfaceTheme of(BuildContext context) =>
      Theme.of(context).extension<CcSurfaceTheme>() ?? standard;

  /// [token] as a scaled shadow in [color] (default `onSurface`), with
  /// [shadowStrength] applied; empty when shadows are off.
  List<BoxShadow> shadow(
    BuildContext context,
    CcShadowToken token, {
    Color? color,
  }) {
    final strength = (token.opacity * shadowStrength).clamp(0.0, 1.0);
    if (strength == 0) return const [];
    final base = color ?? Theme.of(context).colorScheme.onSurface;
    return [
      BoxShadow(
        color: base.withValues(alpha: base.a * strength),
        blurRadius: context.respDim(token.blur),
        spreadRadius: context.respDim(token.spread),
        offset: Offset(
          context.respDim(token.offset.dx),
          context.respDim(token.offset.dy),
        ),
      ),
    ];
  }

  @override
  CcSurfaceTheme copyWith({
    double? shadowStrength,
    CcShadowToken? softShadow,
    CcShadowToken? raisedShadow,
    CcShadowToken? glowShadow,
    Color? cardShadowColor,
    double? cardShadowBlur,
    Offset? cardShadowOffset,
    double? subtleBorderWidth,
    double? mediumBorderWidth,
    double? strongBorderWidth,
  }) => CcSurfaceTheme(
    shadowStrength: shadowStrength ?? this.shadowStrength,
    softShadow: softShadow ?? this.softShadow,
    raisedShadow: raisedShadow ?? this.raisedShadow,
    glowShadow: glowShadow ?? this.glowShadow,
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
      shadowStrength: mix(shadowStrength, other.shadowStrength),
      softShadow: CcShadowToken.lerp(softShadow, other.softShadow, t),
      raisedShadow: CcShadowToken.lerp(raisedShadow, other.raisedShadow, t),
      glowShadow: CcShadowToken.lerp(glowShadow, other.glowShadow, t),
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
