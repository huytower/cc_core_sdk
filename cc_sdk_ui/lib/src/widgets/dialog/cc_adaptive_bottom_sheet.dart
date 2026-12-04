import 'package:flutter/material.dart';

import '../../core/layout/cc_window_size_class.dart';
import '../sheet/cc_sheet_flush_bottom.dart';
import 'cc_picker_sheet_frame.dart';

/// A modal bottom sheet that stays a sensible size on tablets.
///
/// Phones (window < 600 dp) get the normal full-width sheet. From a small
/// tablet up, Material's default 640 dp cap is too wide for short, list-like
/// sheets, so the sheet is narrowed to `tabletMaxWidth` and centred. Pass a
/// larger `tabletMaxWidth` for sheets that lay content out in columns.
///
/// Defaults suit sheets whose content draws its own surface (transparent
/// background, kept clear of the system bars). Pass `backgroundColor: null` to
/// use the theme's sheet colour.
///
/// ```dart
/// final picked = await CcAdaptiveBottomSheet.show<int>(
///   context: context,
///   builder: (_) => const MyPickerSheet(),
/// );
/// ```
abstract final class CcAdaptiveBottomSheet {
  /// Default width of the sheet from a small tablet up.
  static const double defaultTabletMaxWidth = 480;

  /// Shows [builder] in a modal bottom sheet (see the class doc).
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    double tabletMaxWidth = defaultTabletMaxWidth,
    Color? backgroundColor = Colors.transparent,
    Color? barrierColor,
    ShapeBorder? shape,
    bool hasScrollControlled = true,
    bool hasDismissible = true,
    bool hasDrag = true,
    bool hasSafeArea = true,
  }) {
    final box = _boxFor(context);
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: hasScrollControlled,
      // The box is centred on the whole screen, so no SafeArea narrows it.
      useSafeArea: hasSafeArea && box == null,
      isDismissible: hasDismissible,
      enableDrag: hasDrag,
      backgroundColor: backgroundColor,
      barrierColor: barrierColor,
      shape: shape,
      constraints: box == null
          ? constraintsFor(context, tabletMaxWidth: tabletMaxWidth)
          : BoxConstraints(maxWidth: box.width, maxHeight: box.height),
      // A sheet caps its own height at a share of the window: make that share
      // the box, so it fits and keeps its bottom edge in view.
      builder: box == null
          ? builder
          : (sheetContext) {
              final media = MediaQuery.of(sheetContext);
              return MediaQuery(
                data: media.copyWith(
                  size: Size(
                    media.size.width,
                    box.height / CcPickerSheetFrame.maxHeightFactor,
                  ),
                  // The box is already clear of the side insets, and rests on the
                  // bottom edge (the card keeps clear of the bar inside): a
                  // SafeArea in the sheet must not pad it a second time.
                  padding: media.padding.copyWith(left: 0, right: 0, bottom: 0),
                  viewPadding: media.viewPadding.copyWith(
                    left: 0,
                    right: 0,
                    bottom: 0,
                  ),
                ),
                child: CcSheetFlushBottom(
                  bottomInset: media.padding.bottom,
                  child: builder(sheetContext),
                ),
              );
            },
    );
  }

  /// The width cap [show] applies: `tabletMaxWidth` from a small tablet up,
  /// none (Material's default) on phones.
  static BoxConstraints? constraintsFor(
    BuildContext context, {
    double tabletMaxWidth = defaultTabletMaxWidth,
  }) {
    final hasTablet = CcWindowSizeClass.of(
      context,
    ).hasAtLeast(CcWindowSizeClass.medium);
    return hasTablet ? BoxConstraints(maxWidth: tabletMaxWidth) : null;
  }

  /// Share of the window a sheet may take on a flip phone cover (width) and on
  /// a foldable's unfolded screen (width), and of their height. The cover is short:
  /// it gives a sheet nearly all of it, so the submit button stays in view.
  static const double coverWidthShare = 0.9;
  static const double foldWidthShare = 0.3;
  static const double coverHeightShare = 0.9;
  static const double foldHeightShare = 0.6;

  /// The largest box a sheet may fill, or null where the usual bottom sheet
  /// applies. On a flip phone's cover (a status column down its right side)
  /// and on a foldable's unfolded screen (a fold or hinge in
  /// `displayFeatures`) a sheet is a box centred across the screen
  /// that still rises from its bottom, not a panel across it. Read from the view: the caller may sit below a
  /// SafeArea that consumed the inset.
  static Size? _boxFor(BuildContext context) {
    final media = MediaQuery.of(context);
    final padding = MediaQueryData.fromView(View.of(context)).padding;
    final hasCover = padding.left == 0 && padding.right > 0;
    final hasFold =
        media.displayFeatures.isNotEmpty &&
        CcWindowSizeClass.of(context).hasAtLeast(CcWindowSizeClass.medium);
    if (!hasCover && !hasFold) return null;
    final share = hasCover ? coverWidthShare : foldWidthShare;
    final heightShare = hasCover ? coverHeightShare : foldHeightShare;
    return Size(media.size.width * share, media.size.height * heightShare);
  }
}
