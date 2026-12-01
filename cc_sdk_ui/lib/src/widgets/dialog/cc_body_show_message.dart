import 'package:flutter/material.dart';

import '../../core/config/tokens/cc_base_colors.dart';
import '../../core/extensions/cc_context_extension.dart';
import '../../core/extensions/common/cc_responsive_extension.dart';
import '../../widgets/space/cc_space.dart';
import '../button/cc_base_button.dart';
import '../sheet/cc_sheet_card.dart';
import 'cc_sheet_header.dart';

class CcBodyShowMessage extends StatelessWidget {
  final Widget child;
  final String title;
  final VoidCallback? onConfirm;
  final bool hasOnlyConfirm;
  final String? cancelText;
  final String? confirmText;
  final IconData icon;

  const CcBodyShowMessage({
    Key? key,
    required this.child,
    this.title = '',
    this.onConfirm,
    this.hasOnlyConfirm = false,
    this.cancelText,
    this.confirmText,
    this.icon = Icons.info_outline_rounded,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) => CcSheetCard(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        context.respPadding(25.0),
        0,
        context.respPadding(25.0),
        context.respPadding(20.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CcSheetHeader(title: title, icon: icon),
          child,
          const CcSpaceLG(),
          SizedBox(
            height: context.respIconSize(baseSize: 40.0),
            child: Row(
              children: [
                if (!hasOnlyConfirm) ...[
                  Expanded(
                    child: CcBaseButton.bouncing(
                      onTap: () => Navigator.of(context).pop(false),
                      // A surface pair that stays readable in both themes
                      // (`outline` is light grey, even in dark mode).
                      textColor: context.ccColorScheme.onSurface,
                      title:
                          cancelText ??
                          MaterialLocalizations.of(context).cancelButtonLabel,
                      backgroundColor: [
                        context.ccColorScheme.surfaceContainerHighest,
                        context.ccColorScheme.surfaceContainerHighest,
                      ],
                    ),
                  ),
                  const CcSpaceSM(),
                ],
                Expanded(
                  child: CcBaseButton.bouncing(
                    onTap: onConfirm,
                    textColor: CcBaseColors.white100,
                    title: confirmText ?? 'OK',
                    backgroundColor: [
                      context.ccColorScheme.primary,
                      context.ccColorScheme.primary,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
