import 'package:flutter/material.dart';

/// The highlight colours of bottom sheets, set once in the app's theme. Without
/// it sheets take the theme's primary colour.
///
/// ```dart
/// ThemeData(extensions: [CcSheetTheme(accent: warm, highlightText: deepWarm)])
/// ```
@immutable
class CcSheetTheme extends ThemeExtension<CcSheetTheme> {
  const CcSheetTheme({required this.accent, required this.highlightText});

  /// Tints a sheet's wash, its dots and its icon.
  final Color accent;

  /// Text picked out on the wash, such as the selected choice of a wheel.
  final Color highlightText;

  static CcSheetTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<CcSheetTheme>() ??
        CcSheetTheme(
          accent: theme.colorScheme.primary,
          highlightText: theme.colorScheme.primary,
        );
  }

  /// The strong end of a wash of [color], at the top of a sheet.
  static Color washStart(ColorScheme scheme, Color color) =>
      _blend(scheme, color, light: 0.28, dark: 0.22);

  /// The faint end of that wash.
  static Color washEnd(ColorScheme scheme, Color color) =>
      _blend(scheme, color, light: 0.12, dark: 0.10);

  static Color _blend(
    ColorScheme scheme,
    Color color, {
    required double light,
    required double dark,
  }) => Color.alphaBlend(
    color.withValues(
      alpha: scheme.brightness == Brightness.dark ? dark : light,
    ),
    scheme.surface,
  );

  @override
  CcSheetTheme copyWith({Color? accent, Color? highlightText}) => CcSheetTheme(
    accent: accent ?? this.accent,
    highlightText: highlightText ?? this.highlightText,
  );

  @override
  CcSheetTheme lerp(CcSheetTheme? other, double t) {
    if (other == null) return this;
    return CcSheetTheme(
      accent: Color.lerp(accent, other.accent, t)!,
      highlightText: Color.lerp(highlightText, other.highlightText, t)!,
    );
  }
}
