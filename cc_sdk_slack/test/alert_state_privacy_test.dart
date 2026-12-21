import 'dart:convert';
import 'dart:io';

import 'package:cc_sdk_slack/src/cc_slack_alert_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'migration removes the raw headline and preserves dedup across reloads',
    () async {
      final dir = await Directory.systemTemp.createTemp('slack-state-');
      addTearDown(() => dir.delete(recursive: true));
      addTearDown(CcSlackAlertSupport.resetThrottle);
      final file = File('${dir.path}/state.json');
      const headline = 'Error for private@example.invalid token=sample-secret';
      await file.writeAsString(
        jsonEncode({
          'count': 1,
          'keys': {headline: DateTime.now().millisecondsSinceEpoch},
        }),
      );
      await CcSlackAlertSupport.ensureLoaded(stateFile: file);
      final key = CcSlackAlertSupport.throttleKey(headline);
      expect(CcSlackAlertSupport.hasThrottled(key), isTrue);
      await CcSlackAlertSupport.markSent(key, stateFile: file);
      final saved = await file.readAsString();
      expect(saved, isNot(contains('private@example.invalid')));
      expect(saved, isNot(contains('sample-secret')));
      CcSlackAlertSupport.resetThrottle();
      await CcSlackAlertSupport.ensureLoaded(stateFile: file);
      expect(CcSlackAlertSupport.hasThrottled(key), isTrue);
    },
  );
}
