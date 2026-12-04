import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../export_cc_sdk_ui.dart';

/// A horizontal row of choices where the centred one is selected: three are in
/// view and both sides fade out. A fling runs freely and settles on the nearest
/// choice, and a tap picks any choice in view.
///
/// [onSelected] reports what the user settled on or tapped. The caller keeps
/// [selectedIndex]; if it answers with another index (a limit), the wheel moves
/// there.
///
/// Neighbours never touch: where the longest label does not fit its slot
/// (long names, large text), every label shrinks by the same factor, so the
/// selected one stays the largest.
///
/// ```dart
/// CcHorizontalWheel(
///   itemCount: 10,
///   labelBuilder: (index) => '${2020 + index}',
///   selectedIndex: year - 2020,
///   onSelected: (index) => setState(() => year = 2020 + index),
/// )
/// ```
class CcHorizontalWheel extends StatefulWidget {
  const CcHorizontalWheel({
    super.key,
    required this.itemCount,
    required this.labelBuilder,
    required this.selectedIndex,
    required this.onSelected,
    this.onScrollingChanged,
    this.hasEnabledAt,
    this.selectedColor,
  });

  final int itemCount;
  final String Function(int index) labelBuilder;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Called when the wheel starts (`true`) or stops (`false`) scrolling.
  final ValueChanged<bool>? onScrollingChanged;

  /// False for a choice shown faded that cannot be tapped; all when null.
  final bool Function(int index)? hasEnabledAt;

  /// Colour of the selected choice; the theme's primary colour when null.
  final Color? selectedColor;

  /// Choices in view: the selected one and a neighbour on each side.
  static const int visibleCount = 3;

  @override
  State<CcHorizontalWheel> createState() => _CcHorizontalWheelState();
}

class _CcHorizontalWheelState extends State<CcHorizontalWheel> {
  ScrollController? _controller;
  double _itemWidth = 0;
  late int _centred = widget.selectedIndex;

  /// A scroll the user started, from the drag until it settles.
  bool _hasUserScroll = false;

  /// Whether the wheel is currently in motion (drag, fling, or programmatic).
  bool _isScrolling = false;

  /// Shrinks all labels together; 1 when the longest fits.
  double _labelScale = 1;
  double _scaledWidth = -1;
  int _scaledCount = -1;
  TextScaler? _scaledTextScaler;

  @override
  void didUpdateWidget(CcHorizontalWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.itemCount != widget.itemCount) {
      // After layout: a shorter list has clamped the offset by then.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hasUserScroll) _moveTo(widget.selectedIndex);
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _moveTo(int index) {
    final controller = _controller;
    if (controller == null || !controller.hasClients) return;
    final target = index * _itemWidth;
    if ((controller.offset - target).abs() < 0.5) {
      if (_centred != index) setState(() => _centred = index);
      return;
    }
    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  /// A controller that opens on the selection; a new width needs a new one.
  void _fit(double itemWidth) {
    if (itemWidth == _itemWidth) return;
    final old = _controller;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    _itemWidth = itemWidth;
    _centred = widget.selectedIndex;
    _controller = ScrollController(
      initialScrollOffset: widget.selectedIndex * itemWidth,
    );
  }

  void _setScrolling(bool value) {
    if (_isScrolling == value) return;
    _isScrolling = value;
    widget.onScrollingChanged?.call(value);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      if (notification.dragDetails != null) {
        _hasUserScroll = true;
      }
      _setScrolling(true);
    }
    final centred = (notification.metrics.pixels / _itemWidth).round().clamp(
      0,
      widget.itemCount - 1,
    );
    if (notification is ScrollUpdateNotification && centred != _centred) {
      if (_hasUserScroll) HapticFeedback.selectionClick();
      setState(() => _centred = centred);
    }
    if (notification is ScrollEndNotification) {
      _setScrolling(false);
      if (_hasUserScroll) {
        _hasUserScroll = false;
        widget.onSelected(centred);
      }
    }
    return false;
  }

  void _tap(int index) {
    _hasUserScroll = false;
    _moveTo(index);
    widget.onSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final solid = context.ccColorScheme.surface;
    return SizedBox(
      height: context.respDim(56),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _fit(constraints.maxWidth / CcHorizontalWheel.visibleCount);
          final textScaler = MediaQuery.textScalerOf(context);
          if (_scaledWidth != _itemWidth ||
              _scaledCount != widget.itemCount ||
              _scaledTextScaler != textScaler) {
            _scaledWidth = _itemWidth;
            _scaledCount = widget.itemCount;
            _scaledTextScaler = textScaler;
            _labelScale = _scaleToFit(context, _itemWidth - _gap(context) * 2);
          }
          return ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                solid.withValues(alpha: 0),
                solid.withValues(alpha: 1),
                solid.withValues(alpha: 1),
                solid.withValues(alpha: 0),
              ],
              stops: const [0, 0.32, 0.68, 1],
            ).createShader(bounds),
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: _buildList(context),
            ),
          );
        },
      ),
    );
  }

  /// Space kept clear on each side of a label.
  double _gap(BuildContext context) =>
      context.respPadding(CcPaddingParams.SPACE_SM);

  TextStyle? _selectedStyle(BuildContext context) =>
      context.ccTextTheme.titleLarge?.copyWith(
        color: widget.selectedColor ?? context.ccColorScheme.primary,
        fontWeight: CcTypographyParams.bold,
      );

  /// The factor that makes the widest label, as selected, fit in [room].
  double _scaleToFit(BuildContext context, double room) {
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(_selectedStyle(context));
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    var widest = 0.0;
    for (var index = 0; index < widget.itemCount; index++) {
      painter.text = TextSpan(text: widget.labelBuilder(index), style: style);
      painter.layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();
    return widest <= room ? 1 : room / widest;
  }

  Widget _buildList(BuildContext context) {
    // Mouse and trackpad drag it too (desktop, web).
    final behavior = ScrollConfiguration.of(context).copyWith(
      scrollbars: false,
      dragDevices: PointerDeviceKind.values.toSet(),
    );
    final list = ListView.builder(
      key: ValueKey(_itemWidth),
      controller: _controller,
      scrollDirection: Axis.horizontal,
      physics: CcItemSnapPhysics(
        _itemWidth,
        parent: const BouncingScrollPhysics(),
      ),
      // One empty place at each end, so the end choices reach the centre.
      padding: EdgeInsets.symmetric(horizontal: _itemWidth),
      itemExtent: _itemWidth,
      itemCount: widget.itemCount,
      itemBuilder: _buildItem,
    );
    return ScrollConfiguration(behavior: behavior, child: list);
  }

  Widget _buildItem(BuildContext context, int index) {
    final scheme = context.ccColorScheme;
    final hasEnabled = widget.hasEnabledAt?.call(index) ?? true;
    final hasSelected = hasEnabled && index == _centred;
    final base = hasSelected
        ? _selectedStyle(context)
        : context.ccTextTheme.titleMedium?.copyWith(
            color: hasEnabled
                ? scheme.onSurfaceVariant
                : scheme.onSurface.withValues(alpha: 0.25),
          );
    final style = _labelScale < 1
        ? base?.apply(fontSizeFactor: _labelScale)
        : base;
    return Semantics(
      button: true,
      selected: hasSelected,
      enabled: hasEnabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: hasEnabled ? () => _tap(index) : null,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _gap(context)),
          child: Center(
            // Safety net where text does not scale evenly.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(widget.labelBuilder(index), style: style),
            ),
          ),
        ),
      ),
    );
  }
}
