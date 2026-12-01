import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpAt(
  WidgetTester tester,
  double width, {
  String label = 'Date',
}) {
  tester.view.physicalSize = Size(width, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        // As in a form: a column that centres a child narrower than itself.
        body: Column(
          children: [
            CcQuickDateRow(
              label: label,
              todayLabel: 'Today',
              yesterdayLabel: 'Yesterday',
              selectedDate: DateTime.now(),
              onDateSelected: (_) {},
              activeColor: Colors.green,
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('label and buttons share one line, end to end', (tester) async {
    await _pumpAt(tester, 420);

    final label = find.text('Date');
    final today = find.text('Today', findRichText: true);
    final calendar = find.byIcon(Icons.calendar_month);
    expect(tester.getCenter(label).dy, tester.getCenter(today).dy);
    expect(tester.getTopLeft(label).dx, 0);
    expect(tester.getTopRight(calendar).dx, 420);
  });

  testWidgets('too narrow for one line: the buttons wrap', (tester) async {
    const label = 'A rather long date label';
    await _pumpAt(tester, 340, label: label);

    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.text('Today', findRichText: true)).dy,
      greaterThan(tester.getCenter(find.text(label)).dy),
    );
  });

  testWidgets('today / yesterday / calendar call back', (tester) async {
    final picked = <DateTime>[];
    var calendarTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CcQuickDateRow(
            label: 'Date',
            todayLabel: 'Today',
            yesterdayLabel: 'Yesterday',
            selectedDate: DateTime.now(),
            onDateSelected: picked.add,
            onCalendarTap: () => calendarTaps++,
            activeColor: Colors.green,
          ),
        ),
      ),
    );

    expect(find.text('Date', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Today', findRichText: true));
    await tester.tap(find.text('Yesterday', findRichText: true));
    await tester.tap(find.byIcon(Icons.calendar_month));
    await tester.pumpAndSettle();

    final today = DateTime.now();
    expect(DateUtils.isSameDay(picked[0], today), isTrue);
    expect(
      DateUtils.isSameDay(picked[1], today.subtract(const Duration(days: 1))),
      isTrue,
    );
    expect(calendarTaps, 1);
  });
}
