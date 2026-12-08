import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';

/// A square check box. With a [CcIconPack] in the theme the box is the
/// pack's check box artwork, in the same box.
class CcCheckBox extends StatelessWidget {
  const CcCheckBox({
    super.key,
    required this.hasChecked,
    required this.onChanged,
    this.interactionType = CcInteractionType.bounce,
    this.useDebounce = true,
    this.checkedColor,
    this.uncheckedBorderColor,
  });

  final bool hasChecked;
  final ValueChanged<bool> onChanged;
  final CcInteractionType interactionType;
  final bool useDebounce;
  final Color? checkedColor;
  final Color? uncheckedBorderColor;

  @override
  Widget build(BuildContext context) {
    final effectiveCheckedColor = checkedColor ?? context.ccColorScheme.primary;
    final effectiveUncheckedBorderColor =
        uncheckedBorderColor ?? context.ccColorScheme.outline;
    final box = context.respIconSize(baseSize: 18.0);
    final hasPack = Theme.of(context).extension<CcIconPack>() != null;
    final baseContent = hasPack
        ? SizedBox.square(
            dimension: box,
            child: OverflowBox(
              maxWidth: box * 22 / 18,
              maxHeight: box * 22 / 18,
              child: CcPackIcon(
                hasChecked
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: box * 22 / 18,
                color: hasChecked
                    ? effectiveCheckedColor
                    : effectiveUncheckedBorderColor,
              ),
            ),
          )
        : _buildBox(
            context,
            effectiveCheckedColor,
            effectiveUncheckedBorderColor,
          );

    if (interactionType == CcInteractionType.none) {
      return baseContent;
    }

    return CcInteractionWrapper(
      onTap: () => onChanged(!hasChecked),
      useDebounce: useDebounce,
      hasBouncing: interactionType == CcInteractionType.bounce,
      child: baseContent,
    );
  }

  Widget _buildBox(
    BuildContext context,
    Color effectiveCheckedColor,
    Color effectiveUncheckedBorderColor,
  ) {
    return Container(
      width: context.respIconSize(baseSize: 18.0),
      height: context.respIconSize(baseSize: 18.0),
      decoration: BoxDecoration(
        color: hasChecked ? effectiveCheckedColor : Colors.transparent,
        border: Border.all(
          color: hasChecked
              ? effectiveCheckedColor
              : effectiveUncheckedBorderColor,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(CcCircularParams.RADIUS_XS),
      ),
      child: hasChecked
          ? CcPackIcon(
              Icons.check,
              size: context.respIconSize(baseSize: 16.0),
              color: context.ccColorScheme.onPrimary,
            )
          : null,
    );
  }
}
