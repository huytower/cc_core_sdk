import 'package:flutter/material.dart';

import '../../core/config/tokens/cc_border_radius.dart';
import '../../core/extensions/cc_context_extension.dart';
import '../../core/extensions/common/cc_responsive_extension.dart';
import '../button/cc_bouncing.dart';
import '../icon/cc_pack_icon.dart';
import '../space/cc_space.dart';
import '../text/cc_text.dart';

/// A tappable, dismissible tinted-background suggestion row — icon + one-line
/// label + optional trailing "×" — used across "prefill on tap" AI-suggestion
/// affordances (a previous choice, a nearby match, an estimate, etc.).
///
/// This component is project-blind and state-agnostic.
///
/// Usage:
/// ```dart
/// CcSuggestionChip(
///   label: 'Like last time: Coffee',
///   accentColor: context.ccColorScheme.tertiary,
///   onTap: applySuggestion,
///   onDismiss: dismissSuggestion,
/// )
/// ```
class CcSuggestionChip extends StatelessWidget {
  const CcSuggestionChip({
    super.key,
    required this.label,
    required this.accentColor,
    this.icon = Icons.auto_awesome,
    this.onTap,
    this.onDismiss,
  });

  final String label;
  final Color accentColor;
  final IconData icon;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return CcBouncing(
      onTap: onTap,
      borderRadius: context.brXs,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.respDim(6),
          vertical: context.respDim(6),
        ),
        decoration: BoxDecoration(
          color: accentColor.withAlpha(80),
          borderRadius: context.brXs,
        ),
        child: Row(
          children: [
            CcPackIcon(
              icon,
              size: context.respIconSize(baseSize: 16),
              color: context.ccColorScheme.onPrimary,
            ),
            const CcSpaceSM(),
            Expanded(
              child: CcText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textStyle: context.ccTextTheme.labelMedium?.copyWith(
                  color: context.ccColorScheme.onPrimary,
                ),
              ),
            ),
            if (onDismiss != null)
              CcBouncing(
                onTap: onDismiss,
                borderRadius: context.brXs,
                useDebounce: true,
                child: CcPackIcon(
                  Icons.close,
                  size: context.respIconSize(baseSize: 16),
                  color: context.ccColorScheme.onPrimary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
