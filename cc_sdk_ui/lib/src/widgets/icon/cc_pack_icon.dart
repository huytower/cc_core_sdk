import 'package:flutter/material.dart';

import '../../core/config/theme/cc_icon_pack.dart';

/// An [Icon] that takes the artwork of the theme's [CcIconPack] when there is
/// some for [icon].
///
/// It occupies exactly the box the glyph would, so switching style never moves
/// anything; the artwork is only painted larger, by [artScale], because it
/// keeps more breathing room than a glyph. The pack gets the colour the glyph
/// would have had, white on a coloured fill included, and decides how to draw
/// it there.
///
/// Use it for every icon, controls (back, close, chevrons) included, so that
/// a style can redraw all of them; with no pack it is a plain [Icon].
///
/// ```dart
/// CcPackIcon(Icons.language, size: context.respIconSize(baseSize: 20))
/// ```
class CcPackIcon extends StatelessWidget {
  const CcPackIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  static const double artScale = 1.2;

  /// The size when neither the widget nor the [IconTheme] says.
  static const double _defaultSize = 24;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(
      icon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
    final pack = Theme.of(context).extension<CcIconPack>();
    final name = icon;
    if (pack == null || name == null) return glyph;

    final iconTheme = IconTheme.of(context);
    final box = size ?? iconTheme.size ?? _defaultSize;
    final tint = color ?? iconTheme.color;
    final art = pack.builder(name, box, tint);
    if (art == null) return glyph;

    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: box,
        child: Center(
          child: SizedBox.square(
            dimension: box,
            child: Transform.scale(scale: artScale, child: art),
          ),
        ),
      ),
    );
  }
}
