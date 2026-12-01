import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _text(String text) => find.text(text, findRichText: true);

Future<T?> _openAndRun<T>(
  WidgetTester tester,
  Future<T?> Function(BuildContext context) open,
  Future<void> Function() interact,
) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  T? result;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await open(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await interact();
  await tester.pumpAndSettle();
  return result;
}

const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

void main() {
  testWidgets('year picker: tap a year, OK returns it', (tester) async {
    final year = await _openAndRun<int>(
      tester,
      (context) => CcYearPickerSheet.show(
        context,
        title: 'Birth year',
        initialYear: 2000,
        firstYear: 1990,
        lastYear: 2010,
      ),
      () async {
        expect(_text('Birth year'), findsOneWidget);
        await tester.tap(_text('2001'));
        await tester.pump();
        await tester.tap(_text('OK'));
      },
    );
    expect(year, 2001);
  });

  testWidgets('year picker: Cancel returns null', (tester) async {
    final year = await _openAndRun<int>(
      tester,
      (context) => CcYearPickerSheet.show(
        context,
        title: 'Birth year',
        initialYear: 2000,
        firstYear: 1990,
        lastYear: 2010,
      ),
      () => tester.tap(_text('Cancel')),
    );
    expect(year, isNull);
  });

  Future<int?> pickWeekday(
    WidgetTester tester,
    int initial,
    Future<void> Function() interact,
  ) => _openAndRun<int>(
    tester,
    (context) => CcWeekdayPickerSheet.show(
      context,
      title: 'Check day',
      weekdayNames: _names,
      initialWeekday: initial,
      confirmLabel: 'Select',
    ),
    interact,
  );

  testWidgets('weekday picker: opens on the day, Sunday is 7', (tester) async {
    final day = await pickWeekday(tester, DateTime.saturday, () async {
      expect(find.byType(CcHorizontalWheel), findsOneWidget);
      expect(
        tester.getCenter(find.text('Sat')).dx,
        closeTo(tester.getCenter(find.byType(CcHorizontalWheel)).dx, 0.5),
      );
      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      await tester.tap(_text('Select'));
    });
    expect(day, DateTime.sunday);
  });

  testWidgets('weekday picker: a swipe changes the day', (tester) async {
    final day = await pickWeekday(tester, DateTime.monday, () async {
      await tester.fling(
        find.byType(CcHorizontalWheel),
        const Offset(-150, 0),
        600,
      );
      await tester.pumpAndSettle();
      await tester.tap(_text('Select'));
    });
    expect(day, greaterThan(DateTime.monday));
  });

  testWidgets('weekday picker: dismissing returns null', (tester) async {
    final day = await pickWeekday(
      tester,
      DateTime.monday,
      () => tester.tapAt(const Offset(200, 20)),
    );
    expect(day, isNull);
  });

  testWidgets('text input: save is off while blank, returns trimmed text', (
    tester,
  ) async {
    final text = await _openAndRun<String>(
      tester,
      (context) => CcTextInputSheet.show(
        context,
        title: 'Name',
        confirmLabel: 'Save',
        maxLength: 20,
      ),
      () async {
        await tester.tap(_text('Save'));
        await tester.pump();
        expect(find.byType(CcTextInputSheet), findsOneWidget);

        await tester.enterText(find.byType(TextField), '  Anna  ');
        await tester.pump();
        await tester.tap(_text('Save'));
      },
    );
    expect(text, 'Anna');
  });
}
