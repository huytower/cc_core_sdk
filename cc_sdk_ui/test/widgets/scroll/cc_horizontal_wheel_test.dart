import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: CcHorizontalWheel(
              itemCount: _days.length,
              labelBuilder: (index) => _days[index],
              selectedIndex: 2,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, textScale) in [
    (320.0, 1.0),
    (320.0, 2.0),
    (390.0, 1.3),
    (800.0, 1.0),
  ]) {
    testWidgets('neighbours never touch at $width, text x$textScale', (
      tester,
    ) async {
      await _pump(tester, width: width, textScale: textScale);

      final before = tester.getRect(find.text('Tuesday'));
      final selected = tester.getRect(find.text('Wednesday'));
      final after = tester.getRect(find.text('Thursday'));

      expect(selected.left - before.right, greaterThanOrEqualTo(12));
      expect(after.left - selected.right, greaterThanOrEqualTo(12));
      // The selection stays the largest label.
      expect(selected.height, greaterThan(before.height));
      expect(selected.height, greaterThan(after.height));
      expect(tester.takeException(), isNull);
    });
  }
}
