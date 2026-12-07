import 'package:flutter/material.dart';

import '../../core/config/theme/cc_shadow_token.dart';
import '../../core/config/tokens/cc_typography_params.dart';
import '../../core/extensions/cc_context_extension.dart';
import '../../core/extensions/common/cc_responsive_extension.dart';
import '../text/cc_text.dart';

/// Reusable circular badge counter widget for index / notification badge display.
class CcBadgeCounter extends StatelessWidget {
  const CcBadgeCounter({
    super.key,
    required this.count,
    this.backgroundColor,
    this.textColor,
    this.size,
    this.borderWidth,
    this.borderColor,
  });

  /// The number or value to display inside the badge counter.
  final int count;

  /// The background color of the badge. Defaults to [ColorScheme.error].
  final Color? backgroundColor;

  /// The text color of the badge count. Defaults to [ColorScheme.onError].
  final Color? textColor;

  /// Diameter size of the badge. Defaults to 22.
  final double? size;

  /// Optional border width around the badge.
  final double? borderWidth;

  /// Optional border color around the badge.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = context.ccColorScheme;
    final background = backgroundColor ?? scheme.error;
    final fg = textColor ?? scheme.onError;
    final dimension = size ?? context.respDim(22);

    return Container(
      width: dimension,
      height: dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: borderWidth != null && borderWidth! > 0
            ? Border.all(
                color: borderColor ?? scheme.surface,
                width: borderWidth!,
              )
            : null,
        boxShadow: context.themedShadow(
          const CcShadowToken(opacity: 0.2, blur: 3, offset: Offset(0, 1)),
          color: scheme.shadow,
        ),
      ),
      child: CcText(
        count.toString(),
        align: Alignment.center,
        textAlign: TextAlign.center,
        textStyle: context.ccTextTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: CcTypographyParams.bold,
          height: 1.0,
        ),
      ),
    );
  }
}
