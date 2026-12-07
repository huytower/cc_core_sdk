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
    this.futureDateMessage,
    this.invalidDateMessage,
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
  final String? futureDateMessage;
  final String? invalidDateMessage;

  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required String Function(int month) monthLabelBuilder,
    String Function(DateTime date)? titleBuilder,
    String? confirmLabel,
    String? outOfRangeMessage,
    String? futureDateMessage,
    String? invalidDateMessage,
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
        futureDateMessage: futureDateMessage,
        invalidDateMessage: invalidDateMessage,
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
  late final DateTime _initial = _within(
    DateUtils.dateOnly(widget.initialDate),
  );

  late int _year = _initial.year;
  late int _month = _initial.month;
  late int _day = _initial.day;

  /// Indices of wheels currently in motion (0 = month, 1 = day, 2 = year).
  final Set<int> _scrollingWheels = <int>{};

  bool get _hasMultipleYears => _last.year > _first.year;

  DateTime _within(DateTime date) {
    if (date.isBefore(_first)) return _first;
    if (date.isAfter(_last)) return _last;
    return date;
  }

  bool get _isValidCalendarDate =>
      _day >= 1 && _day <= DateUtils.getDaysInMonth(_year, _month);

  DateTime? get _selectedDate =>
      _isValidCalendarDate ? DateTime(_year, _month, _day) : null;

  bool get _isInRange {
    final date = _selectedDate;
    if (date == null) return false;
    return !date.isBefore(_first) && !date.isAfter(_last);
  }

  bool get _canConfirm =>
      _scrollingWheels.isEmpty && _isValidCalendarDate && _isInRange;

  void _select({int? year, int? month, int? day}) {
    setState(() {
      if (year != null) _year = year;
      if (month != null) _month = month;
      if (day != null) _day = day;
    });
  }

  void _onWheelScrolling(int wheelIndex, bool isScrolling) {
    final changed = isScrolling
        ? _scrollingWheels.add(wheelIndex)
        : _scrollingWheels.remove(wheelIndex);
    if (changed) setState(() {});
  }

  String? _statusMessage(DateTime? date) {
    if (date == null) return widget.invalidDateMessage;
    if (date.isBefore(_first)) return widget.outOfRangeMessage;
    if (date.isAfter(_last)) {
      return widget.futureDateMessage ?? widget.outOfRangeMessage;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final date = _selectedDate;
    final title = date != null
        ? (widget.titleBuilder?.call(date) ??
              MaterialLocalizations.of(context).formatShortDate(date))
        : '$_day ${widget.monthLabelBuilder(_month)}, $_year';
    return CcWheelSheetFrame(
      title: title,
      confirmLabel: widget.confirmLabel,
      hasConfirmEnabled: _canConfirm,
      message: _statusMessage(date),
      onConfirm: () {
        if (_canConfirm && date != null) {
          Navigator.of(context).pop(date);
        }
      },
      wheels: [
        CcHorizontalWheel(
          selectedColor: CcSheetTheme.of(context).highlightText,
          itemCount: DateTime.monthsPerYear,
          labelBuilder: (index) => widget.monthLabelBuilder(index + 1),
          selectedIndex: _month - 1,
          onSelected: (index) => _select(month: index + 1),
          onScrollingChanged: (scrolling) => _onWheelScrolling(0, scrolling),
        ),
        CcHorizontalWheel(
          selectedColor: CcSheetTheme.of(context).highlightText,
          itemCount: 31,
          labelBuilder: (index) => '${index + 1}',
          selectedIndex: _day - 1,
          onSelected: (index) => _select(day: index + 1),
          onScrollingChanged: (scrolling) => _onWheelScrolling(1, scrolling),
        ),
        if (_hasMultipleYears)
          CcHorizontalWheel(
            selectedColor: CcSheetTheme.of(context).highlightText,
            itemCount: _last.year - _first.year + 1,
            labelBuilder: (index) => '${_first.year + index}',
            selectedIndex: _year - _first.year,
            onSelected: (index) => _select(year: _first.year + index),
            onScrollingChanged: (scrolling) => _onWheelScrolling(2, scrolling),
          ),
      ],
    );
  }
}
