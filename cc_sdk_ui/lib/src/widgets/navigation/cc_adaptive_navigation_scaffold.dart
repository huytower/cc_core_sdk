import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// Top-level app shell that picks its navigation from the window size:
///
/// - below [railFrom] (phones, 7–11" tablets upright): a bottom bar, either
///   [CcCurvedNavigationBar] or [CcGlassNavigationBar] by [style];
/// - from [railFrom] up (tablets held sideways, a 13" iPad upright, desktop):
///   a [CcNavigationRail] beside the content, with labels from
///   [extendedRailFrom].
///
/// Both are built from the same [destinations], [currentIndex] and colours.
/// The content keeps its state when the window crosses [railFrom] (rotation,
/// split screen), and is wrapped in [CcNavigationRailScope] so pages can
/// square the edge that touches the rail.
///
/// With [CcNavigationBarStyle.glass] the bar floats over the page instead of
/// sitting under it: the body runs to the bottom of the window
/// ([Scaffold.extendBody]), which also means every page receives the bar's
/// height as `MediaQuery.padding.bottom` and must leave that much room at its
/// own bottom. A scroll towards the top of any page brings a swiped-away bar
/// back.
///
/// The bottom bar pads for the system bottom inset itself: a gesture indicator
/// (inset up to [maxGestureInset]) only gets [gestureInsetCap], so the bar
/// stays compact; a 3-button bar keeps its whole inset.
///
/// The SDK holds no state management: pass [navigationBuilder] to wrap the bar
/// and the rail in the app's own rebuild (e.g. GetX `Obx`, a `BlocBuilder`)
/// when badges change.
///
/// ```dart
/// CcAdaptiveNavigationScaffold(
///   destinations: items,
///   currentIndex: index,
///   onSelect: (i) => setState(() => index = i),
///   primaryIndex: 1,
///   body: pages[index],
/// )
/// ```
class CcAdaptiveNavigationScaffold extends StatefulWidget {
  const CcAdaptiveNavigationScaffold({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
    required this.body,
    this.primaryIndex,
    this.hasNavigation = true,
    this.navigationBuilder,
    this.railFrom = CcWindowSizeClass.expanded,
    this.extendedRailFrom = CcWindowSizeClass.extraLarge,
    this.activeColor,
    this.activeIconColor,
    this.inactiveColor,
    this.inactiveLabelWeight,
    this.fabColor,
    this.navigationBackgroundColor,
    this.systemBarBackgroundColor,
    this.barHeight,
    this.style = CcNavigationBarStyle.curved,
    this.glassController,
    this.glassLayout = CcGlassNavigationLayout.inline,
  }) : assert(
         style != CcNavigationBarStyle.glass || glassController != null,
         'the glass style needs a glassController',
       );

  /// Shared by the bottom bar and the rail.
  final List<CcCurvedNavigationItem> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// The page of the current destination.
  final Widget body;

  /// Shown as the rail's round primary action (the bottom bar's raised item).
  final int? primaryIndex;

  /// False hides the bar and the rail (for example during a splash).
  final bool hasNavigation;

  /// Wraps the bar or the rail, e.g. in the app's reactive rebuild.
  final Widget Function(Widget navigation)? navigationBuilder;

  /// Smallest window class that shows the rail instead of the bottom bar.
  final CcWindowSizeClass railFrom;

  /// Smallest window class whose rail shows labels beside the icons.
  final CcWindowSizeClass extendedRailFrom;

  final Color? activeColor;
  final Color? activeIconColor;
  final Color? inactiveColor;

  /// Unselected label weight of the bar and the rail; regular when null.
  final FontWeight? inactiveLabelWeight;
  final Color? fabColor;
  final Color? navigationBackgroundColor;

  /// Fill behind the bottom bar's system inset. Defaults to white in a light
  /// theme and transparent in a dark one.
  final Color? systemBarBackgroundColor;

  /// Bottom bar height; defaults to the bar's own.
  final double? barHeight;

  /// Which bottom bar to build. The rail is the same either way.
  final CcNavigationBarStyle style;

  /// Opens and closes [CcGlassNavigationBar]; required by
  /// [CcNavigationBarStyle.glass] and unused by the other styles.
  final CcGlassNavigationController? glassController;

  /// How the glass bar lays its destinations out.
  final CcGlassNavigationLayout glassLayout;

  /// Bottom insets up to this size (dp) come from a gesture indicator (iOS
  /// home indicator, Android gesture pill); larger ones from a 3-button bar.
  static const double maxGestureInset = 34;

  /// Padding kept under the bar for a gesture indicator.
  static const double gestureInsetCap = 22;

