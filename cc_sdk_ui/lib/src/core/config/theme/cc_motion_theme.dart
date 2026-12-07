import 'package:flutter/material.dart';

/// The animation timings of the design system, set once in the app's theme so
/// a visual style (calm, lively) can change them all at once.
///
/// Without the extension the theme gets [CcMotionTheme.standard], the timings
/// the SDK always used.
///
/// ```dart
/// ThemeData(extensions: [CcMotionTheme.standard.copyWith(curve: Curves.easeOutBack)])
/// ```
@immutable
class CcMotionTheme extends ThemeExtension<CcMotionTheme> {
  const CcMotionTheme({
    this.short = const Duration(milliseconds: 150),
    this.medium = const Duration(milliseconds: 220),
    this.long = const Duration(milliseconds: 500),
    this.curve = Curves.easeOutCubic,
  });

  /// The timings the SDK used before motion was themable.
  static const CcMotionTheme standard = CcMotionTheme();

  /// A selection or state change of a small control (tile, chip, date cell).
  final Duration short;

  /// A section that expands or collapses.
  final Duration medium;

  /// Content fading in or out.
  final Duration long;

  /// The easing of expanding and collapsing sections.
  final Curve curve;

  /// The theme's motion, or [standard] when the app registers none.
  static CcMotionTheme of(BuildContext context) =>
      Theme.of(context).extension<CcMotionTheme>() ?? standard;

  @override
  CcMotionTheme copyWith({
    Duration? short,
    Duration? medium,
    Duration? long,
    Curve? curve,
  }) => CcMotionTheme(
    short: short ?? this.short,
    medium: medium ?? this.medium,
    long: long ?? this.long,
    curve: curve ?? this.curve,
  );

  /// Timings and curves do not blend: the new style takes over halfway.
  @override
  CcMotionTheme lerp(CcMotionTheme? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
