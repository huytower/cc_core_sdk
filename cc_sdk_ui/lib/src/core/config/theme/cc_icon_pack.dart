import 'package:flutter/material.dart';

/// The artwork a visual style draws for [icon], [size] wide and high, or null
/// when it has none and the font glyph should stay. [color] is what the glyph
/// would have been painted with.
typedef CcIconArtBuilder =
    Widget? Function(IconData icon, double size, Color? color);

/// A visual style's own artwork for icons, registered in the app's theme.
///
/// Widgets that draw their icon with `CcPackIcon` pick it up; a theme without
/// this extension (or an icon the pack does not know) keeps the font glyph.
///
/// ```dart
/// ThemeData(extensions: [CcIconPack((icon, size, color) => myArt[icon])])
/// ```
@immutable
class CcIconPack extends ThemeExtension<CcIconPack> {
  const CcIconPack(this.builder);

  final CcIconArtBuilder builder;

  @override
  CcIconPack copyWith({CcIconArtBuilder? builder}) =>
      CcIconPack(builder ?? this.builder);

  @override
  CcIconPack lerp(CcIconPack? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
