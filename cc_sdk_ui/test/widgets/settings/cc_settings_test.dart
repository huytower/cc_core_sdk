import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _text(String text) => find.text(text, findRichText: true);

Future<void> _pump(WidgetTester tester, Widget child) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

void main() {
  testWidgets('tile: label, subtitle, trailing label, chevron, tap', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      CcSettingsTile(
        icon: Icons.language,
        label: 'Language',
        subtitle: 'App language',
        trailingLabel: 'English',
        onTap: () => taps++,
      ),
    );

    expect(_text('Language'), findsOneWidget);
    expect(_text('App language'), findsOneWidget);
    expect(_text('English'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);

    await tester.tap(_text('Language'));
    await tester.pump(const Duration(seconds: 1));
    expect(taps, 1);
  });

  testWidgets(
    'tile: the chevron sits on the right edge, with or without value',
    (tester) async {
      for (final value in [null, 'VND']) {
        await _pump(
          tester,
          CcSettingsTile(
            icon: Icons.info,
            label: 'More',
            subtitle: 'Tutorial, terms, privacy policy and rating of the app',
            trailingLabel: value,
          ),
        );
        final tile = tester.getRect(find.byType(CcSettingsTile));
        final chevron = tester.getRect(
          find.byIcon(Icons.chevron_right_rounded),
        );
        // Only the tile's own padding is left to the right of the chevron.
        expect(tile.right - chevron.right, lessThan(32), reason: '$value');
      }
    },
  );

  testWidgets('tile: a short value sits right beside the chevron', (
    tester,
  ) async {
    await _pump(
      tester,
      const CcSettingsTile(
        icon: Icons.info,
        label: 'Birth year',
        subtitle: 'Used to suggest appropriate categories',
        trailingLabel: '2001',
      ),
    );
    final value = tester.getRect(find.text('2001'));
    final chevron = tester.getRect(find.byIcon(Icons.chevron_right_rounded));
    expect(chevron.left - value.right, lessThan(12));
  });

  testWidgets('tile: trailing widget replaces label and chevron', (
    tester,
  ) async {
    await _pump(
      tester,
      const CcSettingsTile(
        icon: Icons.dark_mode,
        label: 'Dark mode',
        trailingLabel: 'Off',
        trailingWidget: Switch(value: false, onChanged: null),
      ),
    );
    expect(find.byType(Switch), findsOneWidget);
    expect(_text('Off'), findsNothing);
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('tile: no chevron when hasChevron is false', (tester) async {
    await _pump(
      tester,
      const CcSettingsTile(
        icon: Icons.info,
        label: 'Version',
        hasChevron: false,
      ),
    );
    expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
  });

  testWidgets('group: one divider between each pair of rows', (tester) async {
    await _pump(
      tester,
      const CcSettingsGroup(items: [Text('a'), Text('b'), Text('c')]),
    );
    expect(find.byType(CcDividerHorizontalLine), findsNWidgets(2));
  });

  testWidgets('group: a collapsed group shows only its header', (tester) async {
    var collapsed = false;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => CcSettingsGroup(
          title: 'Preferences',
          collapsed: collapsed,
          onToggle: () => setState(() => collapsed = !collapsed),
          items: const [Text('a'), Text('b')],
        ),
      ),
    );
    // One under the header, one between the rows.
    expect(find.byType(CcDividerHorizontalLine), findsNWidgets(2));

    await tester.tap(_text('Preferences'));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    expect(find.byType(CcDividerHorizontalLine), findsNothing);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);
  });

  testWidgets('group: a title alone neither collapses nor shows a chevron', (
    tester,
  ) async {
    await _pump(
      tester,
      const CcSettingsGroup(title: 'About', items: [Text('a')]),
    );

    expect(_text('About'), findsOneWidget);
    expect(find.text('a'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);
  });
}
