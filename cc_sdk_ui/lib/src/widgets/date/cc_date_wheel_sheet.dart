import 'dart:math';

import 'package:flutter/material.dart';

import '../../../export_cc_sdk_ui.dart';

/// Bottom sheet for picking a date between [firstDate] and [lastDate] on three
/// [CcHorizontalWheel]s: month, day, year. The header shows the selection.
/// Returns the date, or `null` when dismissed.
///
/// A month or day outside the range is faded; a combination that falls outside
/// moves to the nearest limit and shows [outOfRangeMessage].
///
/// ```dart
/// final date = await CcDateWheelSheet.show(
///   context,
///   initialDate: DateTime.now(),
///   firstDate: DateTime(2020),
///   lastDate: DateTime.now(),
///   monthLabelBuilder: (month) => shortMonthNames[month - 1],
/// );
/// ```
class CcDateWheelSheet extends StatefulWidget {
  const CcDateWheelSheet({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.monthLabelBuilder,
    this.titleBuilder,
    this.confirmLabel,
    this.outOfRangeMessage,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  /// The name of [month] (1–12) in the user's language.
  final String Function(int month) monthLabelBuilder;

  /// The header text; the short date of [MaterialLocalizations] by default.
  final String Function(DateTime date)? titleBuilder;

  /// See [CcWheelSheetFrame.confirmLabel].
  final String? confirmLabel;
  final String? outOfRangeMessage;

  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required String Function(int month) monthLabelBuilder,
    String Function(DateTime date)? titleBuilder,
    String? confirmLabel,
    String? outOfRangeMessage,
  }) {
    return CcAdaptiveBottomSheet.show<DateTime>(
      context: context,
      builder: (_) => CcDateWheelSheet(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        monthLabelBuilder: monthLabelBuilder,
        titleBuilder: titleBuilder,
        confirmLabel: confirmLabel,
        outOfRangeMessage: outOfRangeMessage,
      ),
    );
  }

  @override
  State<CcDateWheelSheet> createState() => _CcDateWheelSheetState();
}

class _CcDateWheelSheetState extends State<CcDateWheelSheet> {
  // Whole days: the time of the limits does not narrow the choice.
  late final DateTime _first = DateUtils.dateOnly(widget.firstDate);
  late final DateTime _last = DateUtils.dateOnly(widget.lastDate);
  late DateTime _date = _within(DateUtils.dateOnly(widget.initialDate));
  bool _hasMovedToLimit = false;

  DateTime _within(DateTime date) {
    if (date.isBefore(_first)) return _first;
    if (date.isAfter(_last)) return _last;
    return date;
  }

  void _select({int? year, int? month, int? day}) {
    final y = year ?? _date.year;
    final m = month ?? _date.month;
    // 31 becomes 30, 29 or 28 in a shorter month.
    final d = min(day ?? _date.day, DateUtils.getDaysInMonth(y, m));
    final wanted = DateTime(y, m, d);
    setState(() {
      _date = _within(wanted);
      _hasMovedToLimit = _date != wanted;
    });
  }

  bool _hasMonthInRange(int month) {
    final start = DateTime(_date.year, month);
    final end = DateTime(_date.year, month + 1, 0);
    return !start.isAfter(_last) && !end.isBefore(_first);
  }

  bool _hasDayInRange(int day) {
    final date = DateTime(_date.year, _date.month, day);
    return !date.isAfter(_last) && !date.isBefore(_first);
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.titleBuilder?.call(_date) ??
        MaterialLocalizations.of(context).formatShortDate(_date);
    return CcWheelSheetFrame(
      title: title,
      confirmLabel: widget.confirmLabel,
      message: _hasMovedToLimit ? widget.outOfRangeMessage : null,
      onConfirm: () => Navigator.of(context).pop(_date),
      wheels: [
        CcHorizontalWheel(
          selectedColor: CcSheetTheme.of(context).highlightText,
          itemCount: DateTime.monthsPerYear,
          labelBuilder: (index) => widget.monthLabelBuilder(index + 1),
          selectedIndex: _date.month - 1,
          onSelected: (index) => _select(month: index + 1),
          hasEnabledAt: (index) => _hasMonthInRange(index + 1),
        ),
        CcHorizontalWheel(
          selectedColor: CcSheetTheme.of(context).highlightText,
          itemCount: DateUtils.getDaysInMonth(_date.year, _date.month),
          labelBuilder: (index) => '${index + 1}',
          selectedIndex: _date.day - 1,
          onSelected: (index) => _select(day: index + 1),
          hasEnabledAt: (index) => _hasDayInRange(index + 1),
        ),
        CcHorizontalWheel(
          selectedColor: CcSheetTheme.of(context).highlightText,
          itemCount: _last.year - _first.year + 1,
          labelBuilder: (index) => '${_first.year + index}',
          selectedIndex: _date.year - _first.year,
          onSelected: (index) => _select(year: _first.year + index),
        ),
      ],
    );
  }
}
