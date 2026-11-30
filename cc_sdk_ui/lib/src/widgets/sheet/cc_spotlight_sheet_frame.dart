import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// A sheet that introduces one thing: a [CcSheetCard] with the [spotlight] icon,
/// the title, its description and the [child] as one surface. Scrolls when the
/// window is too short.
///
/// ```dart
/// CcSpotlightSheetFrame(
///   title: 'Instant payout',
///   spotlight: CcSheetSpotlight(icon: Icons.bolt, color: accent),
///   child: confirmButton,
/// )
/// ```
class CcSpotlightSheetFrame extends StatelessWidget {
  const CcSpotlightSheetFrame({
    super.key,
    required this.title,
    required this.spotlight,
    required this.child,
  });

  final String title;
  final CcSheetSpotlight spotlight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = context.respPadding(CcPaddingParams.PAGE_MD);
    return SingleChildScrollView(
      child: CcSheetCard(
        accent: spotlight.color,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CcSheetHeader(
              title: title,
              subtitle: spotlight.description,
              icon: spotlight.icon,
              accent: spotlight.color,
              compact: false,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(side, 0, side, side),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
