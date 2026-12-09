import 'package:cc_sdk_ui/src/widgets/adaptive/cc_content_inset.dart';
import 'package:cc_sdk_ui/src/widgets/adaptive/cc_side_safe_area.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _card = Key('card');

/// Width of a [CcContentPadding] child inside [CcSideSafeArea] on a 400 dp
/// window with the given side insets.
Future<double> _cardWidth(
  WidgetTester tester, {
  required EdgeInsets padding,
  required bool bleed,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: const Size(400, 800), padding: padding),
        child: CcSideSafeArea(
          bleedCoverEnd: bleed,
          child: const CcContentPadding(
            child: SizedBox(key: _card, height: 10),
          ),
        ),
      ),
    ),
  );
  return tester.getSize(find.byKey(_card)).width;
}

void main() {
  const cover = EdgeInsets.only(right: 100);

  testWidgets('cover: content stays clear of the inset, carousels may bleed', (
    tester,
  ) async {
    expect(await _cardWidth(tester, padding: cover, bleed: true), 300);
  });

  testWidgets('without bleedCoverEnd the inset pads as before', (tester) async {
    expect(await _cardWidth(tester, padding: cover, bleed: false), 300);
  });

  testWidgets('landscape notch (both sides) is not a cover', (tester) async {
    const notch = EdgeInsets.symmetric(horizontal: 50);
    expect(await _cardWidth(tester, padding: notch, bleed: true), 300);
  });

  testWidgets('no inset: unchanged', (tester) async {
    expect(
      await _cardWidth(tester, padding: EdgeInsets.zero, bleed: true),
      400,
    );
  });

  testWidgets('bleedEnd card runs to the edge, inner padding clears it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(400, 800),
            padding: EdgeInsets.only(right: 100),
          ),
          child: CcSideSafeArea(
            bleedCoverEnd: true,
            child: CcContentPadding(
              bleedEnd: true,
              child: Column(
                children: [
                  SizedBox(
                    key: Key('outer'),
                    width: double.infinity,
                    height: 10,
                  ),
                  CcContentPadding(
                    child: SizedBox(
                      key: _card,
                      width: double.infinity,
                      height: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('outer'))).width, 400);
    expect(tester.getSize(find.byKey(_card)).width, 300);
  });

  testWidgets('hasBottomPadding: false leaves the bottom edge unpadded', (
    tester,
  ) async {
    Future<double> bottomOf({required bool hasBottomPadding}) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 800),
              padding: EdgeInsets.only(bottom: 80),
            ),
            child: CcSideSafeArea(
              padVertical: true,
              hasBottomPadding: hasBottomPadding,
              child: const SizedBox.expand(key: _card),
            ),
          ),
        ),
      );
      return tester.getBottomLeft(find.byKey(_card)).dy;
    }

    expect(await bottomOf(hasBottomPadding: true), 720);
    expect(await bottomOf(hasBottomPadding: false), 800);
  });
}
