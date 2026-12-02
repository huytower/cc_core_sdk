import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// The faintly tinted, rounded card that holds a form's fields. On wide
/// windows it stops at the content width ([CcContentPadding]); carousels
/// inside it scroll within the card.
///
/// ```dart
/// CcFormCard(child: Column(children: [nameField, noteField]))
/// ```
class CcFormCard extends StatelessWidget {
  const CcFormCard({
    super.key,
    required this.child,
    this.bleedCoverEnd = false,
  });

  final Widget child;

  /// On a flip phone cover the card runs to the screen edge (see
  /// [CcContentPadding.bleedEnd]); wrap its text and controls in
  /// [CcContentPadding] to keep them clear of the status column.
  final bool bleedCoverEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = context.ccColorScheme;
    return CcContentPadding(
      bleedEnd: bleedCoverEnd,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withAlpha(5),
          borderRadius: context.brLg,
          border: Border.all(
            color: scheme.onSurface.withValues(alpha: 0.01),
            width: context.respDim(1),
          ),
        ),
        child: CcPadding(child, 6, 12, 12, 6),
      ),
    );
  }
}