  /// Height of the glass pill when [barHeight] is not given.
  static const double glassBarHeight = 64;

  /// The padding the bottom bar keeps for a system bottom inset of
  /// [systemInset] dp (see the class doc).
  static double bottomPaddingFor(double systemInset) =>
      systemInset <= maxGestureInset
      ? math.min(systemInset, gestureInsetCap)
      : systemInset;

  @override
  State<CcAdaptiveNavigationScaffold> createState() =>
      _CcAdaptiveNavigationScaffoldState();
}

class _CcAdaptiveNavigationScaffoldState
    extends State<CcAdaptiveNavigationScaffold> {
  /// Keeps the page's state when the layout switches between bar and rail.
  final GlobalKey _contentKey = GlobalKey();

  /// Scroll towards the top, in dp, that brings the glass bar back.
  static const double _showOnScrollDelta = 4;

  @override
  Widget build(BuildContext context) {
    final windowClass = context.windowSizeClass;
    final hasRail =
        widget.hasNavigation && windowClass.hasAtLeast(widget.railFrom);
    final hasBottomBar = widget.hasNavigation && !hasRail;
    final hasGlass = widget.style == CcNavigationBarStyle.glass;

    return Scaffold(
      // The frosted bar blurs the page behind it, so the page runs under it.
      extendBody: hasGlass,
      body: Row(
        children: [
          if (hasRail)
            _wrap(
              CcNavigationRail(
                items: widget.destinations,
                currentIndex: widget.currentIndex,
                onTap: widget.onSelect,
                primaryIndex: widget.primaryIndex,
                extended: windowClass.hasAtLeast(widget.extendedRailFrom),
                backgroundColor: widget.navigationBackgroundColor,
                activeColor: widget.activeColor,
                activeIconColor: widget.activeIconColor,
                inactiveColor: widget.inactiveColor,
                inactiveLabelWeight: widget.inactiveLabelWeight,
              ),
            ),
          Expanded(
            child: CcNavigationRailScope(
              railVisible: hasRail,
              child: _watchScroll(
                hasGlass && hasBottomBar,
                KeyedSubtree(key: _contentKey, child: widget.body),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: hasBottomBar
          ? _wrap(hasGlass ? _buildGlassBar() : _buildCurvedBar(context))
          : null,
    );
  }

  Widget _wrap(Widget navigation) =>
      widget.navigationBuilder?.call(navigation) ?? navigation;

  /// Brings a swiped-away glass bar back as soon as the user scrolls a page
  /// towards its top.
  Widget _watchScroll(bool hasListener, Widget child) {
    if (!hasListener) return child;
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        final delta = notification.scrollDelta ?? 0;
        if (notification.metrics.axis == Axis.vertical &&
            delta <= -_showOnScrollDelta) {
          widget.glassController?.show();
        }
        return false;
      },
      child: child,
    );
  }

  Widget _buildGlassBar() {
    final systemInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(
        bottom: CcAdaptiveNavigationScaffold.bottomPaddingFor(systemInset),
      ),
      child: CcGlassNavigationBar(
        items: widget.destinations,
        currentIndex: widget.currentIndex,
        onTap: widget.onSelect,
        controller: widget.glassController!,
        barHeight:
            widget.barHeight ?? CcAdaptiveNavigationScaffold.glassBarHeight,
        selectedColor: widget.activeColor,
        unselectedColor: widget.inactiveColor,
        layout: widget.glassLayout,
        // The padding above already covers the system inset.
        useSafeArea: false,
      ),
    );
  }

  Widget _buildCurvedBar(BuildContext context) {
    final systemInset = MediaQuery.paddingOf(context).bottom;
    final background =
        widget.systemBarBackgroundColor ??
        (context.hasDarkMode
            ? CcBaseColors.transparent
            : context.ccColorScheme.surface);
    return ColoredBox(
      color: background,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: CcAdaptiveNavigationScaffold.bottomPaddingFor(systemInset),
        ),
        child: CcCurvedNavigationBar(
          items: widget.destinations,
          currentIndex: widget.currentIndex,
          onTap: widget.onSelect,
          backgroundColor: widget.navigationBackgroundColor,
          activeColor: widget.activeColor,
          activeIconColor: widget.activeIconColor,
          inactiveColor: widget.inactiveColor,
          fabColor: widget.fabColor,
          barHeight: widget.barHeight,
          inactiveTextStyle: widget.inactiveLabelWeight == null
              ? null
              : context.ccTextTheme.labelMedium?.copyWith(
                  fontWeight: widget.inactiveLabelWeight,
                ),
          // The padding above already covers the system inset.
          useSafeArea: false,
        ),
      ),
    );
  }
}
