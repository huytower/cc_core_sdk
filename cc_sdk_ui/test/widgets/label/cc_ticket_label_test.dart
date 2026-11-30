import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget label, {
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: textDirection,
          child: Scaffold(body: Center(child: label)),
        ),
      ),
    );
  }

  ShapeDecoration decorationOf(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(CcTicketLabel),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    return box.decoration as ShapeDecoration;
  }

  /// The outline of the label, in its own coordinates.
  Path outlineOf(WidgetTester tester, [TextDirection? textDirection]) {
    final size = tester.getSize(find.byType(CcTicketLabel));
    return decorationOf(tester).shape.getOuterPath(
      Offset.zero & size,
      textDirection: textDirection ?? TextDirection.ltr,
    );
  }

  testWidgets('sizes itself to its title', (tester) async {
    await pump(tester, const CcTicketLabel(child: Text('Tag')));
    final short = tester.getSize(find.byType(CcTicketLabel));

    await pump(tester, const CcTicketLabel(child: Text('A longer title')));
    final long = tester.getSize(find.byType(CcTicketLabel));

    expect(long.width, greaterThan(short.width));
    expect(long.height, short.height);
    expect(short.width, lessThan(200));
  });

  testWidgets('cuts the corners, the sides and the perforation ends', (
    tester,
  ) async {
    await pump(tester, const CcTicketLabel(child: Text('Details')));
    final size = tester.getSize(find.byType(CcTicketLabel));
    final scale = CcScale.dimension(800);
    final outline = outlineOf(tester);

    for (final corner in [
      const Offset(0.5, 0.5),
      Offset(size.width - 0.5, 0.5),
      Offset(0.5, size.height - 0.5),
      Offset(size.width - 0.5, size.height - 0.5),
    ]) {
      expect(outline.contains(corner), isFalse, reason: '$corner');
    }
    for (final x in [10 * scale, size.width - 26 * scale]) {
      expect(outline.contains(Offset(x, 0.5)), isFalse);
      expect(outline.contains(Offset(x, size.height - 0.5)), isFalse);
    }
    expect(outline.contains(size.center(Offset.zero)), isTrue);

    // Walking down the left edge goes in and out of the paper several times.
    var bites = 0;
    var wasInside = false;
    for (var y = 0.0; y <= size.height; y += 0.25) {
      final inside = outline.contains(Offset(0.5, y));
      if (wasInside && !inside) bites++;
      wasInside = inside;
    }
    expect(bites, greaterThanOrEqualTo(3));
  });

  testWidgets('puts the wide stub at the start in right-to-left', (
    tester,
  ) async {
    await pump(
      tester,
      const CcTicketLabel(child: Text('Details')),
      textDirection: TextDirection.rtl,
    );
    final label = tester.getRect(find.byType(CcTicketLabel));
    final text = tester.getRect(find.text('Details'));
    final outline = outlineOf(tester, TextDirection.rtl);
    final scale = CcScale.dimension(800);

    expect(text.left - label.left, greaterThan(label.right - text.right));
    expect(outline.contains(Offset(26 * scale, 0.5)), isFalse);
    expect(outline.contains(Offset(label.width - 10 * scale, 0.5)), isFalse);
  });

  testWidgets('takes a custom background and picks a readable text color', (
    tester,
  ) async {
    await pump(
      tester,
      const CcTicketLabel(
        backgroundColor: CcBaseColors.gray900,
        child: Text('Details'),
      ),
    );

    expect(decorationOf(tester).color, CcBaseColors.gray900);
    final style = DefaultTextStyle.of(tester.element(find.text('Details')));
    expect(style.style.color, CcBaseColors.white100);
    expect(style.maxLines, 1);
  });

  testWidgets('keeps the given foreground color and can drop the shadow', (
    tester,
  ) async {
    await pump(
      tester,
      const CcTicketLabel(
        foregroundColor: CcBaseColors.teal600,
        hasShadow: false,
        child: Text('Details'),
      ),
    );

    expect(decorationOf(tester).shadows, isNull);
    final style = DefaultTextStyle.of(tester.element(find.text('Details')));
    expect(style.style.color, CcBaseColors.teal600);
  });

  testWidgets('ellipsizes a title wider than the space given', (tester) async {
    await pump(
      tester,
      const SizedBox(
        width: 120,
        child: CcTicketLabel(
          child: Text('A title far too long for the room it was given'),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(CcTicketLabel)).width, 120);
  });

  testWidgets('does not overflow on any reference window with large text', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;

    for (final window in CcReferenceWindows.all) {
      tester.view.physicalSize = window.size;
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: Center(child: CcTicketLabel(child: Text('Details'))),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$window');
    }
  });
}
