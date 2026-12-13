import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final window in CcReferenceWindows.all) {
    testWidgets('fits a wrapped description with larger text on $window', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = window.size;

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: window.padding,
              textScaler: const TextScaler.linear(2),
            ),
            child: child!,
          ),
          home: const Scaffold(
            body: SafeArea(
              child: Center(
                child: SizedBox(
                  width: 300,
                  child: CcListBannerSmall(
                    title: 'Challenge: 6 remaining steps',
                    description:
                        'Set your birth year to receive suitable suggestions.',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  }
}
