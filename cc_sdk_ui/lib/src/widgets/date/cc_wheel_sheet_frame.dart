import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// The frame of a bottom sheet that picks with [CcHorizontalWheel]s: a
/// [CcSpotlightSheetFrame] with each wheel on a band of its wash, and one
/// confirm button. Dismissing the sheet is the way to cancel.
///
/// ```dart
/// CcWheelSheetFrame(
///   title: 'Pick a year',
///   wheels: [CcHorizontalWheel(...)],
///   onConfirm: () => Navigator.of(context).pop(year),
/// )
/// ```
class CcWheelSheetFrame extends StatelessWidget {
  const CcWheelSheetFrame({
    super.key,
    required this.title,
    required this.wheels,
    required this.onConfirm,
    this.hasConfirmEnabled = true,
    this.confirmLabel,
    this.message,
    this.spotlight,
  });

  final String title;
  final List<Widget> wheels;
  final VoidCallback onConfirm;
  final bool hasConfirmEnabled;

  /// Defaults to the OK label of [MaterialLocalizations].
  final String? confirmLabel;

  /// A short note under the wheels, for example why a choice was refused.
  final String? message;

  /// The icon, colours and description; a calendar in the [CcSheetTheme]
  /// accent when null.
  final CcSheetSpotlight? spotlight;

  @override
  Widget build(BuildContext context) {
    final highlight =
        spotlight ??
        CcSheetSpotlight(
          icon: Icons.calendar_month_rounded,
          color: CcSheetTheme.of(context).accent,
        );
    return CcSpotlightSheetFrame(
      title: title,
      spotlight: highlight,
      child: _buildControls(context, highlight.color),
    );
  }

  /// The wheels, the note and the confirm button.
  Widget _buildControls(BuildContext context, Color accent) {
    final scheme = context.ccColorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, wheel) in wheels.indexed) ...[
          if (index > 0) const CcSpaceSM(),
          DecoratedBox(
            decoration: _bandDecoration(context, accent),
            child: wheel,
          ),
        ],
        if (message != null) ...[
          const CcSpaceSM(),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: context.ccTextTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const CcSpaceLG(),
        CcSubmitButton(
          text: confirmLabel ?? MaterialLocalizations.of(context).okButtonLabel,
          hasSubmitting: false,
          hasEnabled: hasConfirmEnabled,
          onTap: onConfirm,
          activeColor: scheme.primary,
          // The floating sheet is narrow already: the button fills it.
          widthFactor: 1,
          height: context.respDim(44),
        ),
      ],
    );
  }

  /// Colour only: the wash of the sheet.
  BoxDecoration _bandDecoration(BuildContext context, Color accent) {
    final scheme = context.ccColorScheme;
    return BoxDecoration(
      borderRadius: context.brLg,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          CcSheetTheme.washStart(scheme, accent),
          CcSheetTheme.washEnd(scheme, accent),
        ],
      ),
    );
  }
}
