import 'package:flutter/material.dart';

import '../../../core/extensions/cc_context_extension.dart';
import '../../icon/cc_pack_icon.dart';
import '../cc_curved_navigation_item.dart';
import '../curved/cc_curved_badge.dart';

/// One destination of [CcGlassNavigationBar]. It has exactly two looks: the
/// selected one is its icon in the selected colour and, with room for it, a
/// bold label; every other one is the bare icon. [selectedBackgroundColor]
/// adds a tinted stadium behind the selected one.
///
/// Internal: use [CcGlassNavigationBar].
class CcGlassNavigationTile extends StatelessWidget {
  const CcGlassNavigationTile({
    super.key,
    required this.item,
    required this.hasSelected,
    required this.hasLabel,
    required this.selectedColor,
    required this.unselectedColor,
    this.selectedBackgroundColor,
    required this.iconSize,
    required this.labelStyle,
    required this.duration,
    required this.curve,
    required this.onTap,
  });

  final CcCurvedNavigationItem item;
  final bool hasSelected;

  /// Whether the selected tile has room for its label — false while the bar is
  /// collapsed to one item.
  final bool hasLabel;

  final Color selectedColor;
  final Color unselectedColor;
  final Color? selectedBackgroundColor;
  final double iconSize;
  final TextStyle labelStyle;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  /// The tap target, and the tile's width with no label.
  static const double tileSize = 56;

  /// The widest a label gets before it is cut: with it, three destinations
  /// still fit a 320 dp window.
  static const double maxLabelWidth = 104;

  @override
  Widget build(BuildContext context) {
    final color = hasSelected ? selectedColor : unselectedColor;
    final hasRoom = hasSelected && hasLabel;

    return Semantics(
      button: true,
      selected: hasSelected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: tileSize,
          constraints: const BoxConstraints(minWidth: tileSize),
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: hasSelected ? selectedBackgroundColor : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CcCurvedBadge(
                badgeText: item.badgeText,
                badgeColor: item.badgeColor,
                badgeTextColor: item.badgeTextColor,
                badgeWidget: item.badgeWidget,
                borderColor: Colors.transparent,
                child: _buildIcon(color),
              ),
              // As wide as the text itself, so a longer language or a heavier
              // weight is not cut by a fixed box.
              AnimatedSize(
                duration: duration,
                curve: curve,
                alignment: Alignment.centerLeft,
                child: hasRoom
                    ? _buildLabel(context, color)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The label stands out of the bar on a soft shadow of its own.
  Widget _buildLabel(BuildContext context, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxLabelWidth),
        child: Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          softWrap: false,
          style: labelStyle.copyWith(
            color: color,
            shadows: [
              Shadow(
                color: context.ccColorScheme.shadow.withValues(alpha: 0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(Color color) {
    final iconBuilder = item.iconBuilder;
    if (iconBuilder != null) return iconBuilder(iconSize, color);
    final builder = item.inactiveIconBuilder;
    if (!hasSelected && builder != null) return builder(iconSize);
    return CcPackIcon(
      hasSelected ? item.activeIcon : item.inactiveIcon,
      size: iconSize,
      color: color,
    );
  }
}
