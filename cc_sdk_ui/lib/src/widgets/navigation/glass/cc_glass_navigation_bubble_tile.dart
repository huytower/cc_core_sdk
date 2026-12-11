import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../core/config/tokens/cc_typography_params.dart';
import '../../../core/extensions/cc_context_extension.dart';
import '../../icon/cc_pack_icon.dart';
import '../cc_curved_navigation_item.dart';
import '../curved/cc_curved_badge.dart';

/// One destination of a stacked [CcGlassNavigationBar]: the icon with its
/// label under it. The selected one is bold, in the selected colour, slightly
/// larger and stands on a soft drop shadow (icon and label); no background.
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

  /// Corner radius of the tap splash: the pill's own radius less [inset], so
  /// the two curves run parallel.
  final double radius;
  final double iconSize;
  final TextStyle labelStyle;
  final Duration duration;
  final Curve curve;
  final VoidCallback onTap;

  static const double minWidth = 76;

  /// Room between the pill's edge and the tile.
  static const double inset = 4;

  /// How much larger the selected icon is drawn.
  static const double selectedIconScale = 1.1;

  @override
  Widget build(BuildContext context) {
    final color = hasSelected ? selectedColor : unselectedColor;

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
          child: Container(
            constraints: const BoxConstraints(minWidth: minWidth),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                    child: _buildIconWithShadow(context, color),
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: duration,
                  curve: curve,
                  style: labelStyle.copyWith(
                    color: color,
                    fontWeight: hasSelected
                        ? CcTypographyParams.bold
                        : CcTypographyParams.medium,
                    shadows: hasSelected ? [_labelShadow(context)] : const [],
                  ),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The soft drop shadow the selected icon and label stand on.
  Shadow _shadow(BuildContext context) => Shadow(
    color: context.ccColorScheme.shadow.withValues(alpha: 0.3),
    blurRadius: 6,
    offset: const Offset(0, 2),
  );

  /// The selected label's shadow: only a faint separation from the surface,
  /// tight to the letters, so it never reads as a halo.
  Shadow _labelShadow(BuildContext context) => Shadow(
    color: context.ccColorScheme.shadow.withValues(alpha: 0.06),
    blurRadius: 1.5,
    offset: const Offset(0, 0.8),
  );

  /// The icon with a blurred copy of itself under it while selected (an image
  /// has no text-shadow of its own).
  Widget _buildIconWithShadow(BuildContext context, Color color) {
    final shadow = _shadow(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedOpacity(
          duration: duration,
          curve: curve,
          opacity: hasSelected ? 1 : 0,
          child: Transform.translate(
            offset: shadow.offset,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: shadow.blurSigma,
                sigmaY: shadow.blurSigma,
              ),
              child: _buildIcon(shadow.color),
            ),
          ),
        ),
        _buildIcon(color),
      ],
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
