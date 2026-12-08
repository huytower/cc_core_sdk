import 'package:flutter/material.dart';

import '../../icon/cc_pack_icon.dart';
import '../cc_curved_navigation_item.dart';
import '../curved/cc_curved_badge.dart';

/// One destination of [CcGlassNavigationBar]. It has exactly two looks: the
/// selected one is a tinted stadium holding the icon and, with room for it,
/// the label; every other one is the bare icon.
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
    required this.selectedBackgroundColor,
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
  final Color selectedBackgroundColor;
  final double iconSize;
  final TextStyle labelStyle;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  /// The tap target, and the tile's width with no label.
  static const double tileSize = 56;

  /// How much wider the selected tile gets for its label.
  static const double labelRoom = 72;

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
        child: AnimatedContainer(
          duration: duration,
          curve: curve,
          height: tileSize,
          width: hasRoom ? tileSize + labelRoom : tileSize,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: hasSelected ? selectedBackgroundColor : Colors.transparent,
          ),
          child: Row(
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
              ClipRect(
                child: AnimatedContainer(
                  duration: duration,
                  curve: curve,
                  width: hasRoom ? labelRoom : 0,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: labelStyle.copyWith(color: color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(Color color) {
    final builder = item.inactiveIconBuilder;
    if (!hasSelected && builder != null) return builder(iconSize);
    return CcPackIcon(
      hasSelected ? item.activeIcon : item.inactiveIcon,
      size: iconSize,
      color: color,
    );
  }
}
