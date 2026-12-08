import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const art = Key('art');

  Future<void> pump(WidgetTester tester, Widget child, {bool hasPack = true}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              if (hasPack)
                CcIconPack(
                  (icon, size, color) => icon == Icons.star
                      ? SizedBox.square(key: art, dimension: size)
                      : null,
                ),
            ],
          ),
          themeAnimationDuration: Duration.zero,
          home: Scaffold(body: Center(child: child)),
        ),
      );

  testWidgets('draws the glyph without a pack', (tester) async {
    await pump(tester, const CcPackIcon(Icons.star), hasPack: false);
    expect(find.byIcon(Icons.star), findsOneWidget);
    expect(find.byKey(art), findsNothing);
  });

  testWidgets('takes the artwork and keeps the size of the glyph', (
    tester,
  ) async {
    await pump(tester, const CcPackIcon(Icons.star, size: 30));
    expect(find.byKey(art), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    expect(tester.getSize(find.byType(CcPackIcon)), const Size.square(30));
  });

  testWidgets('keeps unlisted glyphs', (tester) async {
    await pump(tester, const CcPackIcon(Icons.close));
    expect(find.byKey(art), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
  });

  testWidgets('hands a white glyph to the pack too', (tester) async {
    await pump(
      tester,
      const CcPackIcon(Icons.star, color: CcBaseColors.white100),
    );
    expect(find.byKey(art), findsOneWidget);
  });

  testWidgets('the sheet header and speech bubble follow the pack', (
    tester,
  ) async {
    await pump(tester, const CcSheetHeader(title: 'Title', icon: Icons.star));
    expect(find.byKey(art), findsOneWidget);

    await pump(tester, const CcSpeechBubbleIcon());
    expect(find.byKey(art), findsNothing);
  });
}
