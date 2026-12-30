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
      final label = tester.getRect(find.byType(Text));
      expect(label.left, greaterThanOrEqualTo(button.left));
      expect(label.right, lessThanOrEqualTo(button.right));
    });
  }

  for (final type in CcSocialLoginType.values) {
    testWidgets('$type icon and label stay centered as a group', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                child: CcSocialLoginButton(
                  type: type,
                  label: 'Sign in',
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
      final row = tester.widget<Row>(find.byType(Row).first);
      final icon = tester.getRect(find.byWidget(row.children.first));
      final label = tester.getRect(find.text('Sign in'));
      final button = tester.getRect(find.byType(CcSocialLoginButton));
      expect(
        icon.expandToInclude(label).center.dx,
        closeTo(button.center.dx, 0.01),
      );
      expect(icon.center.dy, closeTo(button.center.dy, 0.01));
      expect(tester.takeException(), isNull);
    });
  }
}
