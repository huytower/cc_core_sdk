import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _accent = CcBaseColors.warningAmber;
const _deep = CcBaseColors.orange700;
const _spotlight = CcSheetSpotlight(
  icon: Icons.calendar_today_rounded,
  color: _accent,
  textColor: _deep,
  description: 'Pick the day you check your balances.',
);

Finder _text(String text) => find.text(text, findRichText: true);

void main() {
  int? picked;

  Future<void> open(
    WidgetTester tester, {
    CcSheetSpotlight? spotlight = _spotlight,
    Size window = const Size(400, 900),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    picked = null;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await CcWeekdayPickerSheet.show(
                context,
                title: 'Check day',
                weekdayNames: _names,
                initialWeekday: DateTime.wednesday,
                confirmLabel: 'Select',
                spotlight: spotlight,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Color? colorOf(WidgetTester tester, String label) =>
      tester.widget<Text>(find.text(label)).style?.color;

  testWidgets('icon, title, description and wheel on one floating sheet', (
    tester,
  ) async {
    await open(tester);

    expect(find.byType(CcSpotlightSheetFrame), findsOneWidget);
    expect(find.byType(CcPickerSheetFrame), findsNothing);
    expect(find.byIcon(Icons.calendar_today_rounded), findsOneWidget);
    expect(_text('Check day'), findsOneWidget);
    expect(_text('Pick the day you check your balances.'), findsOneWidget);

    // Clear of the screen edges.
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(CcSpotlightSheetFrame),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(card.left, greaterThan(0));
    expect(card.right, lessThan(400));
    expect(card.bottom, lessThan(900));

    await tester.tap(_text('Select'));
    await tester.pumpAndSettle();
    expect(picked, DateTime.wednesday);
  });

  testWidgets('the selected day takes the spotlight text colour', (
    tester,
  ) async {
    await open(tester);

    expect(colorOf(tester, 'Wed'), _deep);
    expect(colorOf(tester, 'Thu'), isNot(_deep));
  });

  testWidgets('the wheel band is colour only: no border', (tester) async {
    await open(tester);

    final band = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byType(CcHorizontalWheel),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = band.decoration as BoxDecoration;
    expect(decoration.gradient, isNotNull);
    expect(decoration.border, isNull);
    expect(decoration.boxShadow, isNull);
  });

  testWidgets('the year sheet takes the same spotlight', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => CcYearWheelSheet.show(
                context,
                title: 'Birth year',
                initialYear: 1995,
                firstYear: 1990,
                lastYear: 2000,
                spotlight: _spotlight,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(CcSpotlightSheetFrame), findsOneWidget);
    expect(colorOf(tester, '1995'), _deep);
    expect(colorOf(tester, '1996'), isNot(_deep));
  });

  testWidgets('without a spotlight a calendar highlights the wheel sheet', (
    tester,
  ) async {
    await open(tester, spotlight: null);

    expect(find.byType(CcSpotlightSheetFrame), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_rounded), findsOneWidget);
    // The theme has no CcSheetTheme: the primary colour stands in.
    final primary = Theme.of(
      tester.element(find.byType(CcHorizontalWheel)),
    ).colorScheme.primary;
    expect(colorOf(tester, 'Wed'), primary);
  });

  Future<void> pumpCard(
    WidgetTester tester,
    Widget child, {
    CcSheetTheme? theme,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: [?theme]),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('every picker frame is a card in the theme highlight', (
    tester,
  ) async {
    await pumpCard(
      tester,
      const CcPickerSheetFrame(
        title: 'Pick',
        icon: Icons.star_rounded,
        body: SizedBox(height: 40),
      ),
      theme: const CcSheetTheme(accent: _accent, highlightText: _deep),
    );

    expect(find.byType(CcSheetCard), findsOneWidget);
    expect(tester.widget<Icon>(find.byIcon(Icons.star_rounded)).color, _accent);
    // Title under the icon, centred.
    expect(
      tester.getCenter(_text('Pick')).dx,
      closeTo(tester.getCenter(find.byIcon(Icons.star_rounded)).dx, 0.5),
    );
  });

  testWidgets('a compact header puts the icon beside the title', (
    tester,
  ) async {
    await pumpCard(
      tester,
      const CcSheetCard(
        child: CcSheetHeader(
          title: 'Add wallet',
          icon: Icons.wallet_rounded,
          compact: true,
        ),
      ),
    );

    expect(
      tester.getCenter(find.byIcon(Icons.wallet_rounded)).dy,
      closeTo(tester.getCenter(_text('Add wallet')).dy, 1),
    );
  });

  for (final window in [
    ...CcReferenceWindows.portrait,
    ...CcReferenceWindows.landscape,
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('fits $window, ${brightness.name}, large text', (
        tester,
      ) async {
        await open(
          tester,
          window: window.size,
          textScale: 1.6,
          brightness: brightness,
        );

        expect(tester.takeException(), isNull);
        await tester.ensureVisible(_text('Select'));
        await tester.pumpAndSettle();
        await tester.tap(_text('Select'));
        await tester.pumpAndSettle();
        expect(picked, DateTime.wednesday);
      });
    }
  }
}
