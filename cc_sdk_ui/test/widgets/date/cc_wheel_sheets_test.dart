import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _screen = Size(400, 900);

class _Result<T> {
  bool hasClosed = false;
  T? value;
}

Future<_Result<T>> _open<T>(
  WidgetTester tester,
  Future<T?> Function(BuildContext context) open,
) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final result = _Result<T>();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result.value = await open(context);
              result.hasClosed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

Finder _wheel(int index) => find.byType(CcHorizontalWheel).at(index);

Finder _choice(int wheel, String label) =>
    find.descendant(of: _wheel(wheel), matching: find.text(label));

/// How far the choice's centre is from its wheel's centre.
double _offCentre(WidgetTester tester, int wheel, String label) =>
    tester.getCenter(_choice(wheel, label)).dx -
    tester.getCenter(_wheel(wheel)).dx;

Color? _colourOf(WidgetTester tester, int wheel, String label) =>
    tester.widget<Text>(_choice(wheel, label)).style?.color;

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.byType(CcSubmitButton));
  await tester.pumpAndSettle();
}

void main() {
  Future<_Result<int>> openYear(WidgetTester tester, {int initial = 2001}) =>
      _open<int>(
        tester,
        (context) => CcYearWheelSheet.show(
          context,
          title: 'Year',
          initialYear: initial,
          firstYear: 1956,
          lastYear: 2016,
        ),
      );

  group('CcYearWheelSheet', () {
    testWidgets('opens centred on the initial year, in the primary colour', (
      tester,
    ) async {
      await openYear(tester);

      expect(_offCentre(tester, 0, '2001'), closeTo(0, 0.5));
      final primary = Theme.of(tester.element(_wheel(0))).colorScheme.primary;
      expect(_colourOf(tester, 0, '2001'), primary);
      expect(_colourOf(tester, 0, '2000'), isNot(primary));
    });

    testWidgets('a fling runs several years and rests on a whole one', (
      tester,
    ) async {
      final result = await openYear(tester);

      await tester.fling(_wheel(0), const Offset(200, 0), 1500);
      await tester.pumpAndSettle();
      await _confirm(tester);

      expect(result.value, lessThan(1998));
    });

    testWidgets('after a fling the picked year is centred', (tester) async {
      await openYear(tester);

      await tester.fling(_wheel(0), const Offset(150, 0), 900);
      await tester.pumpAndSettle();

      final primary = Theme.of(tester.element(_wheel(0))).colorScheme.primary;
      final picked = tester
          .widgetList<Text>(
            find.descendant(of: _wheel(0), matching: find.byType(Text)),
          )
          .singleWhere((text) => text.style?.color == primary);
      expect(_offCentre(tester, 0, picked.data!), closeTo(0, 0.5));
    });

    testWidgets('a tap picks the neighbour', (tester) async {
      final result = await openYear(tester);

      await tester.tap(_choice(0, '2002'));
      await tester.pumpAndSettle();
      expect(_offCentre(tester, 0, '2002'), closeTo(0, 0.5));
      await _confirm(tester);

      expect(result.value, 2002);
    });

    testWidgets('both end years reach the centre', (tester) async {
      await openYear(tester, initial: 2016);
      expect(_offCentre(tester, 0, '2016'), closeTo(0, 0.5));
    });

    testWidgets('dismissing returns nothing', (tester) async {
      final result = await openYear(tester);

      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();

      expect(result.hasClosed, isTrue);
      expect(result.value, isNull);
    });
  });

  group('CcDateWheelSheet', () {
    Future<_Result<DateTime>> openDate(WidgetTester tester, DateTime initial) =>
        _open<DateTime>(
          tester,
          (context) => CcDateWheelSheet.show(
            context,
            initialDate: initial,
            firstDate: DateTime(2025, 6, 15),
            lastDate: DateTime(2026, 3, 31, 18),
            monthLabelBuilder: (month) => 'M$month',
            titleBuilder: (date) => '${date.year}-${date.month}-${date.day}',
            outOfRangeMessage: 'out of range',
          ),
        );

    testWidgets('month, day and year, each centred', (tester) async {
      await openDate(tester, DateTime(2026, 1, 31, 9));

      expect(_offCentre(tester, 0, 'M1'), closeTo(0, 0.5));
      expect(_offCentre(tester, 1, '31'), closeTo(0, 0.5));
      expect(_offCentre(tester, 2, '2026'), closeTo(0, 0.5));
      expect(find.text('2026-1-31', findRichText: true), findsOneWidget);
    });

    testWidgets(
      'invalid calendar date (e.g. Feb 31) keeps day and disables confirm',
      (tester) async {
        final result = await openDate(tester, DateTime(2026, 1, 31));

        await tester.tap(_choice(0, 'M2'));
        await tester.pumpAndSettle();
        expect(_offCentre(tester, 1, '31'), closeTo(0, 0.5));
        expect(
          tester.widget<CcSubmitButton>(find.byType(CcSubmitButton)).hasEnabled,
          isFalse,
        );
        await _confirm(tester);
        expect(result.hasClosed, isFalse);

        // Switching back to Jan (31 days, in range) re-enables confirm.
        await tester.tap(_choice(0, 'M1'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<CcSubmitButton>(find.byType(CcSubmitButton)).hasEnabled,
          isTrue,
        );
        await _confirm(tester);
        expect(result.value, DateTime(2026, 1, 31));
      },
    );

    testWidgets('rolling past a limit disables confirm and shows message', (
      tester,
    ) async {
      final result = await openDate(tester, DateTime(2025, 12, 20));

      // December 2026 is after the last date (2026-03-31).
      await tester.tap(_choice(2, '2026'));
      await tester.pumpAndSettle();
      expect(find.text('out of range'), findsOneWidget);
      expect(
        tester.widget<CcSubmitButton>(find.byType(CcSubmitButton)).hasEnabled,
        isFalse,
      );
      await _confirm(tester);
      expect(result.hasClosed, isFalse);
    });

    testWidgets('hides the year wheel when range stays within a single year', (
      tester,
    ) async {
      await _open<DateTime>(
        tester,
        (context) => CcDateWheelSheet.show(
          context,
          initialDate: DateTime(2026, 11, 15),
          firstDate: DateTime(2026, 8, 15),
          lastDate: DateTime(2026, 11, 15),
          monthLabelBuilder: (month) => 'M$month',
        ),
      );

      expect(find.byType(CcHorizontalWheel), findsNWidgets(2));
    });

    testWidgets('disables confirm while a wheel is still scrolling', (
      tester,
    ) async {
      await openDate(tester, DateTime(2026, 1, 15));

      final gesture = await tester.startGesture(tester.getCenter(_wheel(1)));
      await gesture.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(
        tester.widget<CcSubmitButton>(find.byType(CcSubmitButton)).hasEnabled,
        isFalse,
      );

      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.widget<CcSubmitButton>(find.byType(CcSubmitButton)).hasEnabled,
        isTrue,
      );
    });
  });
}
