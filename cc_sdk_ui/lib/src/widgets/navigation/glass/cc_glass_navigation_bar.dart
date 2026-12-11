import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/theme/cc_motion_theme.dart';
import '../../../core/config/tokens/cc_typography_params.dart';
import '../../../core/extensions/cc_context_extension.dart';
import '../../../core/extensions/common/cc_responsive_extension.dart';
import '../../glass/cc_glass_surface.dart';
import '../cc_curved_navigation_item.dart';
import 'cc_glass_navigation_bubble_tile.dart';
import 'cc_glass_navigation_controller.dart';
import 'cc_glass_navigation_layout.dart';
import 'cc_glass_navigation_tile.dart';
import 'cc_stretched_width.dart';

/// A floating frosted bar that holds its destinations on a single pill.
///
/// It has two widths, which [controller] decides: collapsed to the selected
/// item alone, or open with every item. A tap on the selected item opens it
/// for good; a swipe down takes it off screen and a swipe up brings it back.
/// Each item has exactly two looks — see [CcGlassNavigationTile].
///
/// Give it to [CcAdaptiveNavigationScaffold] through
/// `style: CcNavigationBarStyle.glass` rather than building it directly.
///
/// ```dart
/// CcGlassNavigationBar(
///   items: items,
///   currentIndex: index,
///   controller: barController,
///   onTap: (i) => setState(() => index = i),
/// )
/// ```
class CcGlassNavigationBar extends StatelessWidget {
  const CcGlassNavigationBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.controller,
    this.barHeight = 64,
    this.useSafeArea = true,
    this.selectedColor,
    this.unselectedColor,
    this.selectedBackgroundColor,
    this.layout = CcGlassNavigationLayout.inline,
  }) : assert(items.length >= 2 && items.length <= 6, '2 to 6 items'),
       assert(currentIndex >= 0 && currentIndex < items.length, 'index');

  final List<CcCurvedNavigationItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final CcGlassNavigationController controller;

  /// Height of the pill itself; the safe-area inset is added under it.
  final double barHeight;

  final bool useSafeArea;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedBackgroundColor;

  /// [CcGlassNavigationLayout.stacked] keeps the bar open, with every label
  /// under its icon.
  final CcGlassNavigationLayout layout;

  /// The height a stacked tile needs: the (enlarged) icon, a gap, the label,
  /// and the tile's and bubble's own padding.
  static double _stackedHeightFor(double iconSize, TextStyle label) =>
      iconSize * CcGlassNavigationBubbleTile.selectedIconScale +
      2 +
      (label.fontSize ?? 12) * (label.height ?? 1.5) +
      12 +
      2 * CcGlassNavigationBubbleTile.inset;

  /// Room left between the pill and the screen edges.
  static const double _sideMargin = 16;

  /// Extra fill the pill carries while it is collapsed, so a small puck reads
  /// as the same glass as the wide bar.
  static const double _collapsedDensity = 1.18;

  /// How much wider the open pill is than its items need; the room goes
  /// between the items, evenly.
  static const double openWidthFactor = 1.2;

  /// How far down the pill slides when the user swipes it away, in multiples
  /// of its own height.
  static const double _hideOffset = 2;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildBar(context),
    );
  }

  Widget _buildBar(BuildContext context) {
    final motion = CcMotionTheme.of(context);
    final scheme = context.ccColorScheme;
    final isStacked = layout == CcGlassNavigationLayout.stacked;
    final hasOpen = isStacked || controller.hasExpanded;
    // An icon with its label under it needs more room than a lone icon.
    final iconSize = context.respIconSize(baseSize: 26);
    final labelStyle = context.ccTextTheme.labelMedium!;
    final height = isStacked
        ? math.max(barHeight, _stackedHeightFor(iconSize, labelStyle))
        : barHeight;
    final bottomInset = useSafeArea
        ? (MediaQuery.maybePaddingOf(context)?.bottom ?? 0)
        : 0.0;

    final pill = CcGlassSurface(
      borderRadius: BorderRadius.circular(height / 2),
      density: hasOpen ? 1 : _collapsedDensity,
      child: AnimatedSize(
        duration: motion.long,
        curve: motion.curve,
        alignment: Alignment.center,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: hasOpen ? 8 : 4),
          child: CcStretchedWidth(
            factor: hasOpen ? openWidthFactor : 1,
            child: Row(
              mainAxisSize: hasOpen ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < items.length; i++)
                  if (isStacked)
                    CcGlassNavigationBubbleTile(
                      key: ValueKey(i),
                      item: items[i],
                      hasSelected: i == currentIndex,
                      selectedColor: selectedColor ?? scheme.primary,
                      unselectedColor:
                          unselectedColor ?? scheme.onSurfaceVariant,
                      radius: height / 2 - CcGlassNavigationBubbleTile.inset,
                      iconSize: iconSize,
                      labelStyle: labelStyle,
                      duration: motion.medium,
                      curve: motion.curve,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTap(i);
                      },
                    )
                  else if (hasOpen || i == currentIndex)
                    CcGlassNavigationTile(
                      key: ValueKey(i),
                      item: items[i],
                      hasSelected: i == currentIndex,
                      hasLabel: hasOpen,
                      selectedColor: selectedColor ?? scheme.primary,
                      unselectedColor:
                          unselectedColor ?? scheme.onSurfaceVariant,
                      selectedBackgroundColor: selectedBackgroundColor,
                      iconSize: context.respIconSize(baseSize: 26),
                      labelStyle: context.ccTextTheme.labelLarge!.copyWith(
                        fontWeight: CcTypographyParams.bold,
                      ),
                      duration: motion.medium,
                      curve: motion.curve,
                      onTap: () => _handleTap(i),
                    ),
              ],
            ),
          ),
        ),
      ),
    );

    return GestureDetector(
      // While the bar is away its strip stays sensitive, so a swipe up over
      // the bottom of the screen brings it back; while it is on screen only
      // the pill itself takes gestures, and the page keeps the room beside it.
      behavior: controller.hasHidden
          ? HitTestBehavior.opaque
          : HitTestBehavior.deferToChild,
      onVerticalDragEnd: _handleDrag,
      child: AnimatedSlide(
        duration: motion.long,
        curve: motion.curve,
        offset: Offset(0, controller.hasHidden ? _hideOffset : 0),
        child: AnimatedOpacity(
          duration: motion.medium,
          opacity: controller.hasHidden ? 0 : 1,
          child: Padding(
            padding: EdgeInsets.only(
              left: _sideMargin,
              right: _sideMargin,
              bottom: bottomInset,
            ),
            child: SizedBox(
              height: height,
              child: Align(alignment: Alignment.center, child: pill),
            ),
          ),
        ),
      ),
    );
  }

  void _handleTap(int index) {
    HapticFeedback.selectionClick();
    if (!controller.hasExpanded) {
      controller.expand();
      return;
    }
    onTap(index);
  }

  void _handleDrag(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 0) {
      controller.hide();
    } else if (velocity < 0) {
      controller.show();
    }
  }
}
