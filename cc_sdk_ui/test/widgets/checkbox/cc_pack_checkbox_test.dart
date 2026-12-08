import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child, {bool hasPack = true}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              if (hasPack)
                CcIconPack(
                  (icon, size, color) =>
                      SizedBox.square(key: ValueKey(icon), dimension: size),
                ),
            ],
          ),
          themeAnimationDuration: Duration.zero,
          home: Scaffold(body: Center(child: child)),
        ),
      );

  testWidgets('is the Material checkbox without a pack', (tester) async {
    await pump(
      tester,
      CcPackCheckbox(value: true, onChanged: (_) {}),
      hasPack: false,
    );
    expect(find.byType(Checkbox), findsOneWidget);
  });

  testWidgets('takes the pack art, keeps the size and toggles', (tester) async {
    await pump(
      tester,
      CcPackCheckbox(value: false, onChanged: (_) {}),
      hasPack: false,
    );
    final materialSize = tester.getSize(find.byType(CcPackCheckbox));

    bool? changed;
    await pump(
      tester,
      CcPackCheckbox(value: false, onChanged: (value) => changed = value),
    );
    expect(find.byType(Checkbox), findsNothing);
    expect(
      find.byKey(const ValueKey(Icons.check_box_outline_blank_rounded)),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(CcPackCheckbox)), materialSize);

    await tester.tap(find.byType(CcPackCheckbox));
    expect(changed, isTrue);
  });

  testWidgets('a disabled box does not toggle', (tester) async {
    await pump(tester, const CcPackCheckbox(value: true, onChanged: null));
    expect(find.byKey(const ValueKey(Icons.check_box_rounded)), findsOneWidget);
    await tester.tap(find.byType(CcPackCheckbox));
  });

  testWidgets('CcCheckBox draws the pack art in the same box', (tester) async {
    final box = CcCheckBox(hasChecked: true, onChanged: (_) {});
    await pump(tester, box, hasPack: false);
    final size = tester.getSize(find.byType(CcCheckBox));

    await pump(tester, box);
    expect(find.byKey(const ValueKey(Icons.check_box_rounded)), findsOneWidget);
    expect(tester.getSize(find.byType(CcCheckBox)), size);
  });
}
