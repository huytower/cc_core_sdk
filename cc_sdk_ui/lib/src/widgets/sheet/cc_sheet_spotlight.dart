import 'package:flutter/material.dart';

/// What makes a sheet stand out in a [CcSpotlightSheetFrame]: a highlighted
/// icon, a soft wash of [color] behind the header and an optional
/// [description] under the title.
///
/// ```dart
/// CcSheetSpotlight(
///   icon: Icons.bolt,
///   color: accent,
///   textColor: deepAccent,
///   description: 'Money arrives in a few seconds.',
/// )
/// ```
@immutable
class CcSheetSpotlight {
  const CcSheetSpotlight({
    required this.icon,
    required this.color,
    this.textColor,
    this.description,
  });

  final IconData icon;

  /// Tints the wash, its dots and the icon.
  final Color color;

  /// Text picked out on the wash, such as the selected choice of a wheel.
  /// Defaults to the theme's primary colour.
  final Color? textColor;

  final String? description;
}
