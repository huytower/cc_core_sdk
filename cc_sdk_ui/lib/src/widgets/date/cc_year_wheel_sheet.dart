import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// Bottom sheet for picking one year from [firstYear]–[lastYear] on a
/// [CcHorizontalWheel], opened on [initialYear]. Returns the year, or `null`
/// when dismissed. A [spotlight] draws the sheet highlighted, see
/// [CcWheelSheetFrame].
///
/// ```dart
/// final year = await CcYearWheelSheet.show(
///   context,
///   title: 'Your birth year',
///   initialYear: 1995,
///   firstYear: 1950,
///   lastYear: 2015,
/// );
/// ```
class CcYearWheelSheet extends StatefulWidget {
  const CcYearWheelSheet({
    super.key,
    required this.title,
    required this.initialYear,
    required this.firstYear,
    required this.lastYear,
    this.confirmLabel,
    this.spotlight,
  });

  final String title;
  final int initialYear;
  final int firstYear;
  final int lastYear;

  /// See [CcWheelSheetFrame.confirmLabel].
  final String? confirmLabel;

  /// See [CcWheelSheetFrame.spotlight].
  final CcSheetSpotlight? spotlight;

  static Future<int?> show(
    BuildContext context, {
    required String title,
    required int initialYear,
    required int firstYear,
    required int lastYear,
    String? confirmLabel,
    CcSheetSpotlight? spotlight,
  }) {
    return CcAdaptiveBottomSheet.show<int>(
      context: context,
      builder: (_) => CcYearWheelSheet(
        title: title,
        initialYear: initialYear,
        firstYear: firstYear,
        lastYear: lastYear,
        confirmLabel: confirmLabel,
        spotlight: spotlight,
      ),
    );
  }

  @override
  State<CcYearWheelSheet> createState() => _CcYearWheelSheetState();
}

class _CcYearWheelSheetState extends State<CcYearWheelSheet> {
  late int _year = widget.initialYear.clamp(widget.firstYear, widget.lastYear);

  @override
  Widget build(BuildContext context) {
    return CcWheelSheetFrame(
      title: widget.title,
      confirmLabel: widget.confirmLabel,
      spotlight: widget.spotlight,
      onConfirm: () => Navigator.of(context).pop(_year),
      wheels: [
        CcHorizontalWheel(
          itemCount: widget.lastYear - widget.firstYear + 1,
          labelBuilder: (index) => '${widget.firstYear + index}',
          selectedIndex: _year - widget.firstYear,
          selectedColor:
              widget.spotlight?.textColor ??
              CcSheetTheme.of(context).highlightText,
          onSelected: (index) =>
              setState(() => _year = widget.firstYear + index),
        ),
      ],
    );
  }
}
