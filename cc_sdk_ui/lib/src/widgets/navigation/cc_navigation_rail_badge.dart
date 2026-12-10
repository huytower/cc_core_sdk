import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';

/// Puts an item's badge (a custom widget, or a counter text) on its icon.
class CcNavigationRailBadge {
  const CcNavigationRailBadge._();

  static Widget wrap(Widget icon, CcCurvedNavigationItem item) {
    final badgeWidget = item.badgeWidget;
    if (badgeWidget != null) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(top: -2, right: -2, child: badgeWidget),
        ],
      );
    }
    final badgeText = item.badgeText;
    if (badgeText != null) {
      return Badge(
        label: Text(badgeText),
        backgroundColor: item.badgeColor,
        textColor: item.badgeTextColor,
        child: icon,
      );
    }
    return icon;
  }
}
