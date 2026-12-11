import 'package:flutter/material.dart';

import '../../../core/config/tokens/cc_typography_params.dart';
import '../../../core/extensions/cc_context_extension.dart';
import '../../icon/cc_pack_icon.dart';
import '../cc_curved_navigation_item.dart';
import '../curved/cc_curved_badge.dart';

/// One destination of a stacked [CcGlassNavigationBar]: the icon with its
/// label under it. The selected one rests in a translucent bubble (a soft
/// gradient, a hairline rim and a glow) that fades and grows in when the tab
/// changes.
///
/// Internal: use [CcGlassNavigationBar].
class CcGlassNavigationBubbleTile extends StatelessWidget {
  const CcGlassNavigationBubbleTile({
    super.key,
    required this.item,
    required this.hasSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.radius,
    required this.iconSize,
    required this.labelStyle,
    required this.duration,
    required this.curve,
    required this.onTap,
  });

  final CcCurvedNavigationItem item;
  final bool hasSelected;
  final Color selectedColor;
  final Color unselectedColor;

  /// Corner radius of the bubble: the pill's own radius less the room the
  /// bubble leaves around itself, so the two curves run parallel.
  final double radius;
  final double iconSize;
  final TextStyle labelStyle;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  static const double minWidth = 76;

  /// Room between the pill's edge and the bubble.
  static const double inset = 4;

  /// How much larger the selected icon is drawn.
  static const double selectedIconScale = 1.1;

  @override
  Widget build(BuildContext context) {
    final color = hasSelected ? selectedColor : unselectedColor;
    final clear = selectedColor.withValues(alpha: 0);

    return Semantics(
      button: true,
      selected: hasSelected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: inset),
          child: AnimatedContainer(
            duration: duration,
            curve: curve,
            constraints: const BoxConstraints(minWidth: minWidth),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: hasSelected
                    ? [
                        selectedColor.withValues(alpha: 0.12),
                        selectedColor.withValues(alpha: 0.03),
                      ]
                    : [clear, clear],
              ),
              boxShadow: hasSelected
                  ? context.glowShadow(selectedColor.withValues(alpha: 0.12))
                  : const [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: hasSelected ? selectedIconScale : 1,
                  duration: duration,
                  curve: curve,
                  child: CcCurvedBadge(
                    badgeText: item.badgeText,
                    badgeColor: item.badgeColor,
                    badgeTextColor: item.badgeTextColor,
                    badgeWidget: item.badgeWidget,
                    borderColor: Colors.transparent,
                    child: _buildIcon(color),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: labelStyle.copyWith(
                    color: color,
                    fontWeight: hasSelected
                        ? CcTypographyParams.bold
                        : CcTypographyParams.medium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(Color color) {
    final builder = item.iconBuilder;
    if (builder != null) return builder(iconSize, color);
    return CcPackIcon(
      hasSelected ? item.activeIcon : item.inactiveIcon,
      size: iconSize,
      color: color,
    );
  }
}
