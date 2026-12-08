import 'package:flutter/material.dart';

import '../../core/config/theme/cc_icon_pack.dart';
import '../icon/cc_pack_icon.dart';

/// A Material [Checkbox] that a visual style can redraw: with a [CcIconPack]
/// in the theme, the box is the pack's `check_box_rounded` /
/// `check_box_outline_blank_rounded` artwork, in the same 18 dp box and with
/// the same tap target; with no pack it is the plain [Checkbox].
///
/// ```dart
/// CcPackCheckbox(value: hasAgreed, onChanged: (v) => setState(() => ...))
/// ```
class CcPackCheckbox extends StatelessWidget {
  const CcPackCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.isError = false,
    this.shape,
    this.materialTapTargetSize,
  });

  final bool value;

  /// Null disables the box.
  final ValueChanged<bool?>? onChanged;
  final Color? activeColor;
  final bool isError;
  final OutlinedBorder? shape;
  final MaterialTapTargetSize? materialTapTargetSize;

  /// The box Material paints inside its tap target.
  static const double _boxSize = 18;

  /// The glyph size whose box matches [_boxSize].
  static const double _glyphSize = 22;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.extension<CcIconPack>() == null) {
      return Checkbox(
        value: value,
        onChanged: onChanged,
        activeColor: activeColor,
        isError: isError,
        shape: shape,
        materialTapTargetSize: materialTapTargetSize,
      );
    }

    final scheme = theme.colorScheme;
    final hasEnabled = onChanged != null;
    final color = isError
        ? scheme.error
        : value
        ? activeColor ?? scheme.primary
        : scheme.onSurfaceVariant;
    final shrinkWrap =
        (materialTapTargetSize ?? theme.materialTapTargetSize) ==
        MaterialTapTargetSize.shrinkWrap;
    final target = shrinkWrap ? _boxSize : kMinInteractiveDimension;

    return Semantics(
      checked: value,
      enabled: hasEnabled,
      child: InkResponse(
        onTap: hasEnabled ? () => onChanged!(!value) : null,
        radius: kMinInteractiveDimension / 2,
        child: SizedBox.square(
          dimension: target,
          child: Center(
            child: OverflowBox(
              maxWidth: _glyphSize,
              maxHeight: _glyphSize,
              child: CcPackIcon(
                value
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: _glyphSize,
                color: hasEnabled ? color : color.withValues(alpha: 0.38),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
