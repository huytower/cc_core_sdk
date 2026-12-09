import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<double> _heightFor(
  WidgetTester tester,
  int maxLines,
  String text,
) async {
  tester.view.physicalSize = const Size(300, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 200,
            child: CcTextField(
              controller: TextEditingController(text: text),
              maxLines: maxLines,
              height: 45,
              margin: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    ),
  );
  return tester.getSize(find.byType(CcTextField)).height;
}

void main() {
  final longText = List.filled(40, 'word').join(' ');

  testWidgets('a one-line field keeps its height', (tester) async {
    expect(await _heightFor(tester, 1, longText), 45);
  });

  testWidgets('a multi-line field grows once its text wraps', (tester) async {
    expect(await _heightFor(tester, 3, longText), greaterThan(45));
  });

  testWidgets('a multi-line field with short text stays at its minimum', (
    tester,
  ) async {
    expect(await _heightFor(tester, 3, 'hi'), 45);
  });
}
