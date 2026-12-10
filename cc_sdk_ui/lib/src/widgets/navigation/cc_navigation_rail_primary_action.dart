import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';

import 'cc_navigation_rail_badge.dart';

/// The rail's primary action: a round button (compact) or a pill with label
/// (extended). Filled when its destination is open, tonal otherwise.
class CcNavigationRailPrimaryAction extends StatelessWidget {
  const CcNavigationRailPrimaryAction({
    required this.item,
    required this.selected,
    required this.extended,
    required this.activeColor,
    required this.activeIconColor,
    required this.inactiveColor,
    required this.iconSize,
    required this.labelWidth,
    required this.onTap,
  });

  final CcCurvedNavigationItem item;
  final bool selected;
  final bool extended;
  final Color activeColor;
  final Color activeIconColor;
  final Color inactiveColor;
  final double iconSize;
  final double labelWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = selected ? activeColor : activeColor.withAlpha(36);
    final foreground = selected ? activeIconColor : activeColor;
    final size = iconSize * 2;
    final icon = CcNavigationRailBadge.wrap(
      CcPackIcon(
        selected ? item.activeIcon : item.inactiveIcon,
        color: foreground,
        size: iconSize,
      ),
      item,
    );
    final labelStyle = context.ccTextTheme.labelMedium?.copyWith(
      color: selected ? activeColor : inactiveColor,
      fontWeight: selected
          ? CcTypographyParams.bold
          : CcTypographyParams.regular,
    );

    final button = Material(
      color: fill,
      shape: extended ? const StadiumBorder() : const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: size,
          width: extended ? CcNavigationRail.extendedRailWidth - 32 : size,
          child: extended
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const CcSpaceSM(),
                    Flexible(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle?.copyWith(color: foreground),
                      ),
                    ),
                  ],
                )
              : Center(child: icon),
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      child: extended
          ? button
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                button,
                const CcSpaceXS(),
                // The label is part of the tap target, like a destination.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: SizedBox(
                    width: labelWidth,
                    child: Text(
                      item.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
