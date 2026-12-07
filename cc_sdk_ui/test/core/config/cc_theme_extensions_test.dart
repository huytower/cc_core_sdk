import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] under a theme carrying [extensions] and hands back the
/// context below it.
Future<BuildContext> _pumpContext(
  WidgetTester tester, {
  List<ThemeExtension<dynamic>> extensions = const [],
  Widget? child,
}) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: extensions),
      home: Scaffold(
        body: Builder(
          builder: (context) {
            captured = context;
            return child ?? const SizedBox();
          },
        ),
      ),
    ),
  );
  // MaterialApp animates a theme change; let it finish.
  await tester.pumpAndSettle();
  return captured;
}

BoxDecoration _cardDecoration(WidgetTester tester) =>
    tester
            .widget<Container>(
              find.descendant(
                of: find.byType(CcCard),
                matching: find.byType(Container),
              ),
            )
            .decoration!
        as BoxDecoration;

void main() {
  group('without extensions', () {
    testWidgets('every token falls back to its standard value', (tester) async {
      final context = await _pumpContext(tester);

      expect(CcShapeTheme.of(context), same(CcShapeTheme.standard));
      expect(CcSurfaceTheme.of(context), same(CcSurfaceTheme.standard));
      expect(CcMotionTheme.of(context), same(CcMotionTheme.standard));
      expect(CcStatusColors.of(context), same(CcStatusColors.standard));
    });

    testWidgets('standard values are the ones the SDK used before', (
      tester,
    ) async {
      final context = await _pumpContext(tester);

      expect(context.brLg, BorderRadius.circular(context.respDim(16)));
      expect(context.brSm, BorderRadius.circular(context.respDim(8)));
      expect(
        CcWidgetHelper.getBorderRoundedLG(context),
        BorderRadius.circular(CcCircularParams.CARD),
      );
      final shadow = CcWidgetHelper.getBoxShadows(context).first;
      expect(shadow.blurRadius, 3);
      expect(shadow.offset, const Offset(2, 2));
      expect(CcMotionTheme.standard.short, const Duration(milliseconds: 150));
      expect(CcStatusColors.standard.error, CcBaseColors.errorRed);
    });
  });

  group('with extensions', () {
    testWidgets('radii follow CcShapeTheme', (tester) async {
      final context = await _pumpContext(
        tester,
        extensions: [
          CcShapeTheme.standard.copyWith(radiusLg: 30, cardRadius: 2),
        ],
      );

      expect(context.brLg, BorderRadius.circular(context.respDim(30)));
      expect(context.brCard, BorderRadius.circular(context.respDim(30)));
      expect(
        CcWidgetHelper.getBorderRoundedLG(context),
        BorderRadius.circular(2),
      );
    });

    testWidgets('card shadow follows CcSurfaceTheme', (tester) async {
      final context = await _pumpContext(
        tester,
        extensions: [
          CcSurfaceTheme.standard.copyWith(
            cardShadowBlur: 12,
            cardShadowOffset: const Offset(0, 6),
            cardShadowColor: Colors.red,
          ),
        ],
      );

      final shadow = CcWidgetHelper.getBoxShadows(context).first;
      expect(shadow.blurRadius, 12);
      expect(shadow.offset, const Offset(0, 6));
      expect(shadow.color, isSameColorAs(Colors.red));
    });

    testWidgets('a flat style drops the CcCard shadow', (tester) async {
      await _pumpContext(tester, child: const CcCard(child: Text('raised')));
      expect(_cardDecoration(tester).boxShadow, isNotNull);

      await _pumpContext(
        tester,
        extensions: [CcSurfaceTheme.standard.copyWith(shadowStrength: 0)],
        child: const CcCard(child: Text('flat')),
      );
      expect(_cardDecoration(tester).boxShadow, isNull);
    });

    testWidgets('dialog status icons follow CcStatusColors', (tester) async {
      await _pumpContext(
        tester,
        extensions: [CcStatusColors.standard.copyWith(error: Colors.purple)],
        child: Builder(
          builder: (context) =>
              const CcBaseDialog(desc: '').buildIconAlert(context),
        ),
      );

      expect(
        tester.widget<Icon>(find.byIcon(Icons.error_outline)).color,
        Colors.purple,
      );
    });
  });

  group('shadow tokens', () {
    testWidgets('standard soft shadow: onSurface at 4%, scaled', (
      tester,
    ) async {
      final context = await _pumpContext(tester);
      final shadow = context.softShadow.single;
      final onSurface = Theme.of(context).colorScheme.onSurface;

      expect(shadow.color.a, closeTo(onSurface.a * 0.04, 0.005));
      expect(shadow.blurRadius, context.respDim(10));
      expect(shadow.offset, Offset(0, context.respDim(4)));
    });

    testWidgets('shadowStrength scales every token', (tester) async {
      final context = await _pumpContext(
        tester,
        extensions: [CcSurfaceTheme.standard.copyWith(shadowStrength: 2)],
      );

      expect(context.raisedShadow.single.color.a, closeTo(0.24, 0.005));
      expect(
        context.glowShadow(Colors.blue).single.color.a,
        closeTo(0.5, 0.005),
      );
    });

    testWidgets('strength 0 draws no shadow anywhere', (tester) async {
      final context = await _pumpContext(
        tester,
        extensions: [CcSurfaceTheme.standard.copyWith(shadowStrength: 0)],
      );

      expect(context.softShadow, isEmpty);
      expect(context.glowShadow(Colors.blue), isEmpty);
      expect(
        context.themedShadow(
          const CcShadowToken(opacity: 1, blur: 4, offset: Offset.zero),
        ),
        isEmpty,
      );
      expect(CcWidgetHelper.getBoxShadows(context), isEmpty);
    });

    testWidgets('a token keeps its colour and scaled spread', (tester) async {
      final context = await _pumpContext(tester);
      final shadow = context
          .themedShadow(
            const CcShadowToken(
              opacity: 0.5,
              blur: 8,
              offset: Offset(2, 2),
              spread: -4,
            ),
            color: Colors.red,
          )
          .single;

      expect(shadow.color.r, Colors.red.r);
      expect(shadow.color.a, closeTo(0.5, 0.005));
      expect(shadow.spreadRadius, context.respDim(-4));
    });
  });

  test('lerp blends sizes and colours, switches motion halfway', () {
    const sharp = CcShapeTheme(radiusLg: 0);
    const round = CcShapeTheme(radiusLg: 20);
    expect(sharp.lerp(round, 0.5).radiusLg, 10);

    const fast = CcMotionTheme(short: Duration(milliseconds: 100));
    const slow = CcMotionTheme(short: Duration(milliseconds: 300));
    expect(fast.lerp(slow, 0.4).short, fast.short);
    expect(fast.lerp(slow, 0.6).short, slow.short);

    const flat = CcSurfaceTheme(shadowStrength: 0);
    expect(CcSurfaceTheme.standard.lerp(flat, 1).hasShadows, isFalse);

    const near = CcShadowToken(opacity: 0, blur: 0, offset: Offset.zero);
    const far = CcShadowToken(opacity: 1, blur: 10, offset: Offset(0, 10));
    expect(
      CcShadowToken.lerp(near, far, 0.5),
      const CcShadowToken(opacity: 0.5, blur: 5, offset: Offset(0, 5)),
    );
  });
}
