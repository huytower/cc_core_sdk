import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// A rounded, outlined surface stacking settings rows (usually
/// [CcSettingsTile]s) with a thin divider between them.
///
/// With a [title] the group gets a header row. With [onToggle] too, tapping the
/// header asks the owner to flip [collapsed], which hides the rows; the owner
/// keeps that state (and saves it, if it should last).
///
/// ```dart
/// CcSettingsGroup(
///   title: 'Preferences',
///   collapsed: collapsed,
///   onToggle: () => setState(() => collapsed = !collapsed),
///   items: [languageTile, currencyTile, themeTile],
/// )
/// ```
class CcSettingsGroup extends StatelessWidget {
  const CcSettingsGroup({
    super.key,
    required this.items,
    this.title,
    this.titleBadge,
    this.collapsed = false,
    this.onToggle,
    this.decoration,
  }) : assert(
         title != null ||
             (titleBadge == null && onToggle == null && !collapsed),
         'A group needs a title to have a badge or to collapse.',
       );

  final List<Widget> items;

  /// Header text; null for a group without a header.
  final String? title;

  /// Sits after the [title], e.g. a dot pointing at something inside a
  /// collapsed group.
  final Widget? titleBadge;

  /// Hides the rows, leaving only the header.
  final bool collapsed;

  /// Makes the header tappable and shows its chevron.
  final VoidCallback? onToggle;

  /// Optional themed surface for a highlighted group; defaults to the settings surface.
  final BoxDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    final scheme = context.ccColorScheme;
    final lineColor = scheme.outlineVariant.withAlpha(10);
    return Container(
      decoration:
          decoration ??
          BoxDecoration(
            color: scheme.surface,
            borderRadius: context.brMd,
            border: Border.all(color: lineColor),
          ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) _buildHeader(context, title!),
          // Rows grow out of the header and fold back into it.
          AnimatedSize(
            duration: CcMotionTheme.of(context).medium,
            curve: CcMotionTheme.of(context).curve,
            alignment: Alignment.topCenter,
            child: collapsed
                ? const SizedBox(width: double.infinity)
                : _buildRows(lineColor),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String text) {
    final scheme = context.ccColorScheme;
    final header = CcSymmetricPadding(
      horizontal: CcPaddingParams.SPACE_LG,
      vertical: CcPaddingParams.SPACE_LG,
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: CcText(
                    text,
                    textStyle: context.ccTextTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
                if (titleBadge != null) ...[const CcSpaceSM(), titleBadge!],
              ],
            ),
          ),
          // A style's artwork fills its icon box, so the chevron needs the gap
          // written here to read as a gap next to the badge.
          if (onToggle != null) const CcSpaceXS(),
          if (onToggle != null)
            AnimatedRotation(
              turns: collapsed ? 0 : 0.5,
              duration: CcMotionTheme.of(context).medium,
              child: CcPackIcon(
                Icons.keyboard_arrow_down_rounded,
                size: context.respIconSize(baseSize: 22),
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
    if (onToggle == null) return header;
    return Semantics(
      button: true,
      expanded: !collapsed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: header,
      ),
    );
  }

  Widget _buildRows(Color lineColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          // The first divider separates the rows from the header.
          if (i > 0 || title != null) CcDividerHorizontalLine(color: lineColor),
          items[i],
        ],
      ],
    );
  }
}
