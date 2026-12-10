import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, {bool withBuilder = false}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CcCategoryChip(
              label: 'Food',
              iconCode: Icons.restaurant.codePoint,
              hasEnabled: true,
              onTap: () {},
              iconBuilder: withBuilder
                  ? (context, color) => const SizedBox(key: Key('art'))
                  : null,
            ),
          ),
        ),
      );

  testWidgets('chip draws its own glyph by default', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('art')), findsNothing);
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
  });

  testWidgets('iconBuilder replaces the glyph', (tester) async {
    await pump(tester, withBuilder: true);
    expect(find.byKey(const Key('art')), findsOneWidget);
    expect(find.byIcon(Icons.restaurant), findsNothing);
  });
}
