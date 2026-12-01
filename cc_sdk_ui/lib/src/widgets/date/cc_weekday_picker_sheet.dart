import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// Bottom sheet for picking a day of the week on a [CcHorizontalWheel], Monday
/// first, opened on [initialWeekday]. Returns the weekday as
/// [DateTime.monday] (1) ... [DateTime.sunday] (7), or `null` when dismissed.
///
/// [weekdayNames] are the seven names, Monday first, already translated
/// (Flutter only ships one-letter names, and this package has no `intl`).
/// A [spotlight] draws the sheet highlighted, see [CcWheelSheetFrame].
///
/// ```dart
/// final day = await CcWeekdayPickerSheet.show(
///   context,
///   title: 'Weekly check day',
///   weekdayNames: names,
///   initialWeekday: DateTime.sunday,
/// );
/// ```
class CcWeekdayPickerSheet extends StatefulWidget {
  const CcWeekdayPickerSheet({
    super.key,
    required this.title,
    required this.weekdayNames,
    required this.initialWeekday,
    this.confirmLabel,
    this.spotlight,
  }) : assert(weekdayNames.length == DateTime.daysPerWeek);

  final String title;
  final List<String> weekdayNames;
  final int initialWeekday;

  /// See [CcWheelSheetFrame.confirmLabel].
  final String? confirmLabel;

  /// See [CcWheelSheetFrame.spotlight].
  final CcSheetSpotlight? spotlight;

  static Future<int?> show(
    BuildContext context, {
    required String title,
    required List<String> weekdayNames,
    required int initialWeekday,
    String? confirmLabel,
    CcSheetSpotlight? spotlight,
  }) {
    return CcAdaptiveBottomSheet.show<int>(
      context: context,
      builder: (_) => CcWeekdayPickerSheet(
        title: title,
        weekdayNames: weekdayNames,
        initialWeekday: initialWeekday,
        confirmLabel: confirmLabel,
        spotlight: spotlight,
      ),
    );
  }

  @override
  State<CcWeekdayPickerSheet> createState() => _CcWeekdayPickerSheetState();
}

class _CcWeekdayPickerSheetState extends State<CcWeekdayPickerSheet> {
  late int _weekday = widget.initialWeekday.clamp(
    DateTime.monday,
    DateTime.sunday,
  );

  @override
  Widget build(BuildContext context) {
    return CcWheelSheetFrame(
      title: widget.title,
      confirmLabel: widget.confirmLabel,
      spotlight: widget.spotlight,
      onConfirm: () => Navigator.of(context).pop(_weekday),
      wheels: [
        CcHorizontalWheel(
          itemCount: DateTime.daysPerWeek,
          labelBuilder: (index) => widget.weekdayNames[index],
          selectedIndex: _weekday - DateTime.monday,
          selectedColor:
              widget.spotlight?.textColor ??
              CcSheetTheme.of(context).highlightText,
          onSelected: (index) =>
              setState(() => _weekday = DateTime.monday + index),
        ),
      ],
    );
  }
}
