import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = [
  CcCurvedNavigationItem(
    inactiveIcon: Icons.pie_chart_outline,
    activeIcon: Icons.pie_chart,
    label: 'Chart',
  ),
  CcCurvedNavigationItem(
    inactiveIcon: Icons.add,
    activeIcon: Icons.add,
    label: 'Entry',
  ),
  CcCurvedNavigationItem(
    inactiveIcon: Icons.person_outline,
    activeIcon: Icons.person,
    label: 'Profile',
  ),
];

Widget _app(CcGlassNavigationController controller, ValueChanged<int> onTap) =>
    MaterialApp(
      home: Scaffold(
        bottomNavigationBar: CcGlassNavigationBar(
          items: _items,
          currentIndex: 1,
          onTap: onTap,
          controller: controller,
        ),
      ),
    );

void main() {
  group('CcGlassNavigationBar stacked', () {
    testWidgets('shows every label and switches tab on one tap', (
      tester,
    ) async {
      final controller = CcGlassNavigationController();
      final taps = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: CcGlassNavigationBar(
              items: _items,
              currentIndex: 1,
              onTap: taps.add,
              controller: controller,
              layout: CcGlassNavigationLayout.stacked,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in const ['Chart', 'Entry', 'Profile']) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('Profile'));
      expect(taps, [2]);
      controller.dispose();
    });
  });

  group('CcGlassNavigationBar width', () {
    testWidgets('the open pill is 20% wider, items evenly spaced', (
      tester,
    ) async {
      final controller = CcGlassNavigationController();
      await tester.pumpWidget(_app(controller, (_) {}));
      await tester.pumpAndSettle();
      final collapsed = tester.getSize(find.byType(CcGlassSurface)).width;

      controller.expand();
      await tester.pumpAndSettle();
      final opened = tester.getSize(find.byType(CcGlassSurface)).width;
      expect(opened, greaterThan(collapsed));

      final icons = find.byType(CcGlassNavigationTile);
      final centers = [
        for (var i = 0; i < 3; i++) tester.getCenter(icons.at(i)).dx,
      ];
      // The tiles need their own width; the pill is 1.2x that, plus its padding.
      final tilesWidth = [
        for (var i = 0; i < 3; i++) tester.getSize(icons.at(i)).width,
      ].reduce((a, b) => a + b);
      expect(opened, closeTo(tilesWidth * 1.2 + 16, 1));
      final gapLeft =
          tester.getRect(icons.at(1)).left - tester.getRect(icons.at(0)).right;
      final gapRight =
          tester.getRect(icons.at(2)).left - tester.getRect(icons.at(1)).right;
      expect(gapLeft, closeTo(gapRight, 0.5));
      expect(centers[0] < centers[1] && centers[1] < centers[2], isTrue);
      controller.dispose();
    });
  });

  group('CcGlassNavigationController', () {
    testWidgets('reveal opens the bar and closes it after the hold', (
      tester,
    ) async {
      final controller = CcGlassNavigationController(
        revealHold: const Duration(seconds: 2),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(controller.hasExpanded, isFalse);

      controller.reveal();
      expect(controller.hasExpanded, isTrue);

      await tester.pump(const Duration(seconds: 2));
      expect(controller.hasExpanded, isFalse);
      controller.dispose();
    });

    testWidgets('expand keeps the bar open and turns the hold off', (
      tester,
    ) async {
      final controller = CcGlassNavigationController();
      await tester.pumpWidget(const SizedBox.shrink());
      controller.expand();
      expect(controller.hasPinned, isTrue);

      controller.reveal();
      await tester.pump(const Duration(seconds: 5));
      expect(controller.hasExpanded, isTrue);
      controller.dispose();
    });

    test('a held bar stays hidden until released, whatever calls show', () {
      final controller = CcGlassNavigationController();

      controller.holdHidden();
      controller.show();
      controller.expand();
      expect(controller.hasHidden, isTrue);

      controller.releaseHidden();
      expect(controller.hasHidden, isFalse);
      controller.dispose();
    });

    test('hide and show move the bar off screen and back', () {
      final controller = CcGlassNavigationController();
      controller.hide();
      expect(controller.hasHidden, isTrue);
      controller.show();
      expect(controller.hasHidden, isFalse);
      controller.dispose();
    });
  });

  group('CcGlassNavigationBar', () {
    testWidgets('collapsed shows the selected item alone', (tester) async {
      final controller = CcGlassNavigationController();
      await tester.pumpWidget(_app(controller, (_) {}));

      expect(find.byType(CcGlassNavigationTile), findsOneWidget);
      expect(find.text('Chart'), findsNothing);

      controller.expand();
      await tester.pumpAndSettle();
      expect(find.byType(CcGlassNavigationTile), findsNWidgets(3));
      expect(find.text('Entry'), findsOneWidget);
      controller.dispose();
    });

    testWidgets('a tap opens the collapsed bar instead of switching tab', (
      tester,
    ) async {
      final controller = CcGlassNavigationController();
      var tapped = -1;
      await tester.pumpWidget(_app(controller, (i) => tapped = i));

      await tester.tap(find.byType(CcGlassNavigationTile));
      await tester.pumpAndSettle();

      expect(tapped, -1);
      expect(controller.hasExpanded, isTrue);

      await tester.tap(find.byKey(const ValueKey(2)));
      await tester.pumpAndSettle();
      expect(tapped, 2);
      controller.dispose();
    });

    testWidgets('a swipe down hides the bar, a swipe up brings it back', (
      tester,
    ) async {
      final controller = CcGlassNavigationController();
      await tester.pumpWidget(_app(controller, (_) {}));

      await tester.fling(
        find.byType(CcGlassNavigationTile),
        const Offset(0, 60),
        800,
      );
      await tester.pumpAndSettle();
      expect(controller.hasHidden, isTrue);

      // The bar is off screen: its strip at the bottom takes the swipe back.
      await tester.fling(
        find.byType(CcGlassNavigationBar),
        const Offset(0, -60),
        800,
      );
      await tester.pumpAndSettle();
      expect(controller.hasHidden, isFalse);
      controller.dispose();
    });
  });
}
