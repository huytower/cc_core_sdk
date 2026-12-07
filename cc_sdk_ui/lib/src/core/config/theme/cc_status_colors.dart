import 'package:flutter/material.dart';

import '../tokens/cc_base_colors.dart';

/// The feedback colours (success, warning, error, info) of SDK widgets, set
/// once in the app's theme so a visual style can change them.
///
/// Without the extension the theme gets [CcStatusColors.standard], the
/// colours the SDK always used.
///
/// ```dart
/// ThemeData(extensions: [CcStatusColors.standard.copyWith(success: green)])
/// ```
@immutable
class CcStatusColors extends ThemeExtension<CcStatusColors> {
  const CcStatusColors({
    this.success = CcBaseColors.successGreen,
    this.warning = CcBaseColors.warningAmber,
    this.error = CcBaseColors.errorRed,
    this.info = CcBaseColors.infoBlue,
  });

  /// The colours the SDK used before they were themable.
  static const CcStatusColors standard = CcStatusColors();

  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  /// The theme's status colours, or [standard] when the app registers none.
  static CcStatusColors of(BuildContext context) =>
      Theme.of(context).extension<CcStatusColors>() ?? standard;

  @override
  CcStatusColors copyWith({
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
  }) => CcStatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
  );

  @override
  CcStatusColors lerp(CcStatusColors? other, double t) {
    if (other == null) return this;
    return CcStatusColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
