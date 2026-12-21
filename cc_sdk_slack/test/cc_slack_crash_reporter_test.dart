import 'package:cc_sdk_slack/export_cc_sdk_slack.dart';
import 'package:cc_sdk_slack/src/cc_slack_alert_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats a caught error with its reason and app frame', () {
    final stack = StackTrace.fromString(
      '#0      LiabilityRepositoryImpl.getLiability '
      '(package:app/liability_repository_impl.dart:47:9)\n'
      '#1      _rootRun (dart:async/zone.dart:1525:13)',
    );

    final message = CcSlackCrashReporter.format(
      StateError('Liability 1 not found\nmore detail'),
      stack,
      reason: 'LiabilityRepositoryImpl.safeRequest',
      fatal: false,
      device: 'n/a',
      appCheck: 'Verified',
      time: DateTime(2026, 11, 21, 16, 32),
    );

    expect(message, startsWith('*⚠️ Error reported*'));
    expect(message, contains('`Bad state: Liability 1 not found`'));
    expect(message, isNot(contains('more detail')));
    expect(
      message,
      contains(
        '`package:app/liability_repository_impl.dart:47:9 '
        '[LiabilityRepositoryImpl.getLiability]`',
      ),
    );
    expect(
      message,
      contains('*reason*: `LiabilityRepositoryImpl.safeRequest`'),
    );
    expect(message, contains('2026-11-21 04:32 PM'));
  });

  test('the time is on a 12-hour clock', () {
    String at(int hour, int minute) => CcSlackCrashReporter.format(
      Exception('x'),
      null,
      reason: 'r',
      fatal: false,
      device: 'n/a',
      appCheck: 'n/a',
      time: DateTime(2026, 11, 21, hour, minute),
    );

    expect(at(22, 19), contains('2026-11-21 10:19 PM'));
    expect(at(0, 5), contains('2026-11-21 12:05 AM'));
    expect(at(12, 30), contains('2026-11-21 12:30 PM'));
    expect(at(9, 7), contains('2026-11-21 09:07 AM'));
    expect(at(22, 19), isNot(contains('22:19')));
  });

  test('marks fatal errors', () {
    final message = CcSlackCrashReporter.format(
      Exception('boom'),
      null,
      reason: 'Caught by Catcher2',
      fatal: true,
      device: 'n/a',
      appCheck: 'n/a',
      time: DateTime(2026),
    );

    expect(message, startsWith('*🚨 Fatal error*'));
    expect(message, contains('*where*: `Unknown location`'));
  });

  test('never throws when the relay rejects delivery', () async {
    final reporter = CcSlackCrashReporter(sendMessage: (_) async => false);

    await expectLater(
      reporter.recordError(Exception('x'), null, reason: 'test'),
      completes,
    );
  });

  test('format redacts emails, tokens, and URL query strings', () {
    final message = CcSlackCrashReporter.format(
      Exception(
        'Failed for user@example.com with Bearer abc123 '
        'at https://api.example.com/v1/sync?token=secret99',
      ),
      null,
      reason: 'token=xyz123',
      fatal: false,
      device: 'n/a',
      appCheck: 'Verified',
      time: DateTime(2026),
    );

    expect(message, isNot(contains('user@example.com')));
    expect(message, isNot(contains('abc123')));
    expect(message, isNot(contains('secret99')));
    expect(message, isNot(contains('xyz123')));
    expect(message, contains('[redacted-email]'));
    expect(message, contains('Bearer [redacted]'));
  });

  test('throttleKey hashes error headline without retaining PII', () {
    CcSlackAlertSupport.resetThrottle();
    final err = Exception('Auth failed for user@example.com token=secret99');
    final key = CcSlackAlertSupport.throttleKey(err);

    expect(key, hasLength(64));
    expect(key, isNot(contains('user@example.com')));
    expect(key, isNot(contains('secret99')));
    expect(CcSlackAlertSupport.hasThrottled(key), isFalse);

    CcSlackAlertSupport.markSent(key);
    expect(CcSlackAlertSupport.hasThrottled(key), isTrue);
    expect(
      CcSlackAlertSupport.throttleKey(
        Exception('Auth failed for user@example.com token=secret99'),
      ),
      equals(key),
    );
  });
}
