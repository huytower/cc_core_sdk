import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';

import 'cc_navigation_rail_badge.dart';
import 'cc_navigation_rail_primary_action.dart';

/// Side navigation for wide windows — the counterpart of
/// [CcCurvedNavigationBar] on compact ones.
///
/// Takes the same [CcCurvedNavigationItem]s (icons, label, badge) so a shell
/// can switch between the two from one item list, and uses the same
/// theme-aware default colors.
///
/// - [primaryIndex]: the item rendered as a round action button at the top of
///   the rail (the raised "+" of the bottom bar) instead of a destination.
/// - [extended]: icon + label side by side in a wider rail; use it on large
///   windows (≥ 1600 dp, desktop / web); tablets keep the compact rail.
///
/// The rail has no divider: it separates from the page by tone (its own
/// surface vs. the page background).
class CcNavigationRail extends StatelessWidget {
  const CcNavigationRail({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.primaryIndex,
    this.extended = false,
    this.backgroundColor,
    this.activeColor,
    this.activeIconColor,
    this.inactiveColor,
    this.inactiveLabelWeight,
    this.useSafeArea = true,
  });

  final List<CcCurvedNavigationItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Item shown as the primary action button at the top, or null for none.
  final int? primaryIndex;

  /// Shows labels beside icons in a wider rail.
  final bool extended;

  /// Rail background. Defaults to white (light) / transparent (dark).
  final Color? backgroundColor;

  /// Brand color: primary action fill, selected icon/label, soft indicator.
  final Color? activeColor;

  /// Icon color on the filled primary action button.
  final Color? activeIconColor;

  /// Unselected icon and label color.
  final Color? inactiveColor;

  /// Unselected label weight; regular when null.
  final FontWeight? inactiveLabelWeight;

  /// Pads for the leading system insets (status bar, landscape notch).
  final bool useSafeArea;

  /// Minimum compact rail width; labels wrap to two lines inside it.
  static const double railWidth = 96;

  /// The compact rail grows up to this so its longest single word fits on
  /// one line (words never break mid-word), then stops.
  static const double maxRailWidth = 128;

  /// The rail pads each destination by 8 dp on both sides.
  static const double _labelPadding = 16;

  /// Extended rail width.
  static const double extendedRailWidth = 220;

  @override
  Widget build(BuildContext context) {
    final hasDark = context.hasDarkMode;
    final scheme = context.ccColorScheme;
    final active = activeColor ?? scheme.primary;
    final inactive = inactiveColor ?? scheme.onSurface.withValues(alpha: 0.5);
    // Icons follow the text scale (max 1.2x) so they stay inside the
    // Material indicator pill instead of growing with respDim (1.5x).
    final iconSize = 24 * CcScale.text(context.screenWidth);

    final destinationIndexes = [
      for (var i = 0; i < items.length; i++)
        if (i != primaryIndex) i,
    ];
    final selected = destinationIndexes.indexOf(currentIndex);
    final labelStyle = context.ccTextTheme.labelMedium;
    final labelWidth = _labelWidthFor(context, labelStyle);

    final rail = NavigationRail(
      selectedIndex: selected < 0 ? null : selected,
      onDestinationSelected: (i) => onTap(destinationIndexes[i]),
      extended: extended,
      // Extended: labels sit beside icons, so the icon column keeps the
      // minimum width.
      minWidth: extended ? railWidth : labelWidth + _labelPadding,
      minExtendedWidth: extendedRailWidth,
      labelType: extended
          ? NavigationRailLabelType.none
          : NavigationRailLabelType.all,
      groupAlignment: -1,
      backgroundColor:
          backgroundColor ??
          (hasDark ? CcBaseColors.transparent : scheme.surface),
      indicatorColor: active.withAlpha(36),
      selectedIconTheme: IconThemeData(color: active, size: iconSize),
      unselectedIconTheme: IconThemeData(color: inactive, size: iconSize),
      selectedLabelTextStyle: labelStyle?.copyWith(
        color: active,
        fontWeight: CcTypographyParams.bold,
      ),
      unselectedLabelTextStyle: labelStyle?.copyWith(
        color: inactive,
        fontWeight: inactiveLabelWeight ?? CcTypographyParams.regular,
      ),
      leading: primaryIndex == null
          ? null
          : Padding(
              padding: EdgeInsets.only(
                top: context.respPadding(CcPaddingParams.SPACE_SM),
                bottom: context.respPadding(CcPaddingParams.SPACE_MD),
              ),
              child: CcNavigationRailPrimaryAction(
                item: items[primaryIndex!],
                selected: currentIndex == primaryIndex,
                extended: extended,
                activeColor: active,
                activeIconColor: activeIconColor ?? scheme.onPrimary,
                inactiveColor: inactive,
                iconSize: iconSize,
                labelWidth: labelWidth,
                onTap: () => onTap(primaryIndex!),
              ),
            ),
      destinations: [
        for (final i in destinationIndexes)
          NavigationRailDestination(
            icon: CcNavigationRailBadge.wrap(
              items[i].inactiveIconBuilder?.call(iconSize) ??
                  CcPackIcon(items[i].inactiveIcon),
              items[i],
            ),
            selectedIcon: CcNavigationRailBadge.wrap(
              CcPackIcon(items[i].activeIcon),
              items[i],
            ),
            label: _label(items[i].label, labelWidth),
          ),
      ],
    );

    return useSafeArea ? SafeArea(right: false, child: rail) : rail;
  }

  /// Width for compact-rail labels: wide enough for the longest single word
  /// of any label (measured in the bold, selected style with the user's text
  /// scale), so a long word such as "Notifications" is never split across lines; multi-word
  /// labels still wrap to two lines. Clamped to [railWidth]..[maxRailWidth].
  double _labelWidthFor(BuildContext context, TextStyle? style) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    final boldStyle = style?.copyWith(fontWeight: CcTypographyParams.bold);
    var widest = 0.0;
    for (final item in items) {
      for (final word in item.label.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        painter
          ..text = TextSpan(text: word, style: boldStyle)
          ..layout();
        if (painter.width > widest) widest = painter.width;
      }
    }
    painter.dispose();
    return (widest.ceilToDouble() + 2).clamp(
      railWidth - _labelPadding,
      maxRailWidth - _labelPadding,
    );
  }

  /// Compact rail: at most two centred lines within [labelWidth].
  /// Extended rail: one line.
  Widget _label(String text, double labelWidth) {
    if (extended) {
      return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
    }
    return SizedBox(
      width: labelWidth,
      child: Text(
        text,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
