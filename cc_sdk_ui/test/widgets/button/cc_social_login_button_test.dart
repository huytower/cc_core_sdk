import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final type in CcSocialLoginType.values) {
    testWidgets('long $type label fits a narrow button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                child: CcSocialLoginButton(
                  type: type,
                  label: 'Sign in with a linked account',
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.byType(CcSocialLoginButton));
      final label = tester.getRect(find.byType(CcText));
      expect(label.left, greaterThanOrEqualTo(button.left));
      expect(label.right, lessThanOrEqualTo(button.right));
    });
  }
}
