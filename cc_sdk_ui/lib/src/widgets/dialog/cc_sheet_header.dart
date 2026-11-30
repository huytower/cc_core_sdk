import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// The top of a bottom sheet, drawn straight on its surface (see
/// [CcSheetCard]): a highlighted [icon] in a raised circle, the [title], an
/// optional [subtitle] and an optional [trailing] widget (a close or action
/// button).
///
/// The full form centres everything under a large icon. The compact form puts a
/// small icon beside the texts, for long forms and lists; it is also used when
/// the window is short.
///
/// ```dart
/// CcSheetHeader(title: 'Review', subtitle: '3 items', trailing: CcCloseButton())
/// ```
class CcSheetHeader extends StatelessWidget {
  const CcSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.titleMaxLines = 3,
    this.compact,
    this.accent,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final int titleMaxLines;

  /// Null picks the compact form only in a window under [shortWindow] high.
  final bool? compact;

  /// Colour of the icon; [CcSheetTheme.accent] when null.
  final Color? accent;

  static const double shortWindow = 500;

  static const double _circle = 60;
  static const double _smallCircle = 40;

  @override
  Widget build(BuildContext context) {
    final hasCompact =
        compact ?? MediaQuery.sizeOf(context).height < shortWindow;
    return Padding(
      padding: EdgeInsets.all(
        context.respPadding(
          hasCompact ? CcPaddingParams.SPACE_LG : CcPaddingParams.PAGE_MD,
        ),
      ),
      child: hasCompact ? _buildCompact(context) : _buildFull(context),
    );
  }

  Widget _buildFull(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (icon != null) ...[
          const CcSpaceSM(),
          Center(child: _buildIcon(context, _circle, 24)),
          const CcSpaceLG(),
        ],
        _buildTitle(context, context.ccTextTheme.titleLarge, TextAlign.center),
        if (subtitle != null) ...[
          const CcSpaceSM(),
          _buildSubtitle(context, TextAlign.center),
        ],
      ],
    );
    if (trailing == null) return column;
    return Stack(
      children: [
        column,
        Positioned(top: 0, right: 0, child: trailing!),
      ],
    );
  }

  Widget _buildCompact(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          _buildIcon(context, _smallCircle, 20),
          const CcSpaceMD(),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTitle(
                context,
                context.ccTextTheme.titleMedium,
                TextAlign.start,
              ),
              if (subtitle != null) _buildSubtitle(context, TextAlign.start),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _buildIcon(BuildContext context, double circle, double iconSize) {
    final scheme = context.ccColorScheme;
    final hasDark = scheme.brightness == Brightness.dark;
    final size = context.respDim(circle);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // A step lighter than the sheet in the dark theme.
        color: Color.alphaBlend(
          scheme.onSurface.withValues(alpha: hasDark ? 0.08 : 0),
          scheme.surface,
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.12),
            blurRadius: context.respDim(18),
            offset: Offset(0, context.respDim(6)),
          ),
        ],
      ),
      child: Icon(
        icon,
        size: context.respIconSize(baseSize: iconSize),
        color: accent ?? CcSheetTheme.of(context).accent,
      ),
    );
  }

  Widget _buildTitle(BuildContext context, TextStyle? style, TextAlign align) {
    return Text(
      title,
      maxLines: titleMaxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: style?.copyWith(
        color: context.ccColorScheme.onSurface,
        fontWeight: CcTypographyParams.bold,
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context, TextAlign align) {
    return Text(
      subtitle!,
      textAlign: align,
      style: context.ccTextTheme.bodyMedium?.copyWith(
        color: context.ccColorScheme.onSurfaceVariant,
        height: 1.5,
      ),
    );
  }
}
