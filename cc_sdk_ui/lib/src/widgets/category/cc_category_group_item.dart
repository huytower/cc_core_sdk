import 'package:flutter/widgets.dart';

/// Data model for items displayed within [CcCategoryGroupSection].
///
/// [label] is shown as is — pass already-translated text.
class CcCategoryGroupItem {
  final String label;
  final int iconCode;
  final String? iconFamily;
  final dynamic originalData;

  /// Draws the icon in place of the one [iconCode] names, for a style that has
  /// artwork of its own. It gets the colour the glyph would have had.
  final Widget Function(BuildContext context, Color color)? iconBuilder;

  const CcCategoryGroupItem({
    required this.label,
    required this.iconCode,
    this.iconFamily,
    this.originalData,
    this.iconBuilder,
  });
}
